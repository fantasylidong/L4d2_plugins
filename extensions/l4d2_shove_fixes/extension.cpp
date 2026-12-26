#include "extension.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>

#include <basehandle.h>
#include <dt_send.h>
#include <edict.h>
#include <eiface.h>
#include <gametrace.h>
#include <icvar.h>
#include <ihandleentity.h>
#include <iserverunknown.h>
#include <mathlib/vector.h>
#include <tier1/convar.h>

#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Winvalid-offsetof"
static_assert(__builtin_offsetof(CGameTrace, m_pEnt) == 0x4c, "Unexpected CGameTrace::m_pEnt offset");
#pragma GCC diagnostic pop
#endif

SH_DECL_HOOK0_void(IServerGameDLL, LevelShutdown, SH_NOATTRIB, 0);

namespace
{
constexpr int kMaxClients = 64;
constexpr int kMaxEdicts = 2048;

constexpr int kTeamSurvivor = 2;
constexpr int kTeamInfected = 3;
constexpr int kZombieJockey = 5;
constexpr std::uint8_t kLifeAlive = 0;

// CTerrorWeapon swing hit tracking & CUserCmd binary layout (verified on L4D2 2.2.4.3)
constexpr int kWeaponMaxHitEntities = 128;
constexpr int kWeaponSwingToUpgradedAmmoDelta = 0x230;
constexpr int kWeaponHitEntitiesFromSwingTimer = 0x28;
constexpr int kWeaponHitCountBeforeUpgradedAmmo = 8;

constexpr std::size_t kUserCmdSize = 88;
constexpr std::size_t kUserCmdButtonsOffset = 36;
constexpr std::uint32_t kInAttack = 1u << 0;
constexpr std::uint32_t kInAttack2 = 1u << 11;

struct ShoveFixesStats
{
    std::uint64_t jockeyRescueOnHit = 0;
    std::uint64_t jockeyRescueSwingFallback = 0;
    std::uint64_t shoveLagCompExtended = 0;
    std::uint64_t errors = 0;
};

IServerGameClients *g_ServerClients = nullptr;
IServerGameDLL *g_ServerGameDLL = nullptr;
ISDKHooks *g_SDKHooks = nullptr;
IGameConfig *g_GameConfig = nullptr;

bool g_Unloading = false;
bool g_LevelShutdownHooked = false;
bool g_EntityListenerAdded = false;
bool g_ClientListenerAdded = false;
int g_RegisteredConVarCount = 0;
bool g_StatusCommandRegistered = false;

CDetour *g_WeaponOnHitDetour = nullptr;
CDetour *g_TestSwingCollisionDetour = nullptr;
CDetour *g_WeaponDoSwingDetour = nullptr;
CDetour *g_WantsLagCompDetour = nullptr;

int g_WeaponOnHitVtableIndex = -1;
int g_WeaponDoSwingVtableIndex = -1;
int g_WantsLagCompVtableIndex = -1;

int g_OwnerEntityOffset = -1;
int g_WeaponOwnerOffset = -1;
int g_WeaponHitEntitiesOffset = -1;
int g_WeaponHitCountOffset = -1;
int g_OriginOffset = -1;
int g_LifeStateOffset = -1;
int g_PlayerTeamOffset = -1;
int g_ZombieClassOffset = -1;
int g_JockeyAttackerOffset = -1;

bool g_JockeyShoveRescueCvar = true;
bool g_ShoveLagCompCvar = true;

bool g_InJockeyShoveRedirect = false;
CBaseEntity *g_DoSwingPlayer = nullptr;

ShoveFixesStats g_Stats;

template <typename T>
class ScopedValueGuard final
{
public:
    ScopedValueGuard(T &slot, T next) : m_Slot(slot), m_Prev(slot) { m_Slot = next; }
    ~ScopedValueGuard() { m_Slot = m_Prev; }

