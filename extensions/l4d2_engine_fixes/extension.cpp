#include "extension.h"

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>

#if !defined(_WIN32)
#include <sys/mman.h>
#include <unistd.h>
#endif

#include <eiface.h>
#include <icvar.h>
#include <mathlib/vector.h>
#include <tier1/convar.h>

namespace
{
#if !defined(_WIN32)
// Verified on Linux x86 L4D2 2.2.4.3 server_srv.so (build 9309):
//   CChainsaw::m_pPlayer                 = +0x1804 (mov 0x1804(%ebx), %eax in Drop/UpdateOwnerAndViewmodel)
//   CChainsaw::m_pViewModel              = +0x1808 (mov 0x1808(%ebx), %eax in UpdateOwnerAndViewmodel)
//   CGameMovement::m_bProcessingMovement = +0x063d (movb $1/$0, 0x63d(%ebx) in ProcessMovement)
//   CGameMovement::m_pTraceListData      = +0x07cc (mov 0x7cc(%ebx), %eax in SetupMovementBounds)
//   ITraceListData::Reset()              = vtable slot 2 (+0x08: ~D1, ~D0, Reset)
constexpr int kChainsawPlayerOffset = 0x1804;
constexpr int kGameMovementProcessingOffset = 0x63d;
constexpr int kGameMovementTraceListDataOffset = 0x7cc;
constexpr int kTraceListDataResetVtableSlot = 2;

using FnChainsawUpdateOwnerAndViewmodel = void (*)(void *chainsaw);
using FnTraceListDataReset = void (*)(void *traceList);
#endif

struct EngineFixesStats
{
    std::uint64_t pickerNullBlocked = 0;
    std::uint64_t chainsawDropCalls = 0;
    std::uint64_t chainsawDropResynced = 0;
    std::uint64_t traceListResets = 0;
    std::uint64_t unblockPusherGuarded = 0;
    std::uint64_t errors = 0;
};

IGameConfig *g_GameConfig = nullptr;
bool g_Unloading = false;
int g_RegisteredConVarCount = 0;
bool g_StatusCommandRegistered = false;

void *g_ComParseLineAddr = nullptr;
bool g_ComParseLineVerified = false;
bool g_ComParseLinePatched = false;

CDetour *g_FindPickerEntityClassDetour = nullptr;
CDetour *g_FindPickerEntityDetour = nullptr;
CDetour *g_FindEntityClassForwardDetour = nullptr;
CDetour *g_ChainsawDropDetour = nullptr;
CDetour *g_ProcessMovementDetour = nullptr;
CDetour *g_UnblockPusherDetour = nullptr;

#if !defined(_WIN32)
FnChainsawUpdateOwnerAndViewmodel g_FnChainsawUpdateOwnerAndViewmodel = nullptr;
#endif

bool g_CfgUtf8FixCvar = true;
bool g_PickerNullGuardCvar = true;
bool g_ChainsawDropGuardCvar = true;
bool g_TraceListGuardCvar = true;

EngineFixesStats g_Stats;

#if !defined(_WIN32)
template <typename T>
inline T ReadField(const void *base, int offset)
{
    T value{};
    std::memcpy(&value, static_cast<const std::uint8_t *>(base) + offset, sizeof(value));
    return value;
}

template <typename T>
inline void WriteField(void *base, int offset, const T &value)
{
    std::memcpy(static_cast<std::uint8_t *>(base) + offset, &value, sizeof(value));
}

inline void ResetTraceListDataVirtual(void *traceList)
{
    if (!traceList)
        return;
    void **vtable = *reinterpret_cast<void ***>(traceList);
    if (!vtable || !vtable[kTraceListDataResetVtableSlot])
        return;
    auto fn = reinterpret_cast<FnTraceListDataReset>(vtable[kTraceListDataResetVtableSlot]);
    fn(traceList);
}
#endif
} // namespace

// Engine defense-in-depth: FindPickerEntityClass / FindPickerEntity / FindEntityClassForward
// dereference pPlayer unconditionally (CBasePlayer::EyeVectors). Console cheat commands such as
// `jockey` and `jockeyme` pass UTIL_GetCommandClient() without a null check, crashing SRCDS when
// invoked from server console / cfg / RCON with sv_cheats 1.
DETOUR_DECL_STATIC2(L4D2_FindPickerEntityClass, void *, void *, pPlayer, char *, classname)
{
    if (g_PickerNullGuardCvar && !pPlayer)
    {
        ++g_Stats.pickerNullBlocked;
        return nullptr;
    }
    return DETOUR_STATIC_CALL(L4D2_FindPickerEntityClass)(pPlayer, classname);
}

