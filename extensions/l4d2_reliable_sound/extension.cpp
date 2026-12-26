#include "extension.h"

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>

#include <edict.h>
#include <eiface.h>
#include <engine/IEngineSound.h>
#include <icvar.h>
#include <irecipientfilter.h>
#include <mathlib/vector.h>
#include <networkstringtabledefs.h>
#include <soundflags.h>
#include <tier1/convar.h>

namespace
{
constexpr int kMaxClients = 64;
constexpr int kMaxEdicts = 2048;

constexpr int kSoundFromPlayer = -2;
constexpr int kSoundFromLocalPlayer = -1;
constexpr int kSoundFromWorld = 0;
constexpr int kSoundFlagsEncodeMask = (1 << SND_FLAG_BITS_ENCODE) - 1;

struct ReliableSoundStats
{
    std::uint64_t emitted = 0;
    std::uint64_t stopped = 0;
    std::uint64_t skipped = 0;
};

IEngineSound *g_EngineSound = nullptr;
INetworkStringTableContainer *g_StringTables = nullptr;
IGameConfig *g_GameConfig = nullptr;

bool g_Unloading = false;
bool g_CvarRegistered = false;
bool g_StatusCommandRegistered = false;
bool g_ReliableSoundCvar = true;

ReliableSoundStats g_Stats;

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

class ReliableSingleClientFilter final : public IRecipientFilter
{
public:
    explicit ReliableSingleClientFilter(int client) : m_Client(client) {}
    ~ReliableSingleClientFilter() override = default;

    bool IsReliable() const override { return true; }
    bool IsInitMessage() const override { return false; }
    int GetRecipientCount() const override { return 1; }
    int GetRecipientIndex(int slot) const override { return (slot == 0) ? m_Client : -1; }

private:
    int m_Client;
};

// Matches L4D2 engine soundchars.h (including CHAR_DIRSTEREO '(' and CHAR_SUBTITLED '$').
bool IsL4D2SoundChar(char c)
{
    switch (c)
    {
    case '*':
    case '?':
    case '!':
    case '#':
    case '>':
    case '<':
    case '^':
    case '@':
    case ')':
    case '(':
    case '}':
    case '$':
        return true;
    default:
        return false;
    }
}

bool TestL4D2SoundChar(const char *pch, char target)
{
    while (pch && IsL4D2SoundChar(*pch))
    {
        if (*pch == target)
            return true;
        ++pch;
    }
    return false;
}

const char *SkipL4D2SoundChars(const char *pch)
{
    while (pch && IsL4D2SoundChar(*pch))
        ++pch;
    return pch;
}

bool IsSoundPrecachedStrict(const char *sample)
{
    if (!sample || !sample[0])
        return false;

    // Sentence names (!... optionally preceded by sound chars) are resolved via
    // VOX_LookupString rather than soundprecache, and must have a non-empty name.
    if (TestL4D2SoundChar(sample, '!'))
        return SkipL4D2SoundChars(sample)[0] != '\0';

    // Always resolve soundprecache live from INetworkStringTableContainer so we never
    // hold a dangling table pointer across LevelShutdown / RemoveAllTables.
    INetworkStringTable *soundPrecache = g_StringTables ? g_StringTables->FindTable("soundprecache") : nullptr;
    if (!soundPrecache)
        return false;

    int idx = soundPrecache->FindStringIndex(sample);
    return idx != INVALID_STRING_INDEX && idx > 0 && idx < soundPrecache->GetNumStrings();
}

void EmitSoundDirect(
    IRecipientFilter &filter,
    int entIndex,
    int channel,
    const char *sample,
    float volume,
    soundlevel_t level,
    int flags,
    int pitch,
    float soundTime,
    int speakerEntity)
{
    // Use SH_CALL to invoke CEngineSoundServer::EmitSound directly, bypassing SDKTools'
    // SoundHooks::OnEmitSound so Plugin_Changed cannot replace our reliable filter with
    // an unreliable CellRecipientFilter and sound-hook callers cannot recurse infinitely.
    SH_CALL(
        g_EngineSound,
        static_cast<void (IEngineSound::*)(
            IRecipientFilter &,
            int,
            int,
            const char *,
            float,
            soundlevel_t,
            int,
            int,
            const Vector *,
            const Vector *,
            CUtlVector<Vector> *,
            bool,
            float,
            int)>(&IEngineSound::EmitSound))(
        filter,
        entIndex,
        channel,
        sample,
        volume,
        level,
        flags,
        pitch,
        nullptr,
        nullptr,
        nullptr,
        true,
        soundTime,
        speakerEntity);
}

int ResolveSoundEntityIndex(int rawEntity, int client)
{
    int entIndex = -1;
    if (rawEntity == kSoundFromPlayer || rawEntity == kSoundFromLocalPlayer)
    {
        entIndex = client;
    }
    else if (rawEntity == kSoundFromWorld)
    {
        entIndex = 0;
    }
    else
    {
        int idx = gamehelpers->ReferenceToIndex(rawEntity);
        if (idx < 0 || idx >= kMaxEdicts || (gpGlobals && idx >= gpGlobals->maxEntities))
            return -1;
        if (!gamehelpers->ReferenceToEntity(rawEntity))
            return -1;
        entIndex = idx;
    }

    if (entIndex < 0 || entIndex >= kMaxEdicts || (gpGlobals && entIndex >= gpGlobals->maxEntities))
        return -1;

    edict_t *edict = gamehelpers->EdictOfIndex(entIndex);
    if (!edict || edict->IsFree())
        return -1;

    return entIndex;
}

bool IsReliableSoundReady()
{
    return g_ReliableSoundCvar && g_EngineSound != nullptr && g_StringTables != nullptr;
}

void OnReliableSoundCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_ReliableSoundCvar = ref.GetInt() != 0;
}