    ScopedValueGuard(const ScopedValueGuard &) = delete;
    ScopedValueGuard &operator=(const ScopedValueGuard &) = delete;

private:
    T &m_Slot;
    T m_Prev;
};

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

inline CBaseHandle ReadHandleField(const void *base, int offset)
{
    return CBaseHandle(ReadField<unsigned long>(base, offset));
}

inline Vector ReadVectorField(const void *base, int offset)
{
    const auto coords = ReadField<std::array<float, 3>>(base, offset);
    return Vector(coords[0], coords[1], coords[2]);
}

inline int EntityToIndex(CBaseEntity *ent)
{
    if (!ent)
        return -1;
    const CBaseHandle &handle = reinterpret_cast<IServerUnknown *>(ent)->GetRefEHandle();
    if (!handle.IsValid())
        return -1;
    int idx = handle.GetEntryIndex();
    return (idx >= 0 && idx <= kMaxEdicts) ? idx : -1;
}

inline CBaseEntity *GetEntityFromHandleField(const void *ent, int offset, int *outIndex = nullptr)
{
    if (outIndex)
        *outIndex = -1;
    if (!ent || offset < 0)
        return nullptr;

    CBaseHandle handle = ReadHandleField(ent, offset);
    if (!handle.IsValid())
        return nullptr;

    int idx = handle.GetEntryIndex();
    if (idx < 0 || idx > kMaxEdicts)
        return nullptr;

    CBaseEntity *target = gamehelpers->ReferenceToEntity(idx);
    if (!target)
        return nullptr;

    const CBaseHandle &targetHandle = reinterpret_cast<IServerUnknown *>(target)->GetRefEHandle();
    if (targetHandle != handle)
        return nullptr;

    if (outIndex)
        *outIndex = idx;
    return target;
}

inline int ReadPlayerTeam(const CBaseEntity *ent)
{
    return (ent && g_PlayerTeamOffset >= 0) ? ReadField<int>(ent, g_PlayerTeamOffset) : 0;
}

inline int ReadZombieClass(const CBaseEntity *ent)
{
    return (ent && g_ZombieClassOffset >= 0) ? ReadField<int>(ent, g_ZombieClassOffset) : -1;
}

inline bool IsEntityAlive(const CBaseEntity *ent)
{
    return ent && g_LifeStateOffset >= 0 && ReadField<std::uint8_t>(ent, g_LifeStateOffset) == kLifeAlive;
}

inline bool IsClientInGameFast(int client, IGamePlayer **outPlayer = nullptr)
{
    if (outPlayer)
        *outPlayer = nullptr;
    if (!gpGlobals || client < 1 || client > gpGlobals->maxClients || client > kMaxClients)
        return false;
    IGamePlayer *gp = playerhelpers->GetGamePlayer(client);
    if (!gp || !gp->IsInGame())
        return false;
    if (outPlayer)
        *outPlayer = gp;
    return true;
}

CBaseEntity *GetWeaponPlayerOwner(const CBaseEntity *weapon, int *outIndex = nullptr)
{
    if (outIndex)
        *outIndex = -1;
    if (!weapon)
        return nullptr;

    int ownerOffs = (g_WeaponOwnerOffset >= 0) ? g_WeaponOwnerOffset : g_OwnerEntityOffset;
    if (ownerOffs < 0)
        return nullptr;

    int ownerIdx = -1;
    CBaseEntity *owner = GetEntityFromHandleField(weapon, ownerOffs, &ownerIdx);
    if (!owner || !IsClientInGameFast(ownerIdx))
        return nullptr;

    if (outIndex)
        *outIndex = ownerIdx;
    return owner;
}

bool HasWeaponHitEntity(const CBaseEntity *weapon, const CBaseEntity *ent)
{
    if (!weapon || !ent || g_WeaponHitEntitiesOffset < 0 || g_WeaponHitCountOffset < 0)
        return false;

    int count = ReadField<int>(weapon, g_WeaponHitCountOffset);
    if (count <= 0)
        return false;
    if (count > kWeaponMaxHitEntities)
        count = kWeaponMaxHitEntities;

    const CBaseHandle &targetHandle = reinterpret_cast<const IServerUnknown *>(ent)->GetRefEHandle();
    if (!targetHandle.IsValid())
        return false;

    const unsigned long rawTarget = static_cast<unsigned long>(targetHandle.ToInt());
    for (int i = 0; i < count; ++i)
    {
        if (ReadField<unsigned long>(weapon, g_WeaponHitEntitiesOffset + i * 4) == rawTarget)
            return true;
    }
    return false;
}

void MarkWeaponHitEntity(CBaseEntity *weapon, const CBaseEntity *ent)
{
    if (!weapon || !ent || g_WeaponHitEntitiesOffset < 0 || g_WeaponHitCountOffset < 0)
        return;

    if (HasWeaponHitEntity(weapon, ent))
        return;

    int count = ReadField<int>(weapon, g_WeaponHitCountOffset);
    if (count < 0 || count >= kWeaponMaxHitEntities)
        return;

    const CBaseHandle &handle = reinterpret_cast<const IServerUnknown *>(ent)->GetRefEHandle();
    if (!handle.IsValid())
        return;

    WriteField<unsigned long>(weapon, g_WeaponHitEntitiesOffset + count * 4, static_cast<unsigned long>(handle.ToInt()));
    WriteField<int>(weapon, g_WeaponHitCountOffset, count + 1);
}

void CallWeaponOnHitVirtual(CBaseEntity *weapon, CGameTrace *tr, const Vector *vecDir, bool bFirstHit)
{
    if (!weapon || !tr || !vecDir || g_WeaponOnHitVtableIndex < 0)
        return;

    void **vtable = *reinterpret_cast<void ***>(weapon);
    if (!vtable || !vtable[g_WeaponOnHitVtableIndex])
        return;

#if defined _WIN32
    using WeaponOnHitFn = bool(__thiscall *)(CBaseEntity *, CGameTrace *, const Vector *, bool);
#else
    using WeaponOnHitFn = bool(*)(CBaseEntity *, CGameTrace *, const Vector *, bool);
#endif
    (void)reinterpret_cast<WeaponOnHitFn>(vtable[g_WeaponOnHitVtableIndex])(weapon, tr, vecDir, bFirstHit);
}

CBaseEntity *FindRidingJockeyForShoveRescue(const CBaseEntity *owner, const CBaseEntity *teammate)
{
    if (!owner || !teammate || owner == teammate || g_JockeyAttackerOffset < 0)
        return nullptr;

    if (ReadPlayerTeam(owner) != kTeamSurvivor || !IsEntityAlive(owner))
        return nullptr;

    int teammateIdx = EntityToIndex(const_cast<CBaseEntity *>(teammate));
    if (!IsClientInGameFast(teammateIdx) || ReadPlayerTeam(teammate) != kTeamSurvivor || !IsEntityAlive(teammate))
        return nullptr;

    int jockeyIdx = -1;
    CBaseEntity *jockey = GetEntityFromHandleField(teammate, g_JockeyAttackerOffset, &jockeyIdx);
    if (!jockey || !IsClientInGameFast(jockeyIdx))
        return nullptr;

    if (ReadPlayerTeam(jockey) != kTeamInfected || ReadZombieClass(jockey) != kZombieJockey || !IsEntityAlive(jockey))
        return nullptr;

    return jockey;
}

bool RedirectShoveToRidingJockey(
    CBaseEntity *weapon,
    CBaseEntity *jockey,
    CGameTrace *tr,
    const Vector *vecDir,
    bool fromSwingFallback)
{
    if (!weapon || !jockey || !tr || !vecDir || g_WeaponOnHitVtableIndex < 0)
        return false;

    if (HasWeaponHitEntity(weapon, jockey))
        return false;

    // Mirror engine CTerrorWeapon::OnHit handling for m_pounceAttacker/m_pummelAttacker:
    // mark the attacker hit first, swap tr->m_pEnt to the attacker, invoke weapon->OnHit
    // virtually (preserving Left4DHooks / plugin forwards and invoking OnStunned -> OnRideEnded
    // + OnShovedBySurvivor), and restore tr->m_pEnt without altering the swing abort return value.
    MarkWeaponHitEntity(weapon, jockey);

    CBaseEntity *savedEnt = tr->m_pEnt;
    tr->m_pEnt = jockey;
    {
        ScopedValueGuard<bool> redirectGuard(g_InJockeyShoveRedirect, true);
        CallWeaponOnHitVirtual(weapon, tr, vecDir, true);
    }
    tr->m_pEnt = savedEnt;

    if (fromSwingFallback)
        ++g_Stats.jockeyRescueSwingFallback;
    else
        ++g_Stats.jockeyRescueOnHit;
    return true;
}
} // namespace

