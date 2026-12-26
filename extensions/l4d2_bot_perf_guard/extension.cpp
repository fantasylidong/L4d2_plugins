#include "extension.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>

SH_DECL_HOOK1_void(IServerGameDLL, GameFrame, SH_NOATTRIB, 0, bool);
SH_DECL_HOOK0_void(IServerGameDLL, LevelShutdown, SH_NOATTRIB, 0);
SH_DECL_HOOK6(IServerGameDLL, LevelInit, SH_NOATTRIB, 0, bool,
              char const *, char const *, char const *, char const *, bool, bool);

namespace
{
constexpr int kMaxNextBots = 2048;
constexpr int kMaxClients = 64;
constexpr int kNpcClassCount = 10;
constexpr int kCommonClass = 0;
constexpr int kSmokerClass = 1;
constexpr int kBoomerClass = 2;
constexpr int kHunterClass = 3;
constexpr int kSpitterClass = 4;
constexpr int kJockeyClass = 5;
constexpr int kChargerClass = 6;
constexpr int kWitchClass = 7;
constexpr int kTankClass = 8;
constexpr int kSurvivorClass = 9;

constexpr int kTeamSurvivor = 2;

constexpr int kBotIdOffset = 8;
constexpr int kScheduledOffset = 12;
constexpr int kLastUpdateTickOffset = 16;

constexpr double kServerDetailsThrottleSeconds = 1.5;

struct BotCacheEntry
{
    void *bot = nullptr;
    int entity = -1;
    int zombieClass = -1;
};

struct BotPerfStats
{
    std::uint64_t isReachableCalls = 0;
    std::uint64_t isReachableNullBlocked = 0;

    std::uint64_t serverDetailsCalls = 0;
    std::uint64_t serverDetailsPassed = 0;
    std::uint64_t serverDetailsThrottled = 0;
    std::uint64_t serverDetailsFlushed = 0;

    std::uint64_t clientActiveCalls = 0;
    std::uint64_t botPostClientActiveSkipped = 0;

