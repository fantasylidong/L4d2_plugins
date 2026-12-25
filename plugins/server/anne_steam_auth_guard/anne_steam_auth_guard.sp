#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <colors>
#include <left4dhooks>
#undef REQUIRE_PLUGIN
#include <SteamWorks>
#include <basecomm>
#include <sourcecomms>

#define PLUGIN_VERSION "2.0.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define STEAM_AUTH_NOTIFY_COOLDOWN 3.0
#define TEAM_SPECTATOR 1
#define TEAM_SURVIVOR_ID 2
#define TEAM_INFECTED 3
#define ZC_TANK 8

public Plugin myinfo =
{
	name = "Anne Steam Auth & Family Share Guard",
	author = "东 (Decoupled for L4d2_plugins)",
	description = "Locks unverified Steam sessions to spectator, blocks non-essential commands/chat/voice until authorized, and optionally kicks family-shared accounts.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

enum SteamAuthBlockNotice
{
	SteamAuthNotice_Pending = 0,
	SteamAuthNotice_Command,
	SteamAuthNotice_Chat
};

StringMap g_hSteamAuthAllowedCommands = null;
Handle g_hSteamAuthTimer[MAXPLAYERS + 1];
bool g_bSteamAuthBlockNotified[MAXPLAYERS + 1] = { false };
bool g_bSteamAuthVoiceMuted[MAXPLAYERS + 1] = { false };
float g_fSteamAuthNotifyAt[MAXPLAYERS + 1] = { 0.0 };
float g_fSteamAuthWatchStart[MAXPLAYERS + 1] = { 0.0 };
int g_iSteamAuthVerifiedUserId[MAXPLAYERS + 1] = { 0 };

ConVar hCvarRequireSteamAuth;
ConVar hCvarSteamAuthTimeout;
ConVar hCvarSteamAuthBlockCommands;
ConVar hCvarSteamAuthBlockChat;
ConVar hCvarSteamAuthBlockVoice;
ConVar hCvarKickFamilyAccount;
ConVar hCvarAllTalk;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	CreateNative("AnneSteamAuth_IsClientBlocked", Native_IsClientBlocked);
	RegPluginLibrary("anne_steam_auth_guard");
	MarkNativeAsOptional("SteamWorks_IsConnected");
	MarkNativeAsOptional("BaseComm_IsClientMuted");
	MarkNativeAsOptional("SourceComms_GetClientMuteType");
	return APLRes_Success;
}

public int Native_IsClientBlocked(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	return IsSteamAuthBlocked(client);
}

public void OnPluginStart()
{
	LoadTranslations("join.phrases");
	InitSteamAuthAllowedCommands();

	hCvarRequireSteamAuth = CreateConVar("join_require_steam_auth", "1", "SteamID 通过 Steam 验证前禁止加入生还者或特感队伍（只能旁观）", FCVAR_NONE, true, 0.0, true, 1.0);
	hCvarSteamAuthTimeout = CreateConVar("join_steam_auth_timeout", "180", "进入游戏后多少秒仍未通过 Steam 验证则踢出重连（0 = 只拦截不踢；服务器自身与 Steam 断联时不踢）", FCVAR_NONE, true, 0.0, true, 1800.0);
	hCvarSteamAuthBlockCommands = CreateConVar("join_steam_auth_block_commands", "1", "SteamID 通过验证前禁止除旁观和引擎必需命令外的所有指令", FCVAR_NONE, true, 0.0, true, 1.0);
	hCvarSteamAuthBlockChat = CreateConVar("join_steam_auth_block_chat", "1", "SteamID 通过验证前禁止普通聊天", FCVAR_NONE, true, 0.0, true, 1.0);
	hCvarSteamAuthBlockVoice = CreateConVar("join_steam_auth_block_voice", "1", "SteamID 通过验证前临时禁用语音发言", FCVAR_NONE, true, 0.0, true, 1.0);
	hCvarKickFamilyAccount = CreateConVar("join_enable_kickfamilyaccount", "0", "是否踢出 Steam 家庭共享账户（需安装 SteamWorks 扩展，默认 0 关闭）", FCVAR_NONE, true, 0.0, true, 1.0);

	hCvarRequireSteamAuth.AddChangeHook(OnSteamAuthSettingChanged);
	hCvarSteamAuthBlockVoice.AddChangeHook(OnSteamAuthSettingChanged);
	hCvarAllTalk = FindConVar("sv_alltalk");
	if (hCvarAllTalk != null)
		hCvarAllTalk.AddChangeHook(OnAllTalkChangedForSteamAuth);

	AddCommandListener(Command_SteamAuthGuard, "");
	HookEvent("player_team", Event_PlayerTeam);

	PrimeSteamAuthStateForOnlineClients();
}