// Part 1A: CTerrorWeapon::OnHit forwards shoves hitting a teammate pinned by a Hunter or Charger
// before checking z_gun_survivor_friend_push, but omits m_jockeyAttacker.
DETOUR_DECL_MEMBER3(L4D2_Weapon_OnHit, bool, CGameTrace *, tr, const Vector *, vecDir, bool, bFirstHit)
{
    if (g_JockeyShoveRescueCvar && bFirstHit && !g_InJockeyShoveRedirect && tr && vecDir && tr->m_pEnt)
    {
        CBaseEntity *weapon = reinterpret_cast<CBaseEntity *>(this);
        CBaseEntity *owner = GetWeaponPlayerOwner(weapon);
        CBaseEntity *jockey = FindRidingJockeyForShoveRescue(owner, tr->m_pEnt);
        if (jockey)
            RedirectShoveToRidingJockey(weapon, jockey, tr, vecDir, false);
    }

    return DETOUR_MEMBER_CALL(L4D2_Weapon_OnHit)(tr, vecDir, bFirstHit);
}

// Part 1B: CTerrorWeapon::TestSwingCollision skips calling OnHit (while still calling MarkAsHit)
// when a swept teammate is airborne or outside z_gun_survivor_shove_dot (0.95 / 18.2 deg), and
// CBaseBeltItem::OnHit returns false on teammates without calling CTerrorWeapon::OnHit.
DETOUR_DECL_MEMBER1(L4D2_TestSwingCollision, bool, const Vector *, vecDir)
{
    CBaseEntity *weapon = reinterpret_cast<CBaseEntity *>(this);
    const bool trackHits = g_JockeyShoveRescueCvar && !g_InJockeyShoveRedirect && vecDir &&
                           g_WeaponHitEntitiesOffset >= 0 && g_WeaponHitCountOffset >= 0;

    int prevHitCount = 0;
    if (trackHits)
    {
        prevHitCount = ReadField<int>(weapon, g_WeaponHitCountOffset);
        if (prevHitCount < 0)
            prevHitCount = 0;
        else if (prevHitCount > kWeaponMaxHitEntities)
            prevHitCount = kWeaponMaxHitEntities;
    }

    bool hit = DETOUR_MEMBER_CALL(L4D2_TestSwingCollision)(vecDir);

    if (trackHits)
    {
        int newHitCount = ReadField<int>(weapon, g_WeaponHitCountOffset);
        if (newHitCount > kWeaponMaxHitEntities)
            newHitCount = kWeaponMaxHitEntities;

        if (newHitCount > prevHitCount)
        {
            int ownerIdx = -1;
            CBaseEntity *owner = GetWeaponPlayerOwner(weapon, &ownerIdx);
            if (owner && ReadPlayerTeam(owner) == kTeamSurvivor && IsEntityAlive(owner))
            {
                const int scanEnd = newHitCount;
                for (int i = prevHitCount; i < scanEnd; ++i)
                {
                    CBaseEntity *teammate = GetEntityFromHandleField(weapon, g_WeaponHitEntitiesOffset + i * 4);
                    CBaseEntity *jockey = FindRidingJockeyForShoveRescue(owner, teammate);
                    if (!jockey || HasWeaponHitEntity(weapon, jockey))
                        continue;

                    Vector startPos(0.0f, 0.0f, 0.0f);
                    IGamePlayer *ownerPlayer = nullptr;
                    if (g_ServerClients && IsClientInGameFast(ownerIdx, &ownerPlayer) && ownerPlayer && ownerPlayer->GetEdict())
                    {
                        g_ServerClients->ClientEarPosition(ownerPlayer->GetEdict(), &startPos);
                    }
                    else if (g_OriginOffset >= 0)
                    {
                        startPos = ReadVectorField(owner, g_OriginOffset);
                        startPos.z += 56.0f;
                    }

                    Vector endPos = startPos + (*vecDir) * 32.0f;
                    if (g_OriginOffset >= 0)
                    {
                        endPos = ReadVectorField(teammate, g_OriginOffset);
                        endPos.z += 52.0f;
                    }

                    CGameTrace tr;
                    tr.startpos = startPos;
                    tr.endpos = endPos;
                    tr.plane.normal = Vector(-vecDir->x, -vecDir->y, -vecDir->z);
                    tr.plane.dist = 0.0f;
                    tr.plane.type = 0;
                    tr.plane.signbits = 0;
                    tr.fraction = 0.5f;
                    tr.contents = 0;
                    tr.dispFlags = 0;
                    tr.allsolid = false;
                    tr.startsolid = false;
                    tr.fractionleftsolid = 0.0f;
                    tr.surface.name = "**empty**";
                    tr.surface.surfaceProps = 0;
                    tr.surface.flags = 0;
                    tr.hitgroup = 0;
                    tr.physicsbone = 0;
                    tr.m_pEnt = jockey;
                    tr.hitbox = 0;

                    RedirectShoveToRidingJockey(weapon, jockey, &tr, vecDir, true);
                }
            }
        }
    }

    return hit;
}