    std::uint64_t shouldUpdateCalls = 0;
    std::uint64_t shouldUpdateEligible = 0;
    std::uint64_t shouldUpdateThrottled = 0;
    std::uint64_t shouldUpdatePassthrough = 0;
    std::uint64_t registerCalls = 0;
    std::uint64_t unregisterCalls = 0;
};

std::array<BotCacheEntry, kMaxNextBots> g_BotCache;
std::array<int, kNpcClassCount> g_UpdateTicks = {3, 2, 2, 2, 2, 2, 1, 3, 1, 2};
int g_ConfiguredGlobalTicks = 0;

int g_GetEntityVtableIndex = -1;
int g_ZombieClassOffset = -1;
int g_PlayerTeamOffset = -1;

bool g_Unloading = false;
bool g_SchedulerEnabled = false;
bool g_SchedulerDetoursInstalled = false;

bool g_IsReachableDetourEnabled = false;
bool g_IsReachablePendingEnable = false;

bool g_SendUpdatedServerDetailsDetourEnabled = false;
bool g_ServerDetailsDirty = false;
bool g_ServerDetailsForceNext = true;
bool g_FlushingServerDetails = false;
void *g_LastSteam3ServerPtr = nullptr;
void *g_SendUpdatedServerDetailsAddr = nullptr;
double g_LastServerDetailsTime = -1.0;
int g_LastServerDetailsHumanCount = -1;
std::string g_LastServerDetailsMap;

bool g_ClientActiveDetourEnabled = false;
bool g_EndRestoreDetourEnabled = false;
bool g_MapRanPostClientActive = false;
int g_ClientActiveDepth = 0;
bool g_SkipPostClientActivePending = false;
bool g_PostClientActiveLoadTypeOverridden = false;

int g_RegisteredConVarCount = 0;
bool g_StatusCommandRegistered = false;
bool g_GameFrameHooked = false;
bool g_LevelShutdownHooked = false;
bool g_LevelInitHooked = false;
bool g_ClientListenerRegistered = false;

BotPerfStats g_Stats;

IGameConfig *g_GameConfig = nullptr;
ConVar *g_NbUpdateFrequencyCvar = nullptr;

CDetour *g_IsReachableDetour = nullptr;
CDetour *g_SendUpdatedServerDetailsDetour = nullptr;
CDetour *g_ClientActiveDetour = nullptr;
CDetour *g_EndRestoreDetour = nullptr;

CDetour *g_ShouldUpdateDetour = nullptr;
CDetour *g_RegisterDetour = nullptr;
CDetour *g_UnregisterDetour = nullptr;

template <typename T>
T ReadField(const void *base, int offset)
{
    T value{};
    std::memcpy(&value, static_cast<const std::uint8_t *>(base) + offset, sizeof(value));
    return value;
}

template <typename T>
void WriteField(void *base, int offset, T value)
{
    std::memcpy(static_cast<std::uint8_t *>(base) + offset, &value, sizeof(value));
}

void DestroyDetour(CDetour *&detour)
{
    if (!detour)
        return;
    detour->Destroy();
    detour = nullptr;
}

void SetDetourEnabled(CDetour *detour, bool enabled, bool &current)
{
    if (!detour || enabled == current)
        return;

    if (enabled)
        detour->EnableDetour();
    else
        detour->DisableDetour();
    current = enabled;
}

void CallSendUpdatedServerDetails(void *steam3Server)
{
    if (!steam3Server || !g_SendUpdatedServerDetailsAddr)
        return;

#if defined _WIN32
    using Function = void(__thiscall *)(void *);
#else
    using Function = void(*)(void *);
#endif
    reinterpret_cast<Function>(g_SendUpdatedServerDetailsAddr)(steam3Server);
}

int ResolveEffectiveGlobalTicks()
{
    if (g_ConfiguredGlobalTicks > 0)
        return g_ConfiguredGlobalTicks;

    if (!g_NbUpdateFrequencyCvar && g_pCVar)
        g_NbUpdateFrequencyCvar = g_pCVar->FindVar("nb_update_frequency");

    float freq = g_NbUpdateFrequencyCvar ? g_NbUpdateFrequencyCvar->GetFloat() : 0.1f;
    float interval = (gpGlobals && gpGlobals->interval_per_tick > 0.0f) ? gpGlobals->interval_per_tick : (1.0f / 30.0f);
    if (freq <= 0.0f)
        return 1;

    int ticks = static_cast<int>(std::floor((freq / interval) + 0.5f));
    return std::max(1, ticks);
}

int GetEntityIndex(CBaseEntity *entity)
{
    if (!entity)
        return -1;
    cell_t reference = gamehelpers->EntityToBCompatRef(entity);
    return gamehelpers->ReferenceToIndex(reference);
}

int GetBotId(void *bot)
{
    return bot ? ReadField<int>(bot, kBotIdOffset) : -1;
}

CBaseEntity *GetBotEntity(void *bot)
{
    if (!bot || g_GetEntityVtableIndex < 0)
        return nullptr;

    void **vtable = *reinterpret_cast<void ***>(bot);
    if (!vtable)
        return nullptr;

#if defined _WIN32
    using GetEntityFn = CBaseEntity *(__thiscall *)(void *);
#else
    using GetEntityFn = CBaseEntity *(*)(void *);
#endif
    return reinterpret_cast<GetEntityFn>(vtable[g_GetEntityVtableIndex])(bot);
}

int ClassifyEntity(CBaseEntity *entity, int &entityIndex)
{
    entityIndex = -1;
    if (!entity)
        return -1;

    entityIndex = GetEntityIndex(entity);
    if (entityIndex <= 0 || !gpGlobals || entityIndex >= gpGlobals->maxEntities)
        return -1;

    if (entityIndex <= gpGlobals->maxClients)
    {
        if (g_PlayerTeamOffset >= 0 && ReadField<int>(entity, g_PlayerTeamOffset) == kTeamSurvivor)
            return kSurvivorClass;

        if (g_ZombieClassOffset < 0)
            return -1;

        int zombieClass = ReadField<int>(entity, g_ZombieClassOffset);
        return (zombieClass >= 0 && zombieClass < kNpcClassCount) ? zombieClass : -1;
    }

    edict_t *edict = gamehelpers->EdictOfIndex(entityIndex);
    if (!edict || edict->IsFree())
        return -1;

    const char *classname = edict->GetClassName();
    if (!classname)
        return -1;
    if (std::strcmp(classname, "infected") == 0)
        return kCommonClass;
    if (std::strcmp(classname, "witch") == 0)
        return kWitchClass;
    return -1;
}

BotCacheEntry &CacheBot(void *bot)
{
    static BotCacheEntry invalid;
    int id = GetBotId(bot);
    if (id < 0 || id >= kMaxNextBots)
        return invalid;

    BotCacheEntry &entry = g_BotCache[id];
    if (entry.bot == bot && entry.zombieClass >= 0)
        return entry;

    entry = {};
    entry.bot = bot;
    entry.entity = -1;
    entry.zombieClass = ClassifyEntity(GetBotEntity(bot), entry.entity);
    return entry;
}

void RegisterBot(int id, void *bot)
{
    if (!bot || id < 0 || id >= kMaxNextBots)
        return;

    g_BotCache[id] = {};
    g_BotCache[id].bot = bot;
}

void ClearBot(int id, void *bot)
{
    if (id < 0 || id >= kMaxNextBots)
        return;

    if (g_BotCache[id].bot == bot)
        g_BotCache[id] = {};
}

int CountConnectedHumans()
{
    if (!playerhelpers || !gpGlobals)
        return 0;

    int maxClients = std::min(gpGlobals->maxClients, kMaxClients);
    int humans = 0;
    for (int client = 1; client <= maxClients; ++client)
    {
        IGamePlayer *player = playerhelpers->GetGamePlayer(client);
        if (player && player->IsConnected() && !player->IsFakeClient())
            ++humans;
    }
    return humans;
}

const char *GetCurrentMapName()
{
    if (!gpGlobals || gpGlobals->mapname == NULL_STRING)
        return "";
    const char *name = STRING(gpGlobals->mapname);
    return name ? name : "";
}

void RecordServerDetailsSent()
{
    g_LastServerDetailsTime = gpGlobals ? static_cast<double>(gpGlobals->realtime) : -1.0;
    g_LastServerDetailsHumanCount = CountConnectedHumans();
    g_LastServerDetailsMap = GetCurrentMapName();
    g_ServerDetailsDirty = false;
    g_ServerDetailsForceNext = false;
}

void FlushPendingServerDetails()
{
    if (!g_ServerDetailsDirty || !g_LastSteam3ServerPtr || !g_SendUpdatedServerDetailsAddr ||
        g_FlushingServerDetails)
    {
        return;
    }

    g_ServerDetailsDirty = false;
    g_FlushingServerDetails = true;
    CallSendUpdatedServerDetails(g_LastSteam3ServerPtr);
    g_FlushingServerDetails = false;
    ++g_Stats.serverDetailsFlushed;
}

bool IsConfirmedFakeClient(edict_t *edict)
{
    if (!edict || !gpGlobals || !playerhelpers || !engine)
        return false;

    int clientIndex = gamehelpers->IndexOfEdict(edict);
    if (clientIndex < 1 || clientIndex > gpGlobals->maxClients || clientIndex > kMaxClients)
        return false;

    IGamePlayer *player = playerhelpers->GetGamePlayer(clientIndex);
    if (!player || !player->IsFakeClient() || player->IsSourceTV() || player->IsReplay())
        return false;

    return engine->GetPlayerNetInfo(clientIndex) == nullptr;
}

class BotPerfClientListener final : public IClientListener
{
public:
    void OnClientConnected(int client) override
    {
        if (!playerhelpers || client < 1 || client > kMaxClients)
            return;
        IGamePlayer *player = playerhelpers->GetGamePlayer(client);
        if (player && !player->IsFakeClient())
            g_ServerDetailsForceNext = true;
    }

