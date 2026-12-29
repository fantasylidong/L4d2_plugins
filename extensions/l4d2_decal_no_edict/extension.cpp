#include "extension.h"

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>

#if !defined(_WIN32)
#include <sys/mman.h>
#include <unistd.h>
#endif

#include <edict.h>
#include <eiface.h>
#include <icvar.h>
#include <tier1/convar.h>

namespace
{
constexpr int kMaxEdicts = 2048;

struct DecalPatchSlot
{
    const char *label;
    const char *sigName;
    void *addr = nullptr;
    bool verified = false;
    bool patched = false;
};

struct ExtensionStats
{
    std::uint64_t patchToggles = 0;
    std::uint64_t errors = 0;
};

IVEngineServer *g_Engine = nullptr;
IGameConfig *g_GameConfig = nullptr;
bool g_Unloading = false;
bool g_CvarRegistered = false;
bool g_StatusCommandRegistered = false;
bool g_EnableCvar = true;

DecalPatchSlot g_DecalPatch{"infodecal", "CEntityFactory<CDecal>::Create"};
DecalPatchSlot g_ProjectedDecalPatch{"info_projecteddecal", "CEntityFactory<CProjectedDecal>::Create"};
ExtensionStats g_Stats;

#if !defined(_WIN32)
// Verified on Linux x86 L4D2 2.2.4.3 server_srv.so (build 9309):
//
// Both CEntityFactory<CDecal>::Create(const char *) and
// CEntityFactory<CProjectedDecal>::Create(const char *) share the exact
// 0x45-byte factory prologue/body:
//   +0x00: 55 89 e5 56 53 83 ec 10   push %ebp; mov %esp,%ebp; push %esi; push %ebx; sub $0x10,%esp
//   +0x08: c7 04 24 XX 04 00 00      movl $sizeof(T), (%esp)   (0x44c for CDecal, 0x448 for CProjectedDecal)
//   +0x0f: e8 <rel32>                call CBaseEntity::operator new(unsigned int)
//   +0x14: c7 44 24 04 00 00 00 00   movl $0x0, 0x4(%esp)      <-- bServerOnly arg (patch +0x18: 0x00 -> 0x01)
//   +0x1c: 89 04 24 89 c3            mov %eax,(%esp); mov %eax,%ebx
//   +0x21: e8 <rel32>                call CBaseEntity::CBaseEntity(bool)
//   +0x26: 8b 45 0c                  mov 0xc(%ebp),%eax
//   +0x29: c7 03 <vtable>            movl $vtable, (%ebx)
//   +0x2f: 89 1c 24 89 44 24 04      mov %ebx,(%esp); mov %eax,0x4(%esp)
//   +0x36: e8 <rel32>                call CBaseEntity::PostConstructor(char const*)
//   +0x3b: 8d 43 24 83 c4 10 5b 5e 5d c3  lea 0x24(%ebx),%eax; add $0x10,%esp; pop %ebx/%esi/%ebp; ret
//
// Neither CDecal nor CProjectedDecal defines its own SendTable/GetServerClass,
// nor does any of their methods (Spawn/Activate/StaticDecal/TriggerDecal/
// ProjectDecal/KeyValue/GetDecalEntityAndPosition) touch this->edict().
// Passing bServerOnly=true sets EFL_SERVER_ONLY (0x200) so PostConstructor()
// calls AddNonNetworkableEntity() instead of AttachEdict() -> ED_Alloc(),
// keeping decals 100% visually identical while allocating 0 networked edicts.
constexpr std::size_t kFactorySpan = 0x45;
constexpr std::size_t kFactoryServerOnlyImmOffset = 0x18;

inline void *ResolveRel32Target(const std::uint8_t *callInstr)
{
    std::int32_t rel = 0;
    std::memcpy(&rel, callInstr + 1, sizeof(rel));
    std::uintptr_t nextPc = reinterpret_cast<std::uintptr_t>(callInstr + 5);
    return reinterpret_cast<void *>(static_cast<std::uintptr_t>(nextPc + static_cast<std::intptr_t>(rel)));
}

bool VerifyDecalFactoryBytes(
    const std::uint8_t *base,
    const void *expectedBaseCtor,
    const void *expectedPostCtor)
{
    static constexpr std::uint8_t kAnchor00[] = {0x55, 0x89, 0xE5, 0x56, 0x53, 0x83, 0xEC, 0x10, 0xC7, 0x04, 0x24};
    static constexpr std::uint8_t kAnchor14[] = {0xC7, 0x44, 0x24, 0x04, 0x00, 0x00, 0x00, 0x00};
    static constexpr std::uint8_t kAnchor1C[] = {0x89, 0x04, 0x24, 0x89, 0xC3, 0xE8};
    static constexpr std::uint8_t kAnchor26[] = {0x8B, 0x45, 0x0C, 0xC7, 0x03};
    static constexpr std::uint8_t kAnchor2F[] = {0x89, 0x1C, 0x24, 0x89, 0x44, 0x24, 0x04, 0xE8};
    static constexpr std::uint8_t kAnchor3B[] = {0x8D, 0x43, 0x24, 0x83, 0xC4, 0x10, 0x5B, 0x5E, 0x5D, 0xC3};

    if (std::memcmp(base + 0x00, kAnchor00, sizeof(kAnchor00)) != 0)
        return false;
    if (base[0x0f] != 0xE8)
        return false;
    if (std::memcmp(base + 0x14, kAnchor14, sizeof(kAnchor14)) != 0)
        return false;
    if (std::memcmp(base + 0x1c, kAnchor1C, sizeof(kAnchor1C)) != 0)
        return false;
    if (std::memcmp(base + 0x26, kAnchor26, sizeof(kAnchor26)) != 0)
        return false;
    if (std::memcmp(base + 0x2f, kAnchor2F, sizeof(kAnchor2F)) != 0)
        return false;
    if (std::memcmp(base + 0x3b, kAnchor3B, sizeof(kAnchor3B)) != 0)
        return false;

    if (ResolveRel32Target(base + 0x21) != expectedBaseCtor)
        return false;
    if (ResolveRel32Target(base + 0x36) != expectedPostCtor)
        return false;

    return true;
}

bool SetSlotPatched(DecalPatchSlot &slot, bool enable)
{
    if (!slot.addr || !slot.verified)
        return false;
    if (slot.patched == enable)
        return true;

    long pageSize = ::sysconf(_SC_PAGESIZE);
    if (pageSize <= 0)
        pageSize = 4096;

    std::uintptr_t startAddr = reinterpret_cast<std::uintptr_t>(slot.addr);
    std::uintptr_t endAddr = startAddr + kFactorySpan;
    std::uintptr_t pageMask = static_cast<std::uintptr_t>(pageSize - 1);
    std::uintptr_t pageStart = startAddr & ~pageMask;
    std::size_t pageLen = static_cast<std::size_t>(((endAddr + pageMask) & ~pageMask) - pageStart);

    if (::mprotect(reinterpret_cast<void *>(pageStart), pageLen, PROT_READ | PROT_WRITE | PROT_EXEC) != 0)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "mprotect(RWX) failed for %s patch", slot.label);
        return false;
    }

    auto *base = static_cast<std::uint8_t *>(slot.addr);
    base[kFactoryServerOnlyImmOffset] = enable ? 0x01u : 0x00u;

    __builtin___clear_cache(
        reinterpret_cast<char *>(base + 0x14),
        reinterpret_cast<char *>(base + 0x1c));

    if (::mprotect(reinterpret_cast<void *>(pageStart), pageLen, PROT_READ | PROT_EXEC) != 0)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "mprotect(RX) restore failed for %s patch", slot.label);
    }

    slot.patched = enable;
    ++g_Stats.patchToggles;
    return true;
}