// Part 2: Track the active survivor executing CTerrorWeapon::DoSwing() so
// CTerrorPlayer::WantsLagCompensationOnEntity does not drop lag compensation after 5 ticks
// (50ms on 100-tick servers) when M2 is tapped rather than held throughout the 0.2s shove sweep.
DETOUR_DECL_MEMBER0(L4D2_Weapon_DoSwing, void)
{
    if (!g_ShoveLagCompCvar)
    {
        DETOUR_MEMBER_CALL(L4D2_Weapon_DoSwing)();
        return;
    }

    CBaseEntity *weapon = reinterpret_cast<CBaseEntity *>(this);
    CBaseEntity *owner = GetWeaponPlayerOwner(weapon);
    if (owner && ReadPlayerTeam(owner) == kTeamSurvivor && IsEntityAlive(owner))
    {
        ScopedValueGuard<CBaseEntity *> swingGuard(g_DoSwingPlayer, owner);
        DETOUR_MEMBER_CALL(L4D2_Weapon_DoSwing)();
        return;
    }

    DETOUR_MEMBER_CALL(L4D2_Weapon_DoSwing)();
}

DETOUR_DECL_MEMBER3(
    L4D2_WantsLagCompensationOnEntity,
    bool,
    const CBaseEntity *,
    pEntity,
    const void *,
    pCmd,
    const void *,
    pEntityTransmitBits)
{
    // 1-pointer fast path for all gunshots, melee primaries, and non-shove lagcomp calls
    if (!g_ShoveLagCompCvar || reinterpret_cast<const CBaseEntity *>(this) != g_DoSwingPlayer || !pCmd)
        return DETOUR_MEMBER_CALL(L4D2_WantsLagCompensationOnEntity)(pEntity, pCmd, pEntityTransmitBits);

    const std::uint32_t buttons = ReadField<std::uint32_t>(pCmd, static_cast<int>(kUserCmdButtonsOffset));
    if ((buttons & (kInAttack | kInAttack2)) == 0)
    {
        alignas(4) std::uint8_t cmdCopy[kUserCmdSize];
        std::memcpy(cmdCopy, pCmd, kUserCmdSize);
        WriteField<std::uint32_t>(cmdCopy, static_cast<int>(kUserCmdButtonsOffset), buttons | kInAttack2);
        ++g_Stats.shoveLagCompExtended;
        return DETOUR_MEMBER_CALL(L4D2_WantsLagCompensationOnEntity)(pEntity, cmdCopy, pEntityTransmitBits);
    }

    return DETOUR_MEMBER_CALL(L4D2_WantsLagCompensationOnEntity)(pEntity, pCmd, pEntityTransmitBits);
}