    void OnClientDisconnected(int client) override
    {
        if (!playerhelpers || client < 1 || client > kMaxClients)
            return;
        IGamePlayer *player = playerhelpers->GetGamePlayer(client);
        if (player && !player->IsFakeClient())
            g_ServerDetailsForceNext = true;
    }
};

BotPerfClientListener g_ClientListener;
} // namespace

DETOUR_DECL_MEMBER1(L4D2_SurvivorBotIsReachable, bool, CBaseEntity *, entity)
{
    ++g_Stats.isReachableCalls;
    if (!entity)
    {
        ++g_Stats.isReachableNullBlocked;
        return false;
    }

    return DETOUR_MEMBER_CALL(L4D2_SurvivorBotIsReachable)(entity);
}

DETOUR_DECL_MEMBER0(L4D2_SendUpdatedServerDetails, void)
{
    g_LastSteam3ServerPtr = this;

    if (g_FlushingServerDetails)
    {
        DETOUR_MEMBER_CALL(L4D2_SendUpdatedServerDetails)();
        RecordServerDetailsSent();
        return;
    }

    ++g_Stats.serverDetailsCalls;
    double now = gpGlobals ? static_cast<double>(gpGlobals->realtime) : -1.0;
    int humans = CountConnectedHumans();
    const char *mapName = GetCurrentMapName();
    bool timeElapsed = g_LastServerDetailsTime < 0.0 || now < g_LastServerDetailsTime ||
                       (now - g_LastServerDetailsTime) >= kServerDetailsThrottleSeconds;
    bool stateChanged = g_ServerDetailsForceNext ||
                        humans != g_LastServerDetailsHumanCount ||
                        g_LastServerDetailsMap != mapName;

    if (timeElapsed || stateChanged)
    {
        ++g_Stats.serverDetailsPassed;
        DETOUR_MEMBER_CALL(L4D2_SendUpdatedServerDetails)();
        RecordServerDetailsSent();
        return;
    }

    g_ServerDetailsDirty = true;
    ++g_Stats.serverDetailsThrottled;
}

DETOUR_DECL_STATIC0(L4D2_EndRestoreEntities, void)
{
    DETOUR_STATIC_CALL(L4D2_EndRestoreEntities)();

    if (g_SkipPostClientActivePending && gpGlobals && gpGlobals->eLoadType != MapLoad_LoadGame)
    {
        gpGlobals->eLoadType = MapLoad_LoadGame;
        g_PostClientActiveLoadTypeOverridden = true;
        ++g_Stats.botPostClientActiveSkipped;
    }
}

DETOUR_DECL_MEMBER2(L4D2_ServerGameClientsClientActive, void, edict_t *, edict, bool, loadGame)
{
    ++g_Stats.clientActiveCalls;
    ++g_ClientActiveDepth;

    MapLoadType_t savedLoadType = gpGlobals ? gpGlobals->eLoadType : MapLoad_NewGame;
    bool armedSkip = false;
    if (g_EndRestoreDetourEnabled &&
        g_ClientActiveDepth == 1 &&
        !loadGame &&
        gpGlobals &&
        gpGlobals->eLoadType != MapLoad_LoadGame &&
        g_MapRanPostClientActive &&
        IsConfirmedFakeClient(edict))
    {
        armedSkip = true;
        g_SkipPostClientActivePending = true;
        g_PostClientActiveLoadTypeOverridden = false;
    }

    struct ClientActiveGuard
    {
        MapLoadType_t saved;
        bool armed;
        ~ClientActiveGuard()
        {
            if (armed)
            {
                if (g_PostClientActiveLoadTypeOverridden && gpGlobals)
                    gpGlobals->eLoadType = saved;
                g_PostClientActiveLoadTypeOverridden = false;
                g_SkipPostClientActivePending = false;
            }
            --g_ClientActiveDepth;
        }
    } guard{savedLoadType, armedSkip};

    DETOUR_MEMBER_CALL(L4D2_ServerGameClientsClientActive)(edict, loadGame);

    if (!armedSkip && !loadGame && gpGlobals && gpGlobals->eLoadType != MapLoad_LoadGame)
        g_MapRanPostClientActive = true;
}