DETOUR_DECL_STATIC1(L4D2_FindPickerEntity, void *, void *, pPlayer)
{
    if (g_PickerNullGuardCvar && !pPlayer)
    {
        ++g_Stats.pickerNullBlocked;
        return nullptr;
    }
    return DETOUR_STATIC_CALL(L4D2_FindPickerEntity)(pPlayer);
}

DETOUR_DECL_STATIC2(L4D2_FindEntityClassForward, void *, void *, pPlayer, char *, classname)
{
    if (g_PickerNullGuardCvar && !pPlayer)
    {
        ++g_Stats.pickerNullBlocked;
        return nullptr;
    }
    return DETOUR_STATIC_CALL(L4D2_FindEntityClassForward)(pPlayer, classname);
}

#if !defined(_WIN32)
// Engine fix: CChainsaw caches a raw CTerrorPlayer* in m_pPlayer (+0x1804) that is only refreshed
// inside CChainsaw::UpdateOwnerAndViewmodel() (called by Deploy/Holster, omitted by Drop) and is
// never cleared when dropped. Calling UpdateOwnerAndViewmodel() pre-Drop syncs m_pPlayer from the
// safe m_hOwner EHANDLE, and calling it again post-Drop zeroes both m_pPlayer and m_pViewModel once
// CTerrorWeapon::Drop clears m_hOwner.
DETOUR_DECL_MEMBER1(L4D2_CChainsaw_Drop, void, const Vector *, vecVelocity)
{
    if (!g_ChainsawDropGuardCvar || !g_FnChainsawUpdateOwnerAndViewmodel)
    {
        DETOUR_MEMBER_CALL(L4D2_CChainsaw_Drop)(vecVelocity);
        return;
    }

    ++g_Stats.chainsawDropCalls;
    void *prevCachedPlayer = ReadField<void *>(this, kChainsawPlayerOffset);
    g_FnChainsawUpdateOwnerAndViewmodel(this);
    if (ReadField<void *>(this, kChainsawPlayerOffset) != prevCachedPlayer)
        ++g_Stats.chainsawDropResynced;

    DETOUR_MEMBER_CALL(L4D2_CChainsaw_Drop)(vecVelocity);

    g_FnChainsawUpdateOwnerAndViewmodel(this);
}

// Engine fix: CGameMovement::SetupMovementBounds populates m_pTraceListData (+0x7cc) with raw
// IHandleEntity* pointers around the moving player, but CGameMovement::ProcessMovement never resets
// m_pTraceListData on exit. Resetting m_pTraceListData when ProcessMovement finishes and temporarily
// hiding it across UnblockPusher prevents dangling GetRefEHandle() crashes on freed entities.
DETOUR_DECL_MEMBER2(L4D2_CGameMovement_ProcessMovement, void, void *, pPlayer, void *, pMove)
{
    DETOUR_MEMBER_CALL(L4D2_CGameMovement_ProcessMovement)(pPlayer, pMove);

    if (!g_TraceListGuardCvar)
        return;

    if (ReadField<std::uint8_t>(this, kGameMovementProcessingOffset) == 0)
    {
        void *traceList = ReadField<void *>(this, kGameMovementTraceListDataOffset);
        if (traceList)
        {
            ResetTraceListDataVirtual(traceList);
            ++g_Stats.traceListResets;
        }
    }
}

DETOUR_DECL_MEMBER2(L4D2_CTerrorGameMovement_UnblockPusher, void, void *, pPlayer, void *, pPusher)
{
    if (!g_TraceListGuardCvar)
    {
        DETOUR_MEMBER_CALL(L4D2_CTerrorGameMovement_UnblockPusher)(pPlayer, pPusher);
        return;
    }

    void *savedTraceList = ReadField<void *>(this, kGameMovementTraceListDataOffset);
    if (savedTraceList)
    {
        WriteField<void *>(this, kGameMovementTraceListDataOffset, nullptr);
        ++g_Stats.unblockPusherGuarded;
    }

    DETOUR_MEMBER_CALL(L4D2_CTerrorGameMovement_UnblockPusher)(pPlayer, pPusher);

    if (savedTraceList && ReadField<void *>(this, kGameMovementTraceListDataOffset) == nullptr)
    {
        if (ReadField<std::uint8_t>(this, kGameMovementProcessingOffset) == 0)
            ResetTraceListDataVirtual(savedTraceList);
        WriteField<void *>(this, kGameMovementTraceListDataOffset, savedTraceList);
    }
}
#endif