namespace
{
void DestroyDetour(CDetour *&detour)
{
    if (!detour)
        return;
    detour->Destroy();
    detour = nullptr;
}

void EnsurePlayerVirtualDetours(CBaseEntity *player)
{
    if (!player || g_WantsLagCompDetour || g_WantsLagCompVtableIndex < 0)
        return;

    void **vtable = *reinterpret_cast<void ***>(player);
    if (!vtable || !vtable[g_WantsLagCompVtableIndex])
        return;

    int playerIdx = EntityToIndex(player);
    IGamePlayer *gamePlayer = (playerIdx >= 1 && playerIdx <= kMaxClients) ? playerhelpers->GetGamePlayer(playerIdx) : nullptr;
    if (gamePlayer && gamePlayer->IsFakeClient())
        return;

    g_WantsLagCompDetour = DETOUR_CREATE_MEMBER(L4D2_WantsLagCompensationOnEntity, vtable[g_WantsLagCompVtableIndex]);
    if (g_WantsLagCompDetour)
        g_WantsLagCompDetour->EnableDetour();
}

void OnJockeyShoveRescueCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_JockeyShoveRescueCvar = ref.GetInt() != 0;
}

void OnShoveLagCompCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_ShoveLagCompCvar = ref.GetInt() != 0;
}

ConVar g_CvJockeyShoveRescue(
    "l4d2_fix_jockey_shove_rescue", "1", FCVAR_NONE,
    "Forward teammate shoves onto a riding Jockey (fixes z_gun_survivor_friend_push 0, airborne/off-angle teammate misses, and belt-item shoves).",
    true, 0.0f, true, 1.0f, OnJockeyShoveRescueCvarChanged);

ConVar g_CvShoveLagComp(
    "l4d2_fix_shove_lagcomp", "1", FCVAR_NONE,
    "Keep lag compensation active throughout CTerrorWeapon::DoSwing() on 60/100-tick servers when M2 is tapped rather than held.",
    true, 0.0f, true, 1.0f, OnShoveLagCompCvarChanged);

ConVar *const g_AllConVars[] = {
    &g_CvJockeyShoveRescue,
    &g_CvShoveLagComp,
};

void Command_ShoveFixesStatus(const CCommand &)
{
    g_SMAPI->ConPrintf(
        "[L4D2 Shove Fixes] version=%s errors=%llu tick=%d\n",
        SMEXT_CONF_VERSION,
        static_cast<unsigned long long>(g_Stats.errors),
        gpGlobals ? gpGlobals->tickcount : -1);

    g_SMAPI->ConPrintf(
        "[L4D2 Shove Fixes] jockey_rescue(cvar=%d detours=%d/%d hitOffs=%d onHit=%llu fallback=%llu) lagcomp(cvar=%d detours=%d/%d extended=%llu)\n",
        g_JockeyShoveRescueCvar ? 1 : 0,
        g_WeaponOnHitDetour ? 1 : 0,
        g_TestSwingCollisionDetour ? 1 : 0,
        (g_WeaponHitEntitiesOffset >= 0 && g_WeaponHitCountOffset >= 0) ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.jockeyRescueOnHit),
        static_cast<unsigned long long>(g_Stats.jockeyRescueSwingFallback),
        g_ShoveLagCompCvar ? 1 : 0,
        g_WeaponDoSwingDetour ? 1 : 0,
        g_WantsLagCompDetour ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.shoveLagCompExtended));
}