DETOUR_DECL_MEMBER1(L4D2_ShouldUpdate, bool, void *, bot)
{
    ++g_Stats.shouldUpdateCalls;
    if (!g_SchedulerEnabled || !bot || !gpGlobals)
    {
        ++g_Stats.shouldUpdatePassthrough;
        return DETOUR_MEMBER_CALL(L4D2_ShouldUpdate)(bot);
    }

    BotCacheEntry &entry = CacheBot(bot);
    if (entry.bot != bot || entry.zombieClass < 0 || entry.zombieClass >= kNpcClassCount)
    {
        ++g_Stats.shouldUpdatePassthrough;
        return DETOUR_MEMBER_CALL(L4D2_ShouldUpdate)(bot);
    }

    int currentTick = gpGlobals->tickcount;
    int lastTick = ReadField<int>(bot, kLastUpdateTickOffset);
    int updateTicks = g_UpdateTicks[entry.zombieClass];
    if (currentTick < lastTick + updateTicks)
    {
        ++g_Stats.shouldUpdateThrottled;
        return false;
    }

    int globalTicks = ResolveEffectiveGlobalTicks();
    WriteField<bool>(bot, kScheduledOffset, true);
    if (updateTicks < globalTicks)
        WriteField<int>(bot, kLastUpdateTickOffset, lastTick + updateTicks - globalTicks);

    ++g_Stats.shouldUpdateEligible;
    return DETOUR_MEMBER_CALL(L4D2_ShouldUpdate)(bot);
}

DETOUR_DECL_MEMBER1(L4D2_Register, int, void *, bot)
{
    int result = DETOUR_MEMBER_CALL(L4D2_Register)(bot);
    ++g_Stats.registerCalls;
    RegisterBot(result, bot);
    return result;
}

DETOUR_DECL_MEMBER1(L4D2_Unregister, void, void *, bot)
{
    int id = GetBotId(bot);
    DETOUR_MEMBER_CALL(L4D2_Unregister)(bot);
    ++g_Stats.unregisterCalls;
    ClearBot(id, bot);
}