namespace
{
#if !defined(_WIN32)
// Linux engine_srv.so!COM_ParseLine(const char *data) sign-extends each char into int via
// movsbl (0F BE). UTF-8 non-ASCII bytes (0x80..0xFF) become negative (< ' '), causing
// COM_ParseLine to split lines mid-comment and drop UTF-8 runs as "whitespace", turning
// trailing ASCII tokens inside `//` comments into standalone console commands.
// Patching the 4 movsbl opcodes (0F BE -> 0F B6, movzbl) makes byte loads unsigned (0..255)
// so only control characters (<= 0x1F) terminate lines and get skipped between lines.
constexpr std::size_t kComParseLineSpan = 0x7b;
constexpr std::size_t kComParseLinePatchOffsets[4] = {0x12, 0x24, 0x5c, 0x6c};

bool VerifyComParseLineBytes(const std::uint8_t *base)
{
    static constexpr std::uint8_t kAnchor00[] = {0x55, 0x89, 0xE5};
    static constexpr std::uint8_t kAnchor11[] = {0x0F, 0xBE, 0x08, 0x31, 0xD2};
    static constexpr std::uint8_t kAnchor23[] = {0x0F, 0xBE, 0x08, 0x83, 0xF9, 0x09};
    static constexpr std::uint8_t kAnchor4B[] = {0x83, 0xF9, 0x1F, 0x7F, 0xDB};
    static constexpr std::uint8_t kAnchor5B[] = {0x0F, 0xBE, 0x10, 0x83, 0xFA, 0x1F, 0x7E, 0x10};
    static constexpr std::uint8_t kAnchor6B[] = {0x0F, 0xBE, 0x10, 0x83, 0xFA, 0x1F, 0x7F, 0xD6};

    return std::memcmp(base + 0x00, kAnchor00, sizeof(kAnchor00)) == 0
        && std::memcmp(base + 0x11, kAnchor11, sizeof(kAnchor11)) == 0
        && std::memcmp(base + 0x23, kAnchor23, sizeof(kAnchor23)) == 0
        && std::memcmp(base + 0x4b, kAnchor4B, sizeof(kAnchor4B)) == 0
        && std::memcmp(base + 0x5b, kAnchor5B, sizeof(kAnchor5B)) == 0
        && std::memcmp(base + 0x6b, kAnchor6B, sizeof(kAnchor6B)) == 0;
}

bool SetComParseLinePatched(bool enable)
{
    if (!g_ComParseLineAddr || !g_ComParseLineVerified)
        return false;
    if (g_ComParseLinePatched == enable)
        return true;

    long pageSize = ::sysconf(_SC_PAGESIZE);
    if (pageSize <= 0)
        pageSize = 4096;

    std::uintptr_t startAddr = reinterpret_cast<std::uintptr_t>(g_ComParseLineAddr);
    std::uintptr_t endAddr = startAddr + kComParseLineSpan;
    std::uintptr_t pageMask = static_cast<std::uintptr_t>(pageSize - 1);
    std::uintptr_t pageStart = startAddr & ~pageMask;
    std::size_t pageLen = static_cast<std::size_t>(((endAddr + pageMask) & ~pageMask) - pageStart);

    if (::mprotect(reinterpret_cast<void *>(pageStart), pageLen, PROT_READ | PROT_WRITE | PROT_EXEC) != 0)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "mprotect(RWX) failed for COM_ParseLine patch");
        return false;
    }

    auto *base = static_cast<std::uint8_t *>(g_ComParseLineAddr);
    std::uint8_t opcode = enable ? 0xB6u : 0xBEu;
    for (std::size_t off : kComParseLinePatchOffsets)
        base[off] = opcode;

    __builtin___clear_cache(
        reinterpret_cast<char *>(base + 0x11),
        reinterpret_cast<char *>(base + 0x70));

    if (::mprotect(reinterpret_cast<void *>(pageStart), pageLen, PROT_READ | PROT_EXEC) != 0)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "mprotect(RX) restore failed for COM_ParseLine patch");
    }

    g_ComParseLinePatched = enable;
    return true;
}