ConCommand g_StatusCommand(
    "sm_l4d2_shove_fixes_status",
    Command_ShoveFixesStatus,
    "Show L4D2 Shove Fixes native detour status and counters.",
    FCVAR_NONE);

bool ResolveSendProps(char *error, size_t maxlength)
{
    sm_sendprop_info_t info;

    if (!gamehelpers->FindSendPropInfo("CBaseEntity", "m_hOwnerEntity", &info))
    {
        std::snprintf(error, maxlength, "Missing SendProp CBaseEntity::m_hOwnerEntity");
        return false;
    }
    g_OwnerEntityOffset = static_cast<int>(info.actual_offset);

    if (!gamehelpers->FindSendPropInfo("CBaseEntity", "m_vecOrigin", &info))
    {
        std::snprintf(error, maxlength, "Missing SendProp CBaseEntity::m_vecOrigin");
        return false;
    }
    g_OriginOffset = static_cast<int>(info.actual_offset);

    if (!gamehelpers->FindSendPropInfo("CBasePlayer", "m_lifeState", &info))
    {
        std::snprintf(error, maxlength, "Missing SendProp CBasePlayer::m_lifeState");
        return false;
    }
    g_LifeStateOffset = static_cast<int>(info.actual_offset);

    if (!gamehelpers->FindSendPropInfo("CTerrorPlayer", "m_iTeamNum", &info))
    {
        std::snprintf(error, maxlength, "Missing SendProp CTerrorPlayer::m_iTeamNum");
        return false;
    }
    g_PlayerTeamOffset = static_cast<int>(info.actual_offset);

    if (!gamehelpers->FindSendPropInfo("CTerrorPlayer", "m_zombieClass", &info))
    {
        std::snprintf(error, maxlength, "Missing SendProp CTerrorPlayer::m_zombieClass");
        return false;
    }
    g_ZombieClassOffset = static_cast<int>(info.actual_offset);

    if (!gamehelpers->FindSendPropInfo("CTerrorPlayer", "m_jockeyAttacker", &info))
    {
        std::snprintf(error, maxlength, "Missing SendProp CTerrorPlayer::m_jockeyAttacker");
        return false;
    }
    g_JockeyAttackerOffset = static_cast<int>(info.actual_offset);

    if (gamehelpers->FindSendPropInfo("CBaseCombatWeapon", "m_hOwner", &info))
        g_WeaponOwnerOffset = static_cast<int>(info.actual_offset);

    g_WeaponHitEntitiesOffset = -1;
    g_WeaponHitCountOffset = -1;
    sm_sendprop_info_t swingTimerInfo;
    sm_sendprop_info_t upgradedAmmoInfo;
    if (gamehelpers->FindSendPropInfo("CTerrorWeapon", "m_swingTimer", &swingTimerInfo) &&
        gamehelpers->FindSendPropInfo("CTerrorWeapon", "m_nUpgradedPrimaryAmmoLoaded", &upgradedAmmoInfo))
    {
        const int swingTimerOffs = static_cast<int>(swingTimerInfo.actual_offset);
        const int upgradedAmmoOffs = static_cast<int>(upgradedAmmoInfo.actual_offset);
        if (upgradedAmmoOffs - swingTimerOffs == kWeaponSwingToUpgradedAmmoDelta)
        {
            g_WeaponHitEntitiesOffset = swingTimerOffs + kWeaponHitEntitiesFromSwingTimer;
            g_WeaponHitCountOffset = upgradedAmmoOffs - kWeaponHitCountBeforeUpgradedAmmo;
        }
        else
        {
            ++g_Stats.errors;
            smutils->LogError(
                myself,
                "Unexpected CTerrorWeapon layout (m_swingTimer=%d, m_nUpgradedPrimaryAmmoLoaded=%d); TestSwingCollision fallback disabled",
                swingTimerOffs,
                upgradedAmmoOffs);
        }
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Missing CTerrorWeapon m_swingTimer/m_nUpgradedPrimaryAmmoLoaded; TestSwingCollision fallback disabled");
    }

    return true;
}