public void OnPluginEnd()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (g_bSteamAuthVoiceMuted[client])
		{
			g_bSteamAuthVoiceMuted[client] = false;
			if (IsValidClient(client) && !IsFakeClient(client))
				ReleaseSteamAuthVoiceMute(client);
		}
	}
	delete g_hSteamAuthAllowedCommands;
}

public void OnMapEnd()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		g_hSteamAuthTimer[client] = null;
		g_bSteamAuthVoiceMuted[client] = false;
		g_fSteamAuthNotifyAt[client] = 0.0;
		g_fSteamAuthWatchStart[client] = 0.0;
	}
}

public void OnClientPutInServer(int client)
{
	StartSteamAuthWatch(client);
}

public void OnClientDisconnect(int client)
{
	if (1 <= client <= MaxClients)
	{
		g_bSteamAuthBlockNotified[client] = false;
		g_bSteamAuthVoiceMuted[client] = false;
		g_fSteamAuthNotifyAt[client] = 0.0;
		StopSteamAuthWatch(client);
	}
}

public void SteamWorks_OnValidateClient(int ownerauthid, int authid)
{
	if (ownerauthid > 0 && ownerauthid != authid && hCvarKickFamilyAccount.BoolValue)
	{
		char steamId[32];
		FormatEx(steamId, sizeof(steamId), "STEAM_1:%d:%d", (authid & 1), (authid >> 1));
		int client = GetIndexBySteamID(steamId);
		if (client != -1)
		{
			KickClient(client, "家庭共享账户无法进入本服务器");
		}
	}
}

int GetIndexBySteamID(const char[] targetSteamId)
{
	char auth[32];
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientConnected(i) && GetClientAuthId(i, AuthId_Steam2, auth, sizeof(auth)) && StrEqual(auth, targetSteamId))
			return i;
	}
	return -1;
}

public Action Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
	int target = GetClientOfUserId(event.GetInt("userid"));
	int team = event.GetInt("team");
	bool disconnect = event.GetBool("disconnect");

	if (!disconnect && IsSteamAuthBlocked(target))
	{
		RequestFrame(Frame_SyncSteamAuthVoiceMute, GetClientUserId(target));
		if (team == TEAM_SURVIVOR_ID || team == TEAM_INFECTED)
		{
			CreateTimer(0.1, Timer_EnforceSteamAuthTeam, GetClientUserId(target), TIMER_FLAG_NO_MAPCHANGE);
		}
	}
	return Plugin_Continue;
}

void InitSteamAuthAllowedCommands()
{
	delete g_hSteamAuthAllowedCommands;
	g_hSteamAuthAllowedCommands = new StringMap();

	static const char allowedCommands[][] =
	{
		"spec_next",
		"spec_prev",
		"spec_mode",
		"spec_player",
		"spec_goto",
		"spec_lerpto",
		"spec_autodirector",
		"spec_menu",
		"joinspectator",
		"vmodenable",
		"vban",
		"closed_htmlpage",
		"menuopen",
		"menuclosed",
		"menuselect",
		"disconnect",
		"retry",
		"+lookatweapon",
		"-lookatweapon",
		"snd_setsoundparam"
	};

	for (int i = 0; i < sizeof(allowedCommands); i++)
	{
		g_hSteamAuthAllowedCommands.SetValue(allowedCommands[i], 1);
	}
}

void PrimeSteamAuthStateForOnlineClients()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientConnected(client) || IsFakeClient(client))
			continue;

		if (HasValidSteamAuth(client))
		{
			g_iSteamAuthVerifiedUserId[client] = GetClientUserId(client);
			continue;
		}

		if (IsClientInGame(client))
		{
			StartSteamAuthWatch(client);
			int team = GetClientTeam(client);
			if (IsSteamAuthBlocked(client) && (team == TEAM_SURVIVOR_ID || team == TEAM_INFECTED))
				CreateTimer(0.1, Timer_EnforceSteamAuthTeam, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
		}
	}
}

