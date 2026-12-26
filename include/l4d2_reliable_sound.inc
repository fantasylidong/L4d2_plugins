#if defined _l4d2_reliable_sound_included
    #endinput
#endif
#define _l4d2_reliable_sound_included

#define L4D2_RELIABLE_SOUND_LIBRARY "l4d2_reliable_sound"

/**
 * Returns whether the L4D2 Reliable Sound native emitter is currently enabled
 * and ready (l4d2_reliable_sound_enable = 1 and engine sound interfaces resolved).
 *
 * @return              True if reliable unicast sound dispatch is active, false otherwise.
 */
native bool L4D2_IsReliableSoundAvailable();

/**
 * Emits a precached sound to a single client over the reliable netchan stream
 * (SVC_Sounds reliable), bypassing the unreliable CGameClient::m_Sounds queue
 * (sv_multiplayer_sounds) and UDP snapshot loss.
 * Invokes IEngineSound::EmitSound directly via SH_CALL (bypassing AddNormalSoundHook)
 * so third-party Plugin_Changed hooks cannot downgrade the reliable filter.
 *
 * @param client        In-game client index (1..MaxClients).
 * @param sample        Precached sound path relative to sound/.
 * @param entity        Source entity index/ref, SOUND_FROM_PLAYER (-2), SOUND_FROM_LOCAL_PLAYER (-1), or SOUND_FROM_WORLD (0).
 * @param channel       Sound channel 0..7 (default 6 = SNDCHAN_STATIC).
 * @param level         Sound level 0..511 dB (default 75 = SNDLEVEL_NORMAL).
 * @param flags         Sound flags 0..511 (default 0 = SND_NOFLAGS; SND_STOP cannot be combined with other flags or non-zero soundtime).
 * @param volume        Volume 0.0..1.0 (default 1.0 = SNDVOL_NORMAL).
 * @param pitch         Pitch 1..255 (0..255 with SND_STOP; default 100 = SNDPITCH_NORMAL).
 * @param speakerentity Optional speaker entity index/ref (-1 = none).
 * @param soundtime     Scheduled server soundtime (default 0.0 = immediate).
 * @return              True if dispatched reliably, false if disabled/unavailable/invalid.
 */
native bool L4D2_EmitSoundToClientReliable(
    int client,
    const char[] sample,
    int entity = -2,
    int channel = 6,
    int level = 75,
    int flags = 0,
    float volume = 1.0,
    int pitch = 100,
    int speakerentity = -1,
    float soundtime = 0.0);

/**
 * Sends a reliable unicast SND_STOP to a single client instead of the engine's
 * all-player broadcast StopSound. Bypasses AddNormalSoundHook via SH_CALL.
 *
 * @param client        In-game client index (1..MaxClients).
 * @param entity        Source entity index/ref, SOUND_FROM_PLAYER (-2), SOUND_FROM_LOCAL_PLAYER (-1), or SOUND_FROM_WORLD (0).
 * @param channel       Sound channel 0..7.
 * @param sample        Precached sound path relative to sound/.
 * @return              True if dispatched reliably, false if disabled/unavailable/invalid.
 */
native bool L4D2_StopSoundToClient(
    int client,
    int entity,
    int channel,
    const char[] sample);

public Extension __ext_l4d2_reliable_sound =
{
    name = "L4D2 Reliable Sound",
    file = "l4d2_reliable_sound.ext",
#if defined AUTOLOAD_EXTENSIONS
    autoload = 1,
#else
    autoload = 0,
#endif
#if defined REQUIRE_EXTENSIONS
    required = 1,
#else
    required = 0,
#endif
};

#if !defined REQUIRE_EXTENSIONS
public void __ext_l4d2_reliable_sound_SetNTVOptional()
{
    MarkNativeAsOptional("L4D2_IsReliableSoundAvailable");
    MarkNativeAsOptional("L4D2_EmitSoundToClientReliable");
    MarkNativeAsOptional("L4D2_StopSoundToClient");
}
#endif