void InitSlotPatch(DecalPatchSlot &slot, const void *expectedBaseCtor, const void *expectedPostCtor)
{
    slot.addr = nullptr;
    slot.verified = false;
    slot.patched = false;

    void *addr = nullptr;
    if (!g_GameConfig || !g_GameConfig->GetMemSig(slot.sigName, &addr) || !addr)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve %s signature; %s patch disabled", slot.sigName, slot.label);
        return;
    }

    if (!VerifyDecalFactoryBytes(static_cast<const std::uint8_t *>(addr), expectedBaseCtor, expectedPostCtor))
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "%s bytes/call targets did not match expected Linux x86 layout; patch disabled", slot.sigName);
        return;
    }

    slot.addr = addr;
    slot.verified = true;
    if (g_EnableCvar)
        SetSlotPatched(slot, true);
}

void InitAllPatches()
{
    void *baseCtorAddr = nullptr;
    void *postCtorAddr = nullptr;
    if (!g_GameConfig ||
        !g_GameConfig->GetMemSig("CBaseEntity::CBaseEntity", &baseCtorAddr) || !baseCtorAddr ||
        !g_GameConfig->GetMemSig("CBaseEntity::PostConstructor", &postCtorAddr) || !postCtorAddr)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CBaseEntity::CBaseEntity / PostConstructor signatures; decal patches disabled");
        return;
    }

    InitSlotPatch(g_DecalPatch, baseCtorAddr, postCtorAddr);
    InitSlotPatch(g_ProjectedDecalPatch, baseCtorAddr, postCtorAddr);
}