namespace
{
void SyncSchedulerDetours(bool wantEnabled)
{
    if (wantEnabled && !g_Unloading)
    {
        if (g_GetEntityVtableIndex < 0 || g_ZombieClassOffset < 0)
        {
            smutils->LogError(myself, "Cannot enable NextBot tick scheduler: missing INextBot::GetEntity offset or m_zombieClass");
            g_SchedulerEnabled = false;
            return;
        }

        if (!g_SchedulerDetoursInstalled)
        {
            g_RegisterDetour = DETOUR_CREATE_MEMBER(L4D2_Register, "NextBotManager::Register");
            g_UnregisterDetour = DETOUR_CREATE_MEMBER(L4D2_Unregister, "NextBotManager::UnRegister");
            g_ShouldUpdateDetour = DETOUR_CREATE_MEMBER(L4D2_ShouldUpdate, "NextBotManager::ShouldUpdate");
            if (!g_RegisterDetour || !g_UnregisterDetour || !g_ShouldUpdateDetour)
            {
                DestroyDetour(g_ShouldUpdateDetour);
                DestroyDetour(g_UnregisterDetour);
                DestroyDetour(g_RegisterDetour);
                g_SchedulerEnabled = false;
                smutils->LogError(myself, "Failed to install NextBotManager detours for l4d2_bot_tick_schedule");
                return;
            }
            g_RegisterDetour->EnableDetour();
            g_UnregisterDetour->EnableDetour();
            g_ShouldUpdateDetour->EnableDetour();
            g_SchedulerDetoursInstalled = true;
        }
        g_SchedulerEnabled = true;
    }
    else
    {
        g_SchedulerEnabled = false;
        if (g_SchedulerDetoursInstalled)
        {
            DestroyDetour(g_ShouldUpdateDetour);
            DestroyDetour(g_UnregisterDetour);
            DestroyDetour(g_RegisterDetour);
            g_SchedulerDetoursInstalled = false;
        }
        g_BotCache.fill(BotCacheEntry{});
    }
}

void OnIsReachableFixChanged(IConVar *var, const char *, float);
void OnThrottleServerDetailsChanged(IConVar *var, const char *, float);
void OnSkipBotPostClientActiveChanged(IConVar *var, const char *, float);
void OnTickScheduleChanged(IConVar *var, const char *, float);
void OnTicksValueChanged(IConVar *var, const char *, float);

ConVar g_CvarIsReachableFix(
    "l4d2_bot_fix_isreachable", "1", FCVAR_NONE,
    "Guard SurvivorBot::IsReachable(CBaseEntity*) against NULL entity pointers in C++ (Valve #3432).",
    true, 0.0f, true, 1.0f, OnIsReachableFixChanged);

ConVar g_CvarThrottleServerDetails(
    "l4d2_bot_throttle_server_details", "1", FCVAR_NONE,
    "Coalesce redundant CSteam3Server::SendUpdatedServerDetails calls (1.5s window) during FakeClient churn while passing human/map changes immediately.",
    true, 0.0f, true, 1.0f, OnThrottleServerDetailsChanged);

ConVar g_CvarSkipBotPostClientActive(
    "l4d2_bot_skip_postclientactive", "1", FCVAR_NONE,
    "Skip redundant full-entity PostClientActive scans for confirmed FakeClients after the map has primed once.",
    true, 0.0f, true, 1.0f, OnSkipBotPostClientActiveChanged);

ConVar g_CvarTickSchedule(
    "l4d2_bot_tick_schedule", "0", FCVAR_NONE,
    "Enable standalone C++ NextBot per-class tick scheduler (0 = disabled with zero NextBotManager detours installed; 1 = active).",
    true, 0.0f, true, 1.0f, OnTickScheduleChanged);

ConVar g_CvarTicksGlobal(
    "l4d2_bot_ticks_global", "0", FCVAR_NONE,
    "Global NextBot update tick baseline (0 = auto-compute from nb_update_frequency and server tickrate; >=1 = explicit tick count).",
    true, 0.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksCommon(
    "l4d2_bot_ticks_common", "3", FCVAR_NONE,
    "NextBot update interval in ticks for Common Infected when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksSmoker(
    "l4d2_bot_ticks_smoker", "2", FCVAR_NONE,
    "NextBot update interval in ticks for Smoker bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksBoomer(
    "l4d2_bot_ticks_boomer", "2", FCVAR_NONE,
    "NextBot update interval in ticks for Boomer bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksHunter(
    "l4d2_bot_ticks_hunter", "2", FCVAR_NONE,
    "NextBot update interval in ticks for Hunter bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksSpitter(
    "l4d2_bot_ticks_spitter", "2", FCVAR_NONE,
    "NextBot update interval in ticks for Spitter bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksJockey(
    "l4d2_bot_ticks_jockey", "2", FCVAR_NONE,
    "NextBot update interval in ticks for Jockey bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksCharger(
    "l4d2_bot_ticks_charger", "1", FCVAR_NONE,
    "NextBot update interval in ticks for Charger bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksWitch(
    "l4d2_bot_ticks_witch", "3", FCVAR_NONE,
    "NextBot update interval in ticks for Witches when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksTank(
    "l4d2_bot_ticks_tank", "1", FCVAR_NONE,
    "NextBot update interval in ticks for Tank bots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar g_CvarTicksSurvivor(
    "l4d2_bot_ticks_survivor", "2", FCVAR_NONE,
    "NextBot update interval in ticks for SurvivorBots when l4d2_bot_tick_schedule = 1.",
    true, 1.0f, true, 64.0f, OnTicksValueChanged);

ConVar *const g_AllConVars[] = {
    &g_CvarIsReachableFix,
    &g_CvarThrottleServerDetails,
    &g_CvarSkipBotPostClientActive,
    &g_CvarTickSchedule,
    &g_CvarTicksGlobal,
    &g_CvarTicksCommon,
    &g_CvarTicksSmoker,
    &g_CvarTicksBoomer,
    &g_CvarTicksHunter,
    &g_CvarTicksSpitter,
    &g_CvarTicksJockey,
    &g_CvarTicksCharger,
    &g_CvarTicksWitch,
    &g_CvarTicksTank,
    &g_CvarTicksSurvivor,
};

void RefreshTickValuesFromConVars()
{
    g_ConfiguredGlobalTicks = std::max(0, g_CvarTicksGlobal.GetInt());
    g_UpdateTicks[kCommonClass]   = std::clamp(g_CvarTicksCommon.GetInt(), 1, 64);
    g_UpdateTicks[kSmokerClass]   = std::clamp(g_CvarTicksSmoker.GetInt(), 1, 64);
    g_UpdateTicks[kBoomerClass]   = std::clamp(g_CvarTicksBoomer.GetInt(), 1, 64);
    g_UpdateTicks[kHunterClass]   = std::clamp(g_CvarTicksHunter.GetInt(), 1, 64);
    g_UpdateTicks[kSpitterClass]  = std::clamp(g_CvarTicksSpitter.GetInt(), 1, 64);
    g_UpdateTicks[kJockeyClass]   = std::clamp(g_CvarTicksJockey.GetInt(), 1, 64);
    g_UpdateTicks[kChargerClass]  = std::clamp(g_CvarTicksCharger.GetInt(), 1, 64);
    g_UpdateTicks[kWitchClass]    = std::clamp(g_CvarTicksWitch.GetInt(), 1, 64);
    g_UpdateTicks[kTankClass]     = std::clamp(g_CvarTicksTank.GetInt(), 1, 64);
    g_UpdateTicks[kSurvivorClass] = std::clamp(g_CvarTicksSurvivor.GetInt(), 1, 64);
}

void OnGameFrame(bool /*simulating*/)
{
    if (g_IsReachablePendingEnable)
    {
        g_IsReachablePendingEnable = false;
        if (g_CvarIsReachableFix.GetBool() && g_IsReachableDetour)
            SetDetourEnabled(g_IsReachableDetour, true, g_IsReachableDetourEnabled);
    }

    if (g_ServerDetailsDirty && g_LastSteam3ServerPtr && g_SendUpdatedServerDetailsAddr)
    {
        double now = gpGlobals ? static_cast<double>(gpGlobals->realtime) : -1.0;
        bool timeElapsed = g_LastServerDetailsTime < 0.0 || now < g_LastServerDetailsTime ||
                           (now - g_LastServerDetailsTime) >= kServerDetailsThrottleSeconds;
        bool humanChanged = CountConnectedHumans() != g_LastServerDetailsHumanCount;
        bool mapChanged = g_LastServerDetailsMap != GetCurrentMapName();
        if (g_ServerDetailsForceNext || timeElapsed || humanChanged || mapChanged)
            FlushPendingServerDetails();
    }
}

void ResetPerMapState()
{
    g_MapRanPostClientActive = false;
    g_ClientActiveDepth = 0;
    g_SkipPostClientActivePending = false;
    g_PostClientActiveLoadTypeOverridden = false;
    g_ServerDetailsForceNext = true;
    g_BotCache.fill(BotCacheEntry{});
}

void OnLevelShutdown()
{
    ResetPerMapState();
    RETURN_META(MRES_IGNORED);
}

bool OnLevelInit(char const *, char const *, char const *, char const *, bool, bool)
{
    ResetPerMapState();
    RETURN_META_VALUE(MRES_IGNORED, true);
}

void OnIsReachableFixChanged(IConVar *, const char *, float)
{
    if (g_Unloading || !g_IsReachableDetour)
        return;

    if (g_CvarIsReachableFix.GetBool())
    {
        if (!g_IsReachableDetourEnabled)
            g_IsReachablePendingEnable = true;
    }
    else
    {
        g_IsReachablePendingEnable = false;
        SetDetourEnabled(g_IsReachableDetour, false, g_IsReachableDetourEnabled);
    }
}

void OnThrottleServerDetailsChanged(IConVar *, const char *, float)
{
    if (g_Unloading || !g_SendUpdatedServerDetailsDetour)
        return;

    if (g_CvarThrottleServerDetails.GetBool())
    {
        g_ServerDetailsForceNext = true;
        SetDetourEnabled(g_SendUpdatedServerDetailsDetour, true, g_SendUpdatedServerDetailsDetourEnabled);
    }
    else
    {
        FlushPendingServerDetails();
        g_ServerDetailsDirty = false;
        SetDetourEnabled(g_SendUpdatedServerDetailsDetour, false, g_SendUpdatedServerDetailsDetourEnabled);
    }
}

void OnSkipBotPostClientActiveChanged(IConVar *, const char *, float)
{
    if (g_Unloading || !g_ClientActiveDetour || !g_EndRestoreDetour)
        return;

    bool enabled = g_CvarSkipBotPostClientActive.GetBool();
    SetDetourEnabled(g_ClientActiveDetour, enabled, g_ClientActiveDetourEnabled);
    SetDetourEnabled(g_EndRestoreDetour, enabled, g_EndRestoreDetourEnabled);
}

void OnTickScheduleChanged(IConVar *, const char *, float)
{
    if (g_Unloading)
        return;
    RefreshTickValuesFromConVars();
    SyncSchedulerDetours(g_CvarTickSchedule.GetBool());
}

void OnTicksValueChanged(IConVar *, const char *, float)
{
    if (g_Unloading)
        return;
    RefreshTickValuesFromConVars();
}

int CountCachedBots(bool classifiedOnly)
{
    int count = 0;
    for (const BotCacheEntry &entry : g_BotCache)
    {
        if (entry.bot && (!classifiedOnly || entry.zombieClass >= 0))
            ++count;
    }
    return count;
}

void Command_BotPerfStatus(const CCommand &)
{
    g_SMAPI->ConPrintf(
        "[L4D2 Bot Perf Guard] version=%s tick=%d\n",
        SMEXT_CONF_VERSION,
        gpGlobals ? gpGlobals->tickcount : -1);

    g_SMAPI->ConPrintf(
        "[L4D2 Bot Perf Guard] isReachable(available=%s cvar=%d active=%d calls=%llu nullBlocked=%llu)\n",
        g_IsReachableDetour ? "yes" : "no",
        g_CvarIsReachableFix.GetBool() ? 1 : 0,
        g_IsReachableDetourEnabled ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.isReachableCalls),
        static_cast<unsigned long long>(g_Stats.isReachableNullBlocked));

    g_SMAPI->ConPrintf(
        "[L4D2 Bot Perf Guard] serverDetailsThrottle(available=%s cvar=%d active=%d dirty=%d calls=%llu passed=%llu throttled=%llu flushed=%llu)\n",
        g_SendUpdatedServerDetailsDetour ? "yes" : "no",
        g_CvarThrottleServerDetails.GetBool() ? 1 : 0,
        g_SendUpdatedServerDetailsDetourEnabled ? 1 : 0,
        g_ServerDetailsDirty ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.serverDetailsCalls),
        static_cast<unsigned long long>(g_Stats.serverDetailsPassed),
        static_cast<unsigned long long>(g_Stats.serverDetailsThrottled),
        static_cast<unsigned long long>(g_Stats.serverDetailsFlushed));