ConVar g_CvReliableSound(
    "l4d2_reliable_sound_enable", "1", FCVAR_NONE,
    "Enable native reliable unicast EmitSound/StopSound helpers (0 = callers fall back to SDKTools).",
    true, 0.0f, true, 1.0f, OnReliableSoundCvarChanged);

void Command_ReliableSoundStatus(const CCommand &)
{
    INetworkStringTable *soundPrecache = g_StringTables ? g_StringTables->FindTable("soundprecache") : nullptr;
    int precachedCount = soundPrecache ? soundPrecache->GetNumStrings() : -1;
    g_SMAPI->ConPrintf(
        "[L4D2 Reliable Sound] version=%s cvar=%d ready=%d engineSound=%d stringTables=%d precached=%d emitted=%llu stopped=%llu skipped=%llu\n",
        SMEXT_CONF_VERSION,
        g_ReliableSoundCvar ? 1 : 0,
        IsReliableSoundReady() ? 1 : 0,
        g_EngineSound ? 1 : 0,
        g_StringTables ? 1 : 0,
        precachedCount,
        static_cast<unsigned long long>(g_Stats.emitted),
        static_cast<unsigned long long>(g_Stats.stopped),
        static_cast<unsigned long long>(g_Stats.skipped));
}

ConCommand g_StatusCommand(
    "sm_l4d2_reliable_sound_status",
    Command_ReliableSoundStatus,
    "Show L4D2 Reliable Sound native emitter status and dispatch counters.",
    FCVAR_NONE);

cell_t Native_IsReliableSoundAvailable(IPluginContext *context, const cell_t *params)
{
    if (params[0] != 0)
        return context->ThrowNativeError("L4D2_IsReliableSoundAvailable expects 0 parameters, got %d", params[0]);
    return IsReliableSoundReady() ? 1 : 0;
}