public void OnSteamAuthSettingChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientConnected(client) || IsFakeClient(client))
			continue;

		if (!hCvarRequireSteamAuth.BoolValue)
		{
			StopSteamAuthWatch(client);
			SyncSteamAuthVoiceMute(client);
			continue;
		}

		if (IsSteamAuthBlocked(client))
		{
			if (IsClientInGame(client))
			{
				if (g_hSteamAuthTimer[client] == null)
					StartSteamAuthWatch(client);
				else
					SyncSteamAuthVoiceMute(client);

				int team = GetClientTeam(client);
				if (team == TEAM_SURVIVOR_ID || team == TEAM_INFECTED)
					CreateTimer(0.1, Timer_EnforceSteamAuthTeam, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
			}
		}
		else
		{
			SyncSteamAuthVoiceMute(client);
		}
	}
}

public void OnAllTalkChangedForSteamAuth(ConVar convar, const char[] oldValue, const char[] newValue)
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (IsValidClient(client) && !IsFakeClient(client) && IsSteamAuthBlocked(client))
			RequestFrame(Frame_SyncSteamAuthVoiceMute, GetClientUserId(client));
	}
}

bool IsSteamAuthBlocked(int client)
{
	if (!hCvarRequireSteamAuth.BoolValue || client <= 0 || client > MaxClients || !IsClientConnected(client) || IsFakeClient(client))
		return false;

	int userid = GetClientUserId(client);
	if (g_iSteamAuthVerifiedUserId[client] == userid)
		return false;

	if (!HasValidSteamAuth(client))
		return true;

	g_iSteamAuthVerifiedUserId[client] = userid;
	return false;
}

bool HasValidSteamAuth(int client)
{
	if (!IsClientAuthorized(client))
		return false;

	char auth[32];
	if (!GetClientAuthId(client, AuthId_Steam2, auth, sizeof(auth), true))
		return false;
	return strncmp(auth, "STEAM_ID_", 9) != 0 && strncmp(auth, "STEAM_", 6) == 0;
}

bool IsSpectatorJoinArgument(const char[] arg)
{
	return StrEqual(arg, "spectator", false) || StrEqual(arg, "1");
}

bool IsSteamAuthAllowedCommand(const char[] command)
{
	if (g_hSteamAuthAllowedCommands == null || command[0] == '\0')
		return false;

	char lower[64];
	int i = 0;
	while (command[i] != '\0')
	{
		if (i >= sizeof(lower) - 1)
			return false;
		char c = command[i];
		lower[i] = (c >= 'A' && c <= 'Z') ? (c + ('a' - 'A')) : c;
		i++;
	}
	lower[i] = '\0';

	int dummy;
	return g_hSteamAuthAllowedCommands.GetValue(lower, dummy);
}

bool IsSteamAuthChatTrigger(const char[] text)
{
	int pos = 0;
	while (text[pos] == ' ' || text[pos] == '\t' || text[pos] == '\r' || text[pos] == '\n' || text[pos] == '"')
	{
		pos++;
	}
	return text[pos] == '!' || text[pos] == '/';
}

void NotifySteamAuthBlocked(int client)
{
	NotifySteamAuthBlockedNotice(client, SteamAuthNotice_Pending);
}

void NotifySteamAuthBlockedNotice(int client, SteamAuthBlockNotice notice)
{
	if (!IsValidClient(client))
		return;

	float now = GetEngineTime();
	if (g_fSteamAuthNotifyAt[client] > now)
		return;

	g_fSteamAuthNotifyAt[client] = now + STEAM_AUTH_NOTIFY_COOLDOWN;
	g_bSteamAuthBlockNotified[client] = true;
	switch (notice)
	{
		case SteamAuthNotice_Command:
			CPrintToChat(client, "%t", "Join_SteamAuthCmdBlocked");
		case SteamAuthNotice_Chat:
			CPrintToChat(client, "%t", "Join_SteamAuthChatBlocked");
		default:
			CPrintToChat(client, "%t", "Join_SteamAuthPending");
	}
}

bool IsClientFormallyMuted(int client)
{
	if (!IsValidClient(client))
		return false;

	if (GetFeatureStatus(FeatureType_Native, "BaseComm_IsClientMuted") == FeatureStatus_Available
		&& BaseComm_IsClientMuted(client))
	{
		return true;
	}

	if (GetFeatureStatus(FeatureType_Native, "SourceComms_GetClientMuteType") == FeatureStatus_Available
		&& SourceComms_GetClientMuteType(client) != bNot)
	{
		return true;
	}

	return false;
}

void ReleaseSteamAuthVoiceMute(int client)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return;
	if (IsClientFormallyMuted(client))
		return;

	int flags = GetClientListeningFlags(client);
	if ((flags & VOICE_MUTED) != 0)
		SetClientListeningFlags(client, flags & ~VOICE_MUTED);
}