void SetAllPatches(bool enable)
{
    SetSlotPatched(g_DecalPatch, enable);
    SetSlotPatched(g_ProjectedDecalPatch, enable);
}

void ShutdownAllPatches()
{
    if (g_DecalPatch.patched)
        SetSlotPatched(g_DecalPatch, false);
    if (g_ProjectedDecalPatch.patched)
        SetSlotPatched(g_ProjectedDecalPatch, false);
    g_DecalPatch.addr = nullptr;
    g_DecalPatch.verified = false;
    g_ProjectedDecalPatch.addr = nullptr;
    g_ProjectedDecalPatch.verified = false;
}
#else
void InitAllPatches()
{
    smutils->LogMessage(myself, "Windows build loaded in standby mode (Linux x86 byte patch is only applied on Linux SRCDS)");
}

void SetAllPatches(bool)
{
}

void ShutdownAllPatches()
{
}
#endif

int CountOccupiedEdicts()
{
    if (!gpGlobals || !gpGlobals->pEdicts)
        return -1;
    int maxEnts = (gpGlobals->maxEntities > 0 && gpGlobals->maxEntities <= kMaxEdicts)
        ? gpGlobals->maxEntities
        : kMaxEdicts;
    int highWater = g_Engine ? g_Engine->GetEntityCount() : maxEnts;
    if (highWater > 0 && highWater < maxEnts)
        maxEnts = highWater;
    int used = 0;
    for (int i = 0; i < maxEnts; ++i)
    {
        edict_t *ed = &gpGlobals->pEdicts[i];
        if (!ed->IsFree() && ed->GetUnknown() != nullptr)
            ++used;
    }
    return used;
}

void OnEnableCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    bool next = ref.GetInt() != 0;
    g_EnableCvar = next;
    SetAllPatches(next);
}

ConVar g_CvEnable(
    "l4d2_decal_no_edict", "1", FCVAR_NONE,
    "Patch infodecal and info_projecteddecal factories to EFL_SERVER_ONLY (0 networked edicts; takes effect on next map load).",
    true, 0.0f, true, 1.0f, OnEnableCvarChanged);