cell_t Native_EmitSoundToClientReliable(IPluginContext *context, const cell_t *params)
{
    if (params[0] < 2 || params[0] > 10)
        return context->ThrowNativeError("L4D2_EmitSoundToClientReliable expects 2..10 parameters, got %d", params[0]);

    if (!IsReliableSoundReady())
    {
        ++g_Stats.skipped;
        return 0;
    }

    int client = params[1];
    IGamePlayer *player = nullptr;
    if (!IsClientInGameFast(client, &player) || !player)
    {
        ++g_Stats.skipped;
        return 0;
    }

    char *sample = nullptr;
    if (context->LocalToString(params[2], &sample) != SP_ERROR_NONE || !sample || !sample[0])
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (!IsSoundPrecachedStrict(sample))
    {
        ++g_Stats.skipped;
        return 0;
    }

    int rawEntity = (params[0] >= 3) ? params[3] : kSoundFromPlayer;
    int channel = (params[0] >= 4) ? params[4] : CHAN_STATIC;
    int level = (params[0] >= 5) ? params[5] : SNDLVL_NORM;
    int flags = (params[0] >= 6) ? params[6] : SND_NOFLAGS;
    float volume = (params[0] >= 7) ? sp_ctof(params[7]) : VOL_NORM;
    int pitch = (params[0] >= 8) ? params[8] : PITCH_NORM;
    int speakerEntity = (params[0] >= 9) ? params[9] : -1;
    float soundTime = (params[0] >= 10) ? sp_ctof(params[10]) : 0.0f;

    int entIndex = ResolveSoundEntityIndex(rawEntity, client);
    if (entIndex < 0)
    {
        ++g_Stats.skipped;
        return 0;
    }

    // SoundInfo_t encodes nChannel as a 3-bit unsigned value (0..7).
    if (channel < 0 || channel > 7)
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (level < MIN_SNDLVL_VALUE || level > MAX_SNDLVL_VALUE)
    {
        ++g_Stats.skipped;
        return 0;
    }

    // SoundInfo_t encodes nFlags as SND_FLAG_BITS_ENCODE (9 bits, 0..511).
    if (flags < 0 || (flags & ~kSoundFlagsEncodeMask) != 0)
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (!std::isfinite(volume) || volume < 0.0f || volume > 1.0f)
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (!std::isfinite(soundTime))
    {
        ++g_Stats.skipped;
        return 0;
    }

    // SoundInfo_t::WriteDelta checks (nFlags != SND_STOP) strictly, and SV_StartSound
    // ORs SND_DELAY whenever soundTime != 0.0f. Reject SND_STOP combined with other
    // flags or a non-zero soundTime so stop packets always stay well-formed.
    const bool isStop = (flags & SND_STOP) != 0;
    if (isStop && (flags != SND_STOP || soundTime != 0.0f))
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (pitch < (isStop ? 0 : 1) || pitch > 255)
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (speakerEntity != -1)
    {
        if (speakerEntity == kSoundFromPlayer)
        {
            ++g_Stats.skipped;
            return 0;
        }
        int resolvedSpeaker = ResolveSoundEntityIndex(speakerEntity, client);
        if (resolvedSpeaker < 0)
        {
            ++g_Stats.skipped;
            return 0;
        }
        speakerEntity = resolvedSpeaker;
    }

    ReliableSingleClientFilter filter(client);
    EmitSoundDirect(
        filter,
        entIndex,
        channel,
        sample,
        volume,
        static_cast<soundlevel_t>(level),
        flags,
        pitch,
        soundTime,
        speakerEntity);

    ++g_Stats.emitted;
    return 1;
}