void SyncSteamAuthVoiceMute(int client)
{
	if (client <= 0 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client))
		return;

	bool wantMute = IsSteamAuthBlocked(client) && hCvarSteamAuthBlockVoice.BoolValue;
	if (wantMute)
	{
		int flags = GetClientListeningFlags(client);
		if ((flags & VOICE_MUTED) == 0)
			SetClientListeningFlags(client, flags | VOICE_MUTED);
		g_bSteamAuthVoiceMuted[client] = true;
		return;
	}

	if (g_bSteamAuthVoiceMuted[client])
	{
		g_bSteamAuthVoiceMuted[client] = false;
		ReleaseSteamAuthVoiceMute(client);
	}
}

public void Frame_SyncSteamAuthVoiceMute(int userid)
{
	int client = GetClientOfUserId(userid);
	if (client > 0)
		SyncSteamAuthVoiceMute(client);
}

Action HandleSteamAuthSayGuard(int client, int argc)
{
	char rawChat[256];
	if (argc > 0)
	{
		GetCmdArgString(rawChat, sizeof(rawChat));
		StripQuotes(rawChat);
	}
	bool isTrigger = IsSteamAuthChatTrigger(rawChat);

	if (hCvarSteamAuthBlockChat.BoolValue)
	{
		NotifySteamAuthBlockedNotice(client, isTrigger ? SteamAuthNotice_Command : SteamAuthNotice_Chat);
		return Plugin_Stop;
	}

	if (hCvarSteamAuthBlockCommands.BoolValue && isTrigger)
	{
		NotifySteamAuthBlockedNotice(client, SteamAuthNotice_Command);
		return Plugin_Stop;
	}

	return Plugin_Continue;
}

public Action Command_SteamAuthGuard(int client, const char[] command, int argc)
{
	if (client <= 0 || client > MaxClients || !IsClientConnected(client) || IsFakeClient(client))
		return Plugin_Continue;

	if (!IsSteamAuthBlocked(client))
		return Plugin_Continue;

	if (StrEqual(command, "say", false) || StrEqual(command, "say_team", false))
		return HandleSteamAuthSayGuard(client, argc);

	if (StrEqual(command, "jointeam", false))
	{
		char arg[32];
		if (argc >= 1)
			GetCmdArg(1, arg, sizeof(arg));
		if (IsSpectatorJoinArgument(arg))
			return Plugin_Continue;

		NotifySteamAuthBlocked(client);
		return Plugin_Stop;
	}

	if (!hCvarSteamAuthBlockCommands.BoolValue)
		return Plugin_Continue;

	if (StrEqual(command, "joingame", false))
	{
		if (IsClientInGame(client) && GetClientTeam(client) == 0)
			ChangeClientTeam(client, TEAM_SPECTATOR);
		NotifySteamAuthBlocked(client);
		return Plugin_Stop;
	}

	if (IsSteamAuthAllowedCommand(command))
		return Plugin_Continue;

	if (IsClientInGame(client))
		NotifySteamAuthBlockedNotice(client, SteamAuthNotice_Command);
	return Plugin_Stop;
}

public Action OnClientSayCommand(int client, const char[] command, const char[] sArgs)
{
	if (client <= 0 || client > MaxClients || !IsClientConnected(client) || IsFakeClient(client))
		return Plugin_Continue;

	if (!IsSteamAuthBlocked(client))
		return Plugin_Continue;

	bool isTrigger = IsSteamAuthChatTrigger(sArgs);
	if (hCvarSteamAuthBlockChat.BoolValue)
	{
		NotifySteamAuthBlockedNotice(client, isTrigger ? SteamAuthNotice_Command : SteamAuthNotice_Chat);
		return Plugin_Stop;
	}

	if (hCvarSteamAuthBlockCommands.BoolValue && isTrigger)
	{
		NotifySteamAuthBlockedNotice(client, SteamAuthNotice_Command);
		return Plugin_Stop;
	}

	return Plugin_Continue;
}