void CreateDetours()
{
    void *addr = nullptr;
    if (g_GameConfig->GetMemSig("CTerrorWeapon::OnHit", &addr) && addr)
    {
        g_WeaponOnHitDetour = DETOUR_CREATE_MEMBER(L4D2_Weapon_OnHit, addr);
        if (g_WeaponOnHitDetour)
            g_WeaponOnHitDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CTerrorWeapon::OnHit signature; jockey shove OnHit rescue disabled");
    }

    addr = nullptr;
    if (g_GameConfig->GetMemSig("CTerrorWeapon::TestSwingCollision", &addr) && addr)
    {
        g_TestSwingCollisionDetour = DETOUR_CREATE_MEMBER(L4D2_TestSwingCollision, addr);
        if (g_TestSwingCollisionDetour)
            g_TestSwingCollisionDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CTerrorWeapon::TestSwingCollision signature; jockey shove swing fallback disabled");
    }

    addr = nullptr;
    if (g_GameConfig->GetMemSig("CTerrorWeapon::DoSwing", &addr) && addr)
    {
        g_WeaponDoSwingDetour = DETOUR_CREATE_MEMBER(L4D2_Weapon_DoSwing, addr);
        if (g_WeaponDoSwingDetour)
            g_WeaponDoSwingDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CTerrorWeapon::DoSwing signature; falling back to vtable if available");
    }

    addr = nullptr;
    if (g_GameConfig->GetMemSig("CTerrorPlayer::WantsLagCompensationOnEntity", &addr) && addr)
    {
        g_WantsLagCompDetour = DETOUR_CREATE_MEMBER(L4D2_WantsLagCompensationOnEntity, addr);
        if (g_WantsLagCompDetour)
            g_WantsLagCompDetour->EnableDetour();
        else
            ++g_Stats.errors;
    }
#if !defined(_WIN32)
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve CTerrorPlayer::WantsLagCompensationOnEntity signature; shove lagcomp fix disabled");
    }
#endif
}
} // namespace

L4D2ShoveFixesExtension g_L4D2ShoveFixes;
CGlobalVars *gpGlobals = nullptr;
SMEXT_LINK(&g_L4D2ShoveFixes);

bool L4D2ShoveFixesExtension::SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool)
{
    gpGlobals = ismm->GetCGlobals();
    if (!gpGlobals)
    {
        std::snprintf(error, maxlen, "Could not obtain CGlobalVars");
        return false;
    }

    ICvar *icvar = nullptr;
    GET_V_IFACE_CURRENT(GetEngineFactory, icvar, ICvar, CVAR_INTERFACE_VERSION);
    GET_V_IFACE_ANY(GetServerFactory, g_ServerClients, IServerGameClients, INTERFACEVERSION_SERVERGAMECLIENTS);
    GET_V_IFACE_ANY(GetServerFactory, g_ServerGameDLL, IServerGameDLL, INTERFACEVERSION_SERVERGAMEDLL);
    g_pCVar = icvar;

    SH_ADD_HOOK(IServerGameDLL, LevelShutdown, g_ServerGameDLL, SH_MEMBER(this, &L4D2ShoveFixesExtension::Hook_LevelShutdown), false);
    g_LevelShutdownHooked = true;
    return true;
}

bool L4D2ShoveFixesExtension::SDK_OnMetamodUnload(char *, size_t)
{
    if (g_LevelShutdownHooked && g_ServerGameDLL)
    {
        SH_REMOVE_HOOK(IServerGameDLL, LevelShutdown, g_ServerGameDLL, SH_MEMBER(this, &L4D2ShoveFixesExtension::Hook_LevelShutdown), false);
        g_LevelShutdownHooked = false;
    }
    return true;
}