void InitComParseLinePatch()
{
    g_ComParseLineAddr = nullptr;
    g_ComParseLineVerified = false;
    g_ComParseLinePatched = false;

    void *addr = nullptr;
    if (!g_GameConfig || !g_GameConfig->GetMemSig("COM_ParseLine", &addr) || !addr)
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve engine COM_ParseLine signature; cfg UTF-8 patch disabled");
        return;
    }

    if (!VerifyComParseLineBytes(static_cast<const std::uint8_t *>(addr)))
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "COM_ParseLine bytes did not match expected Linux x86 layout; cfg UTF-8 patch disabled");
        return;
    }

    g_ComParseLineAddr = addr;
    g_ComParseLineVerified = true;
    if (g_CfgUtf8FixCvar)
        SetComParseLinePatched(true);
}

void ShutdownComParseLinePatch()
{
    if (g_ComParseLinePatched)
        SetComParseLinePatched(false);
    g_ComParseLineAddr = nullptr;
    g_ComParseLineVerified = false;
    g_ComParseLinePatched = false;
}
#else
bool SetComParseLinePatched(bool)
{
    return false;
}

void InitComParseLinePatch()
{
}

void ShutdownComParseLinePatch()
{
}
#endif

void DestroyDetour(CDetour *&detour)
{
    if (!detour)
        return;
    detour->Destroy();
    detour = nullptr;
}

void OnCfgUtf8FixCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    bool next = ref.GetInt() != 0;
    g_CfgUtf8FixCvar = next;
    SetComParseLinePatched(next);
}

void OnPickerNullGuardCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_PickerNullGuardCvar = ref.GetInt() != 0;
}

void OnChainsawDropGuardCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_ChainsawDropGuardCvar = ref.GetInt() != 0;
}

void OnTraceListGuardCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_TraceListGuardCvar = ref.GetInt() != 0;
}

ConVar g_CvCfgUtf8Fix(
    "l4d2_fix_cfg_utf8", "1", FCVAR_NONE,
    "Patch Linux engine COM_ParseLine to load bytes unsigned so UTF-8 cfg comments are not split into commands.",
    true, 0.0f, true, 1.0f, OnCfgUtf8FixCvarChanged);

ConVar g_CvPickerNullGuard(
    "l4d2_fix_picker_null", "1", FCVAR_NONE,
    "Guard FindPickerEntityClass/FindPickerEntity/FindEntityClassForward against NULL CBasePlayer* (prevents console picker crash).",
    true, 0.0f, true, 1.0f, OnPickerNullGuardCvarChanged);

ConVar g_CvChainsawDropGuard(
    "l4d2_fix_chainsaw_drop", "1", FCVAR_NONE,
    "Refresh CChainsaw::m_pPlayer from m_hOwner before Drop and clear it after Drop to prevent dangling player RumbleEffect crashes.",
    true, 0.0f, true, 1.0f, OnChainsawDropGuardCvarChanged);

ConVar g_CvTraceListGuard(
    "l4d2_fix_tracelist_guard", "1", FCVAR_NONE,
    "Reset CGameMovement::m_pTraceListData on ProcessMovement exit and bypass stale cached entity pointers during UnblockPusher.",
    true, 0.0f, true, 1.0f, OnTraceListGuardCvarChanged);

ConVar *const g_AllConVars[] = {
    &g_CvCfgUtf8Fix,
    &g_CvPickerNullGuard,
    &g_CvChainsawDropGuard,
    &g_CvTraceListGuard,
};