void Command_Status(const CCommand &)
{
    const char *mapName = (gpGlobals && gpGlobals->mapname.ToCStr()) ? gpGlobals->mapname.ToCStr() : "(none)";
    int maxClients = gpGlobals ? gpGlobals->maxClients : -1;
    int maxEntities = gpGlobals ? gpGlobals->maxEntities : -1;
    int usedEdicts = CountOccupiedEdicts();
    int engineEntities = g_Engine ? g_Engine->GetEntityCount() : -1;

    g_SMAPI->ConPrintf(
        "[L4D2 Decal No-Edict] version=%s errors=%llu cvar=%d toggles=%llu\n",
        SMEXT_CONF_VERSION,
        static_cast<unsigned long long>(g_Stats.errors),
        g_EnableCvar ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.patchToggles));

    g_SMAPI->ConPrintf(
        "[L4D2 Decal No-Edict] infodecal(verified=%d patched=%d) info_projecteddecal(verified=%d patched=%d)\n",
        g_DecalPatch.verified ? 1 : 0,
        g_DecalPatch.patched ? 1 : 0,
        g_ProjectedDecalPatch.verified ? 1 : 0,
        g_ProjectedDecalPatch.patched ? 1 : 0);

    g_SMAPI->ConPrintf(
        "[L4D2 Decal No-Edict] map=%s maxClients=%d usedEdicts=%d/%d peakEdicts=%d\n",
        mapName,
        maxClients,
        usedEdicts,
        maxEntities,
        engineEntities);
}

ConCommand g_StatusCommand(
    "sm_l4d2_decal_no_edict_status",
    Command_Status,
    "Show L4D2 Decal Edict-Free patch status and live edict usage.",
    FCVAR_NONE);
} // namespace

L4D2DecalNoEdictExtension g_L4D2DecalNoEdict;
CGlobalVars *gpGlobals = nullptr;
SMEXT_LINK(&g_L4D2DecalNoEdict);

bool L4D2DecalNoEdictExtension::SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool)
{
    gpGlobals = ismm->GetCGlobals();
    if (!gpGlobals)
    {
        std::snprintf(error, maxlen, "Could not obtain CGlobalVars");
        return false;
    }

    ICvar *icvar = nullptr;
    GET_V_IFACE_CURRENT(GetEngineFactory, icvar, ICvar, CVAR_INTERFACE_VERSION);
    GET_V_IFACE_CURRENT(GetEngineFactory, g_Engine, IVEngineServer, INTERFACEVERSION_VENGINESERVER);
    g_pCVar = icvar;
    return true;
}

bool L4D2DecalNoEdictExtension::SDK_OnLoad(char *error, size_t maxlength, bool late)
{
    g_Unloading = false;

    if (std::strcmp(g_pSM->GetGameFolderName(), "left4dead2") != 0)
    {
        std::snprintf(error, maxlength, "L4D2 Decal Edict-Free only supports Left 4 Dead 2");
        return false;
    }

    char configError[256] = "";
    if (!gameconfs->LoadGameConfigFile("l4d2_decal_no_edict.games", &g_GameConfig, configError, sizeof(configError)))
    {
        std::snprintf(error, maxlength, "Could not load l4d2_decal_no_edict.games: %s", configError);
        return false;
    }

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_CvEnable))
    {
        std::snprintf(error, maxlength, "Could not register ConVar l4d2_decal_no_edict");
        SDK_OnUnload();
        return false;
    }
    g_CvarRegistered = true;
    g_EnableCvar = g_CvEnable.GetInt() != 0;

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_StatusCommand))
    {
        std::snprintf(error, maxlength, "Could not register sm_l4d2_decal_no_edict_status");
        SDK_OnUnload();
        return false;
    }
    g_StatusCommandRegistered = true;

    InitAllPatches();
    sharesys->RegisterLibrary(myself, "l4d2_decal_no_edict");

    if (late && (g_DecalPatch.patched || g_ProjectedDecalPatch.patched))
    {
        smutils->LogMessage(myself, "Loaded late: decal factory patch is armed and will take effect on the next map load");
    }

    return true;
}

void L4D2DecalNoEdictExtension::SDK_OnUnload()
{
    g_Unloading = true;

    ShutdownAllPatches();

    if (g_StatusCommandRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_StatusCommand);
        g_StatusCommandRegistered = false;
    }
    if (g_CvarRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_CvEnable);
        g_CvarRegistered = false;
    }

    if (g_GameConfig)
    {
        gameconfs->CloseGameConfigFile(g_GameConfig);
        g_GameConfig = nullptr;
    }
}