bool L4D2ShoveFixesExtension::SDK_OnLoad(char *error, size_t maxlength, bool late)
{
    g_Unloading = false;

    if (late)
    {
        std::snprintf(error, maxlength, "L4D2 Shove Fixes must be loaded during server startup; restart the server after installing it");
        return false;
    }

    if (std::strcmp(g_pSM->GetGameFolderName(), "left4dead2") != 0)
    {
        std::snprintf(error, maxlength, "L4D2 Shove Fixes only supports Left 4 Dead 2");
        return false;
    }

    char configError[256] = "";
    if (!gameconfs->LoadGameConfigFile("l4d2_shove_fixes.games", &g_GameConfig, configError, sizeof(configError)))
    {
        std::snprintf(error, maxlength, "Could not load l4d2_shove_fixes.games: %s", configError);
        return false;
    }

    g_GameConfig->GetOffset("CTerrorWeapon::OnHit", &g_WeaponOnHitVtableIndex);
    g_GameConfig->GetOffset("CTerrorWeapon::DoSwing", &g_WeaponDoSwingVtableIndex);
    g_GameConfig->GetOffset("CTerrorPlayer::WantsLagCompensationOnEntity", &g_WantsLagCompVtableIndex);

    if (!ResolveSendProps(error, maxlength))
    {
        SDK_OnUnload();
        return false;
    }

    CDetourManager::Init(g_pSM->GetScriptingEngine(), g_GameConfig);
    CreateDetours();

    playerhelpers->AddClientListener(this);
    g_ClientListenerAdded = true;

    sharesys->AddDependency(myself, "sdkhooks.ext", false, true);
    sharesys->RegisterLibrary(myself, "l4d2_shove_fixes");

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
    g_JockeyShoveRescueCvar = g_CvJockeyShoveRescue.GetInt() != 0;
    g_ShoveLagCompCvar = g_CvShoveLagComp.GetInt() != 0;

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_StatusCommand))
    {
        std::snprintf(error, maxlength, "Could not register sm_l4d2_shove_fixes_status");
        SDK_OnUnload();
        return false;
    }
    g_StatusCommandRegistered = true;

    return true;
}

void L4D2ShoveFixesExtension::SDK_OnAllLoaded()
{
    SM_GET_LATE_IFACE(SDKHOOKS, g_SDKHooks);
    if (g_SDKHooks && !g_EntityListenerAdded)
    {
        g_SDKHooks->AddEntityListener(this);
        g_EntityListenerAdded = true;
    }
}

void L4D2ShoveFixesExtension::NotifyInterfaceDrop(SMInterface *pInterface)
{
    if (pInterface == g_SDKHooks)
    {
        g_SDKHooks = nullptr;
        g_EntityListenerAdded = false;
    }
}

void L4D2ShoveFixesExtension::SDK_OnUnload()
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

    if (g_LevelShutdownHooked && g_ServerGameDLL)
    {
        SH_REMOVE_HOOK(IServerGameDLL, LevelShutdown, g_ServerGameDLL, SH_MEMBER(this, &L4D2ShoveFixesExtension::Hook_LevelShutdown), false);
        g_LevelShutdownHooked = false;
    }

    if (g_EntityListenerAdded && g_SDKHooks)
    {
        g_SDKHooks->RemoveEntityListener(this);
        g_EntityListenerAdded = false;
    }
    if (g_ClientListenerAdded)
    {
        playerhelpers->RemoveClientListener(this);
        g_ClientListenerAdded = false;
    }

    DestroyDetour(g_WantsLagCompDetour);
    DestroyDetour(g_WeaponDoSwingDetour);
    DestroyDetour(g_TestSwingCollisionDetour);
    DestroyDetour(g_WeaponOnHitDetour);

    if (g_GameConfig)
    {
        gameconfs->CloseGameConfigFile(g_GameConfig);
        g_GameConfig = nullptr;
    }

    g_InJockeyShoveRedirect = false;
    g_DoSwingPlayer = nullptr;
}

void L4D2ShoveFixesExtension::Hook_LevelShutdown()
{
    g_InJockeyShoveRedirect = false;
    g_DoSwingPlayer = nullptr;
}

void L4D2ShoveFixesExtension::OnEntityCreated(CBaseEntity *pEntity, const char *classname)
{
    if (!pEntity || !classname)
        return;

    if (!g_WeaponDoSwingDetour && g_WeaponDoSwingVtableIndex >= 0 &&
        classname[0] == 'w' && std::strcmp(classname, "weapon_pistol") == 0)
    {
        void **vtable = *reinterpret_cast<void ***>(pEntity);
        if (vtable && vtable[g_WeaponDoSwingVtableIndex])
        {
            g_WeaponDoSwingDetour = DETOUR_CREATE_MEMBER(L4D2_Weapon_DoSwing, vtable[g_WeaponDoSwingVtableIndex]);
            if (g_WeaponDoSwingDetour)
                g_WeaponDoSwingDetour->EnableDetour();
        }
    }
}

void L4D2ShoveFixesExtension::OnEntityDestroyed(CBaseEntity *pEntity)
{
    if (pEntity && pEntity == g_DoSwingPlayer)
        g_DoSwingPlayer = nullptr;
}

void L4D2ShoveFixesExtension::OnClientPutInServer(int client)
{
    CBaseEntity *ent = gamehelpers->ReferenceToEntity(client);
    if (ent)
        EnsurePlayerVirtualDetours(ent);
}

void L4D2ShoveFixesExtension::OnClientDisconnected(int client)
{
    if (g_DoSwingPlayer && EntityToIndex(g_DoSwingPlayer) == client)
        g_DoSwingPlayer = nullptr;
}