void Command_EngineFixesStatus(const CCommand &)
{
    g_SMAPI->ConPrintf(
        "[L4D2 Engine Fixes] version=%s errors=%llu tick=%d\n",
        SMEXT_CONF_VERSION,
        static_cast<unsigned long long>(g_Stats.errors),
        gpGlobals ? gpGlobals->tickcount : -1);

    g_SMAPI->ConPrintf(
        "[L4D2 Engine Fixes] cfg_utf8(cvar=%d verified=%d patched=%d) picker_null(cvar=%d detours=%d/%d/%d blocked=%llu)\n",
        g_CfgUtf8FixCvar ? 1 : 0,
        g_ComParseLineVerified ? 1 : 0,
        g_ComParseLinePatched ? 1 : 0,
        g_PickerNullGuardCvar ? 1 : 0,
        g_FindPickerEntityClassDetour ? 1 : 0,
        g_FindPickerEntityDetour ? 1 : 0,
        g_FindEntityClassForwardDetour ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.pickerNullBlocked));

    g_SMAPI->ConPrintf(
        "[L4D2 Engine Fixes] chainsaw_drop(cvar=%d ready=%d detour=%d calls=%llu resynced=%llu) tracelist_guard(cvar=%d detours=%d/%d resets=%llu pusherGuarded=%llu)\n",
        g_ChainsawDropGuardCvar ? 1 : 0,
#if !defined(_WIN32)
        (g_FnChainsawUpdateOwnerAndViewmodel && g_ChainsawDropDetour) ? 1 : 0,
#else
        0,
#endif
        g_ChainsawDropDetour ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.chainsawDropCalls),
        static_cast<unsigned long long>(g_Stats.chainsawDropResynced),
        g_TraceListGuardCvar ? 1 : 0,
        g_ProcessMovementDetour ? 1 : 0,
        g_UnblockPusherDetour ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.traceListResets),
        static_cast<unsigned long long>(g_Stats.unblockPusherGuarded));
}

ConCommand g_StatusCommand(
    "sm_l4d2_engine_fixes_status",
    Command_EngineFixesStatus,
    "Show L4D2 Engine Fixes native patch/detour status and counters.",
    FCVAR_NONE);

void CreateDetours()
{
    void *addr = nullptr;
    if (g_GameConfig->GetMemSig("FindPickerEntityClass", &addr) && addr)
    {
        g_FindPickerEntityClassDetour = DETOUR_CREATE_STATIC(L4D2_FindPickerEntityClass, addr);
        if (g_FindPickerEntityClassDetour)
            g_FindPickerEntityClassDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }
    addr = nullptr;
    if (g_GameConfig->GetMemSig("FindPickerEntity", &addr) && addr)
    {
        g_FindPickerEntityDetour = DETOUR_CREATE_STATIC(L4D2_FindPickerEntity, addr);
        if (g_FindPickerEntityDetour)
            g_FindPickerEntityDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }
    addr = nullptr;
    if (g_GameConfig->GetMemSig("FindEntityClassForward", &addr) && addr)
    {
        g_FindEntityClassForwardDetour = DETOUR_CREATE_STATIC(L4D2_FindEntityClassForward, addr);
        if (g_FindEntityClassForwardDetour)
            g_FindEntityClassForwardDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }

    InitComParseLinePatch();

#if !defined(_WIN32)
    void *chainsawDropAddr = nullptr;
    void *chainsawUpdateOwnerAddr = nullptr;
    if (g_GameConfig->GetMemSig("CChainsaw::Drop", &chainsawDropAddr) && chainsawDropAddr &&
        g_GameConfig->GetMemSig("CChainsaw::UpdateOwnerAndViewmodel", &chainsawUpdateOwnerAddr) && chainsawUpdateOwnerAddr)
    {
        g_FnChainsawUpdateOwnerAndViewmodel = reinterpret_cast<FnChainsawUpdateOwnerAndViewmodel>(chainsawUpdateOwnerAddr);
        g_ChainsawDropDetour = DETOUR_CREATE_MEMBER(L4D2_CChainsaw_Drop, chainsawDropAddr);
        if (g_ChainsawDropDetour)
        {
            g_ChainsawDropDetour->EnableDetour();
        }
        else
        {
            g_FnChainsawUpdateOwnerAndViewmodel = nullptr;
            ++g_Stats.errors;
            smutils->LogError(myself, "Failed to create CChainsaw::Drop detour; chainsaw drop guard disabled");
        }
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CChainsaw::Drop/UpdateOwnerAndViewmodel signatures; chainsaw drop guard disabled");
    }

    void *processMovementAddr = nullptr;
    void *unblockPusherAddr = nullptr;
    if (g_GameConfig->GetMemSig("CGameMovement::ProcessMovement", &processMovementAddr) && processMovementAddr &&
        g_GameConfig->GetMemSig("CTerrorGameMovement::UnblockPusher", &unblockPusherAddr) && unblockPusherAddr)
    {
        g_ProcessMovementDetour = DETOUR_CREATE_MEMBER(L4D2_CGameMovement_ProcessMovement, processMovementAddr);
        g_UnblockPusherDetour = DETOUR_CREATE_MEMBER(L4D2_CTerrorGameMovement_UnblockPusher, unblockPusherAddr);
        if (g_ProcessMovementDetour && g_UnblockPusherDetour)
        {
            g_ProcessMovementDetour->EnableDetour();
            g_UnblockPusherDetour->EnableDetour();
        }
        else
        {
            DestroyDetour(g_UnblockPusherDetour);
            DestroyDetour(g_ProcessMovementDetour);
            ++g_Stats.errors;
            smutils->LogError(myself, "Failed to create CGameMovement::ProcessMovement / UnblockPusher detours; tracelist guard disabled");
        }
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CGameMovement::ProcessMovement / UnblockPusher signatures; tracelist guard disabled");
    }
#endif
}
} // namespace