cell_t Native_StopSoundToClient(IPluginContext *context, const cell_t *params)
{
    if (params[0] != 4)
        return context->ThrowNativeError("L4D2_StopSoundToClient expects 4 parameters, got %d", params[0]);

    if (!IsReliableSoundReady())
    {
        ++g_Stats.skipped;
        return 0;
    }

    int client = params[1];
    IGamePlayer *player = nullptr;
    if (!IsClientInGameFast(client, &player) || !player)
    {
        ++g_Stats.skipped;
        return 0;
    }

    int entIndex = ResolveSoundEntityIndex(params[2], client);
    int channel = params[3];
    if (entIndex < 0 || channel < 0 || channel > 7)
    {
        ++g_Stats.skipped;
        return 0;
    }

    char *sample = nullptr;
    if (context->LocalToString(params[4], &sample) != SP_ERROR_NONE || !sample || !sample[0])
    {
        ++g_Stats.skipped;
        return 0;
    }

    if (!IsSoundPrecachedStrict(sample))
    {
        ++g_Stats.skipped;
        return 0;
    }

    ReliableSingleClientFilter filter(client);
    EmitSoundDirect(
        filter,
        entIndex,
        channel,
        sample,
        0.0f,
        SNDLVL_NONE,
        SND_STOP,
        PITCH_NORM,
        0.0f,
        -1);

    ++g_Stats.stopped;
    return 1;
}

sp_nativeinfo_t g_Natives[] = {
    {"L4D2_IsReliableSoundAvailable",    Native_IsReliableSoundAvailable},
    {"L4D2_EmitSoundToClientReliable",   Native_EmitSoundToClientReliable},
    {"L4D2_StopSoundToClient",           Native_StopSoundToClient},
    {nullptr, nullptr},
};
} // namespace

L4D2ReliableSoundExtension g_L4D2ReliableSound;
CGlobalVars *gpGlobals = nullptr;
SMEXT_LINK(&g_L4D2ReliableSound);

bool L4D2ReliableSoundExtension::SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool)
{
    gpGlobals = ismm->GetCGlobals();
    if (!gpGlobals)
    {
        std::snprintf(error, maxlen, "Could not obtain CGlobalVars");
        return false;
    }

    ICvar *icvar = nullptr;
    GET_V_IFACE_CURRENT(GetEngineFactory, icvar, ICvar, CVAR_INTERFACE_VERSION);
    GET_V_IFACE_CURRENT(GetEngineFactory, g_EngineSound, IEngineSound, IENGINESOUND_SERVER_INTERFACE_VERSION);
    GET_V_IFACE_CURRENT(GetEngineFactory, g_StringTables, INetworkStringTableContainer, INTERFACENAME_NETWORKSTRINGTABLESERVER);
    g_pCVar = icvar;
    return true;
}

bool L4D2ReliableSoundExtension::SDK_OnLoad(char *error, size_t maxlength, bool /*late*/)
{
    g_Unloading = false;

    if (std::strcmp(g_pSM->GetGameFolderName(), "left4dead2") != 0)
    {
        std::snprintf(error, maxlength, "L4D2 Reliable Sound only supports Left 4 Dead 2");
        return false;
    }

    char configError[256] = "";
    if (!gameconfs->LoadGameConfigFile("l4d2_reliable_sound.games", &g_GameConfig, configError, sizeof(configError)))
    {
        std::snprintf(error, maxlength, "Could not load l4d2_reliable_sound.games: %s", configError);
        return false;
    }

    sharesys->AddNatives(myself, g_Natives);
    sharesys->RegisterLibrary(myself, "l4d2_reliable_sound");

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_CvReliableSound))
    {
        std::snprintf(error, maxlength, "Could not register ConVar l4d2_reliable_sound_enable");
        SDK_OnUnload();
        return false;
    }
    g_CvarRegistered = true;
    g_ReliableSoundCvar = g_CvReliableSound.GetInt() != 0;

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_StatusCommand))
    {
        std::snprintf(error, maxlength, "Could not register sm_l4d2_reliable_sound_status");
        SDK_OnUnload();
        return false;
    }
    g_StatusCommandRegistered = true;

    return true;
}

void L4D2ReliableSoundExtension::SDK_OnUnload()
{
    g_Unloading = true;

    if (g_StatusCommandRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_StatusCommand);
        g_StatusCommandRegistered = false;
    }
    if (g_CvarRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_CvReliableSound);
        g_CvarRegistered = false;
    }

    if (g_GameConfig)
    {
        gameconfs->CloseGameConfigFile(g_GameConfig);
        g_GameConfig = nullptr;
    }
}