void StartSteamAuthWatch(int client)
{
	StopSteamAuthWatch(client);
	g_bSteamAuthBlockNotified[client] = false;
	g_fSteamAuthNotifyAt[client] = 0.0;
	g_fSteamAuthWatchStart[client] = 0.0;
	if (!IsSteamAuthBlocked(client))
	{
		SyncSteamAuthVoiceMute(client);
		return;
	}

	g_fSteamAuthWatchStart[client] = GetEngineTime();
	SyncSteamAuthVoiceMute(client);
	RequestFrame(Frame_SyncSteamAuthVoiceMute, GetClientUserId(client));
	g_hSteamAuthTimer[client] = CreateTimer(5.0, Timer_SteamAuthWatch, GetClientUserId(client), TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

void StopSteamAuthWatch(int client)
{
	g_fSteamAuthWatchStart[client] = 0.0;
	if (g_hSteamAuthTimer[client] != null)
	{
		delete g_hSteamAuthTimer[client];
		g_hSteamAuthTimer[client] = null;
	}
}

public void OnClientAuthorized(int client, const char[] auth)
{
	if (IsFakeClient(client) || !HasValidSteamAuth(client))
		return;

	g_iSteamAuthVerifiedUserId[client] = GetClientUserId(client);
	SyncSteamAuthVoiceMute(client);

	if (g_hSteamAuthTimer[client] == null)
		return;

	StopSteamAuthWatch(client);
	if (IsClientInGame(client) && g_bSteamAuthBlockNotified[client])
		CPrintToChat(client, "%t", "Join_SteamAuthPassed");
}

public Action Timer_SteamAuthWatch(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (client <= 0)
		return Plugin_Stop;

	if (!IsSteamAuthBlocked(client))
	{
		g_hSteamAuthTimer[client] = null;
		g_fSteamAuthWatchStart[client] = 0.0;
		SyncSteamAuthVoiceMute(client);
		if (g_iSteamAuthVerifiedUserId[client] == userid && IsClientInGame(client) && g_bSteamAuthBlockNotified[client])
			CPrintToChat(client, "%t", "Join_SteamAuthPassed");
		return Plugin_Stop;
	}

	SyncSteamAuthVoiceMute(client);
	if (IsClientInGame(client) && !g_bSteamAuthBlockNotified[client])
	{
		NotifySteamAuthBlocked(client);
	}

	int timeout = hCvarSteamAuthTimeout.IntValue;
	if (timeout <= 0)
		return Plugin_Continue;

	float now = GetEngineTime();
	if (g_fSteamAuthWatchStart[client] <= 0.0)
	{
		g_fSteamAuthWatchStart[client] = now;
		return Plugin_Continue;
	}

	if ((now - g_fSteamAuthWatchStart[client]) < float(timeout))
		return Plugin_Continue;

	if (IsServerSteamOffline())
		return Plugin_Continue;

	g_hSteamAuthTimer[client] = null;
	g_fSteamAuthWatchStart[client] = 0.0;
	KickClient(client, "%T", "Join_SteamAuthKick", client);
	return Plugin_Stop;
}

bool IsServerSteamOffline()
{
	return GetFeatureStatus(FeatureType_Native, "SteamWorks_IsConnected") == FeatureStatus_Available
		&& !SteamWorks_IsConnected();
}

public Action Timer_EnforceSteamAuthTeam(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (client <= 0 || !IsValidClient(client) || !IsSteamAuthBlocked(client))
		return Plugin_Stop;

	int team = GetClientTeam(client);
	if (team != TEAM_SURVIVOR_ID && team != TEAM_INFECTED)
		return Plugin_Stop;

	ReleaseSurvivorBotOwnership(client);
	if (team == TEAM_INFECTED && IsPlayerAlive(client))
	{
		int zc = GetEntProp(client, Prop_Send, "m_zombieClass");
		bool materialized = !GetEntProp(client, Prop_Send, "m_isGhost", 1);
		if (zc == ZC_TANK || materialized)
			L4D_ReplaceWithBot(client);
	}
	ChangeClientTeam(client, TEAM_SPECTATOR);
	ReleaseSurvivorBotOwnership(client);

	RequestFrame(Frame_SyncSteamAuthVoiceMute, userid);
	NotifySteamAuthBlocked(client);
	return Plugin_Stop;
}

public Action L4D_OnTakeOverBot(int client)
{
	if (IsSteamAuthBlocked(client))
	{
		NotifySteamAuthBlocked(client);
		return Plugin_Handled;
	}
	return Plugin_Continue;
}

void ReleaseSurvivorBotOwnership(int client)
{
	int userid = GetClientUserId(client);
	for (int bot = 1; bot <= MaxClients; bot++)
	{
		if (!IsClientInGame(bot) || !IsFakeClient(bot) || !HasEntProp(bot, Prop_Send, "m_humanSpectatorUserID"))
			continue;
		if (GetEntProp(bot, Prop_Send, "m_humanSpectatorUserID") == userid)
			SetEntProp(bot, Prop_Send, "m_humanSpectatorUserID", 0);
	}
}