    g_SMAPI->ConPrintf(
        "[L4D2 Bot Perf Guard] skipBotPostClientActive(available=%s cvar=%d active=%d mapPrimed=%d calls=%llu skipped=%llu)\n",
        (g_ClientActiveDetour && g_EndRestoreDetour) ? "yes" : "no",
        g_CvarSkipBotPostClientActive.GetBool() ? 1 : 0,
        (g_ClientActiveDetourEnabled && g_EndRestoreDetourEnabled) ? 1 : 0,
        g_MapRanPostClientActive ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.clientActiveCalls),
        static_cast<unsigned long long>(g_Stats.botPostClientActiveSkipped));

    g_SMAPI->ConPrintf(
        "[L4D2 Bot Perf Guard] tickScheduler(cvar=%d detoursInstalled=%d cached=%d/%d effectiveGlobal=%d common=%d smoker=%d boomer=%d hunter=%d spitter=%d jockey=%d charger=%d witch=%d tank=%d survivor=%d calls=%llu eligible=%llu throttled=%llu passthrough=%llu)\n",
        g_CvarTickSchedule.GetBool() ? 1 : 0,
        g_SchedulerDetoursInstalled ? 1 : 0,
        CountCachedBots(true),
        CountCachedBots(false),
        ResolveEffectiveGlobalTicks(),
        g_UpdateTicks[kCommonClass],
        g_UpdateTicks[kSmokerClass],
        g_UpdateTicks[kBoomerClass],
        g_UpdateTicks[kHunterClass],
        g_UpdateTicks[kSpitterClass],
        g_UpdateTicks[kJockeyClass],
        g_UpdateTicks[kChargerClass],
        g_UpdateTicks[kWitchClass],
        g_UpdateTicks[kTankClass],
        g_UpdateTicks[kSurvivorClass],
        static_cast<unsigned long long>(g_Stats.shouldUpdateCalls),
        static_cast<unsigned long long>(g_Stats.shouldUpdateEligible),
        static_cast<unsigned long long>(g_Stats.shouldUpdateThrottled),
        static_cast<unsigned long long>(g_Stats.shouldUpdatePassthrough));
}