L4D2EngineFixesExtension g_L4D2EngineFixes;
CGlobalVars *gpGlobals = nullptr;
SMEXT_LINK(&g_L4D2EngineFixes);

bool L4D2EngineFixesExtension::SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool)
{
    gpGlobals = ismm->GetCGlobals();
    if (!gpGlobals)
    {
        std::snprintf(error, maxlen, "Could not obtain CGlobalVars");
        return false;
    }

    ICvar *icvar = nullptr;
    GET_V_IFACE_CURRENT(GetEngineFactory, icvar, ICvar, CVAR_INTERFACE_VERSION);
    g_pCVar = icvar;
    return true;
}

bool L4D2EngineFixesExtension::SDK_OnLoad(char *error, size_t maxlength, bool late)
{
    g_Unloading = false;

    if (late)
    {
        std::snprintf(error, maxlength, "L4D2 Engine Fixes must be loaded during server startup; restart the server after installing it");
        return false;
    }

    if (std::strcmp(g_pSM->GetGameFolderName(), "left4dead2") != 0)
    {
        std::snprintf(error, maxlength, "L4D2 Engine Fixes only supports Left 4 Dead 2");
        return false;
    }

    char configError[256] = "";
    if (!gameconfs->LoadGameConfigFile("l4d2_engine_fixes.games", &g_GameConfig, configError, sizeof(configError)))
    {
        std::snprintf(error, maxlength, "Could not load l4d2_engine_fixes.games: %s", configError);
        return false;
    }

    CDetourManager::Init(g_pSM->GetScriptingEngine(), g_GameConfig);
    CreateDetours();

    sharesys->RegisterLibrary(myself, "l4d2_engine_fixes");

    g_RegisteredConVarCount = 0;
    for (ConVar *cv : g_AllConVars)
    {
        if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, cv))
        {
            std::snprintf(error, maxlength, "Could not register ConVar %s", cv->GetName());
            SDK_OnUnload();
            return false;
        }
        ++g_RegisteredConVarCount;
    }

    g_CfgUtf8FixCvar = g_CvCfgUtf8Fix.GetInt() != 0;
    g_PickerNullGuardCvar = g_CvPickerNullGuard.GetInt() != 0;
    g_ChainsawDropGuardCvar = g_CvChainsawDropGuard.GetInt() != 0;
    g_TraceListGuardCvar = g_CvTraceListGuard.GetInt() != 0;
    SetComParseLinePatched(g_CfgUtf8FixCvar);

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_StatusCommand))
    {
        std::snprintf(error, maxlength, "Could not register sm_l4d2_engine_fixes_status");
        SDK_OnUnload();
        return false;
    }
    g_StatusCommandRegistered = true;

    return true;
}

void L4D2EngineFixesExtension::SDK_OnUnload()
{
    g_Unloading = true;

    if (g_StatusCommandRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_StatusCommand);
        g_StatusCommandRegistered = false;
    }
    while (g_RegisteredConVarCount > 0)
    {
        --g_RegisteredConVarCount;
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, g_AllConVars[g_RegisteredConVarCount]);
    }

    DestroyDetour(g_UnblockPusherDetour);
    DestroyDetour(g_ProcessMovementDetour);
    DestroyDetour(g_ChainsawDropDetour);
    DestroyDetour(g_FindEntityClassForwardDetour);
    DestroyDetour(g_FindPickerEntityDetour);
    DestroyDetour(g_FindPickerEntityClassDetour);
#if !defined(_WIN32)
    g_FnChainsawUpdateOwnerAndViewmodel = nullptr;
#endif
    ShutdownComParseLinePatch();

    if (g_GameConfig)
    {
        gameconfs->CloseGameConfigFile(g_GameConfig);
        g_GameConfig = nullptr;
    }
}