ConCommand g_StatusCommand(
    "sm_l4d2_bot_perf_status",
    Command_BotPerfStatus,
    "Show L4D2 Bot Performance Guard detour status, throttle stats, and NextBot tick scheduler diagnostics.",
    FCVAR_NONE);

void CreateGuardDetours()
{
    void *sigAddr = nullptr;
    if (g_GameConfig->GetMemSig("SurvivorBot::IsReachable", &sigAddr) && sigAddr)
    {
        g_IsReachableDetour = DETOUR_CREATE_MEMBER(L4D2_SurvivorBotIsReachable, "SurvivorBot::IsReachable");
        if (!g_IsReachableDetour)
            smutils->LogError(myself, "Failed to create SurvivorBot::IsReachable detour");
    }

    sigAddr = nullptr;
    if (g_GameConfig->GetMemSig("CSteam3Server::SendUpdatedServerDetails", &sigAddr) && sigAddr)
    {
        g_SendUpdatedServerDetailsAddr = sigAddr;
        g_SendUpdatedServerDetailsDetour =
            DETOUR_CREATE_MEMBER(L4D2_SendUpdatedServerDetails, "CSteam3Server::SendUpdatedServerDetails");
        if (!g_SendUpdatedServerDetailsDetour)
        {
            g_SendUpdatedServerDetailsAddr = nullptr;
            smutils->LogError(myself, "Failed to create CSteam3Server::SendUpdatedServerDetails detour");
        }
    }

    void *clientActiveAddr = nullptr;
    void *endRestoreAddr = nullptr;
    if (g_GameConfig->GetMemSig("CServerGameClients::ClientActive", &clientActiveAddr) && clientActiveAddr &&
        g_GameConfig->GetMemSig("EndRestoreEntities", &endRestoreAddr) && endRestoreAddr)
    {
        g_ClientActiveDetour = DETOUR_CREATE_MEMBER(L4D2_ServerGameClientsClientActive, "CServerGameClients::ClientActive");
        g_EndRestoreDetour = DETOUR_CREATE_STATIC(L4D2_EndRestoreEntities, "EndRestoreEntities");
        if (!g_ClientActiveDetour || !g_EndRestoreDetour)
        {
            DestroyDetour(g_EndRestoreDetour);
            DestroyDetour(g_ClientActiveDetour);
            smutils->LogError(myself, "Failed to create ClientActive/EndRestoreEntities detours");
        }
    }
}
} // namespace

L4D2BotPerfGuardExtension g_L4D2BotPerfGuard;
CGlobalVars *gpGlobals = nullptr;
SMEXT_LINK(&g_L4D2BotPerfGuard);

bool L4D2BotPerfGuardExtension::SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool)
{
    gpGlobals = ismm->GetCGlobals();
    GET_V_IFACE_CURRENT(GetEngineFactory, g_pCVar, ICvar, CVAR_INTERFACE_VERSION);
    if (!gpGlobals || !g_pCVar)
    {
        std::snprintf(error, maxlen, "Could not resolve CGlobalVars or ICvar");
        return false;
    }
    return true;
}

bool L4D2BotPerfGuardExtension::SDK_OnLoad(char *error, size_t maxlength, bool late)
{
    g_Unloading = false;

    if (late)
    {
        std::snprintf(error, maxlength, "L4D2 Bot Perf Guard must be loaded during server startup; restart the server after installing it");
        return false;
    }

    if (std::strcmp(g_pSM->GetGameFolderName(), "left4dead2") != 0)
    {
        std::snprintf(error, maxlength, "L4D2 Bot Perf Guard only supports Left 4 Dead 2");
        return false;
    }

    char configError[256] = "";
    if (!gameconfs->LoadGameConfigFile("l4d2_bot_perf_guard.games", &g_GameConfig, configError, sizeof(configError)))
    {
        std::snprintf(error, maxlength, "Could not load l4d2_bot_perf_guard.games: %s", configError);
        return false;
    }

    g_GameConfig->GetOffset("INextBot::GetEntity", &g_GetEntityVtableIndex);

    sm_sendprop_info_t info;
    if (gamehelpers->FindSendPropInfo("CTerrorPlayer", "m_zombieClass", &info))
        g_ZombieClassOffset = static_cast<int>(info.actual_offset);
    if (gamehelpers->FindSendPropInfo("CTerrorPlayer", "m_iTeamNum", &info))
        g_PlayerTeamOffset = static_cast<int>(info.actual_offset);

    CDetourManager::Init(g_pSM->GetScriptingEngine(), g_GameConfig);
    CreateGuardDetours();

    sharesys->RegisterLibrary(myself, "l4d2_bot_perf_guard");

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

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_StatusCommand))
    {
        std::snprintf(error, maxlength, "Could not register sm_l4d2_bot_perf_status");
        SDK_OnUnload();
        return false;
    }
    g_StatusCommandRegistered = true;

    if (gamedll)
    {
        SH_ADD_HOOK(IServerGameDLL, GameFrame, gamedll, SH_STATIC(OnGameFrame), true);
        g_GameFrameHooked = true;
        SH_ADD_HOOK(IServerGameDLL, LevelShutdown, gamedll, SH_STATIC(OnLevelShutdown), false);
        g_LevelShutdownHooked = true;
        SH_ADD_HOOK(IServerGameDLL, LevelInit, gamedll, SH_STATIC(OnLevelInit), false);
        g_LevelInitHooked = true;
    }

    if (playerhelpers)
    {
        playerhelpers->AddClientListener(&g_ClientListener);
        g_ClientListenerRegistered = true;
    }

    if (g_IsReachableDetour && g_CvarIsReachableFix.GetBool())
        SetDetourEnabled(g_IsReachableDetour, true, g_IsReachableDetourEnabled);

    if (g_SendUpdatedServerDetailsDetour && g_CvarThrottleServerDetails.GetBool())
        SetDetourEnabled(g_SendUpdatedServerDetailsDetour, true, g_SendUpdatedServerDetailsDetourEnabled);

    if (g_ClientActiveDetour && g_EndRestoreDetour && g_CvarSkipBotPostClientActive.GetBool())
    {
        SetDetourEnabled(g_ClientActiveDetour, true, g_ClientActiveDetourEnabled);
        SetDetourEnabled(g_EndRestoreDetour, true, g_EndRestoreDetourEnabled);
    }

    RefreshTickValuesFromConVars();
    if (g_CvarTickSchedule.GetBool())
        SyncSchedulerDetours(true);

    return true;
}

void L4D2BotPerfGuardExtension::SDK_OnUnload()
{
    g_Unloading = true;

    if (g_ClientListenerRegistered && playerhelpers)
    {
        playerhelpers->RemoveClientListener(&g_ClientListener);
        g_ClientListenerRegistered = false;
    }

    if (g_LevelInitHooked && gamedll)
    {
        SH_REMOVE_HOOK(IServerGameDLL, LevelInit, gamedll, SH_STATIC(OnLevelInit), false);
        g_LevelInitHooked = false;
    }

    if (g_LevelShutdownHooked && gamedll)
    {
        SH_REMOVE_HOOK(IServerGameDLL, LevelShutdown, gamedll, SH_STATIC(OnLevelShutdown), false);
        g_LevelShutdownHooked = false;
    }

    if (g_GameFrameHooked && gamedll)
    {
        SH_REMOVE_HOOK(IServerGameDLL, GameFrame, gamedll, SH_STATIC(OnGameFrame), true);
        g_GameFrameHooked = false;
    }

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

    SyncSchedulerDetours(false);

    SetDetourEnabled(g_EndRestoreDetour, false, g_EndRestoreDetourEnabled);
    SetDetourEnabled(g_ClientActiveDetour, false, g_ClientActiveDetourEnabled);
    SetDetourEnabled(g_SendUpdatedServerDetailsDetour, false, g_SendUpdatedServerDetailsDetourEnabled);
    SetDetourEnabled(g_IsReachableDetour, false, g_IsReachableDetourEnabled);

    DestroyDetour(g_EndRestoreDetour);
    DestroyDetour(g_ClientActiveDetour);
    DestroyDetour(g_SendUpdatedServerDetailsDetour);
    DestroyDetour(g_IsReachableDetour);

    g_IsReachablePendingEnable = false;
    g_ServerDetailsDirty = false;
    g_ServerDetailsForceNext = true;
    g_FlushingServerDetails = false;
    g_LastSteam3ServerPtr = nullptr;
    g_SendUpdatedServerDetailsAddr = nullptr;
    g_LastServerDetailsTime = -1.0;
    g_LastServerDetailsHumanCount = -1;
    g_LastServerDetailsMap.clear();
    g_MapRanPostClientActive = false;
    g_ClientActiveDepth = 0;
    g_SkipPostClientActivePending = false;
    g_PostClientActiveLoadTypeOverridden = false;
    g_NbUpdateFrequencyCvar = nullptr;

    if (g_GameConfig)
    {
        gameconfs->CloseGameConfigFile(g_GameConfig);
        g_GameConfig = nullptr;
    }

    g_BotCache.fill(BotCacheEntry{});
}
