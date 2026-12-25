#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#undef REQUIRE_PLUGIN
#include <left4dhooks>
#include <SteamWorks>

#define PLUGIN_VERSION "1.2.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))

public Plugin myinfo =
{
	name = "Anne Lobby Unreserve, Slots & Game Description",
	author = "东 (Decoupled for L4d2_plugins)",
	description = "Event/timer-driven SteamWorks game description updater (zero OnGameFrame overhead), automatic lobby unreserver, and !slots manager.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

ConVar g_cvGameDesc;
ConVar g_cvUnreserveThreshold;
ConVar g_cvSlotsDefault;
ConVar g_cvDisableSbFixAtFull;
ConVar g_cvSvMaxPlayers = null;

int g_iConfiguredSlots = 0;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("L4D_LobbyUnreserve");
	MarkNativeAsOptional("SteamWorks_SetGameDescription");
	return APLRes_Success;
}

public void OnPluginStart()
{
	g_cvGameDesc = CreateConVar("anne_gamedesc_override", "", "自定义 Steam 服务器浏览器游戏描述文本（留空则保持原版 L4D2 描述；事件驱动设置，零每帧开销）");
	g_cvUnreserveThreshold = CreateConVar("anne_lobby_unreserve_humans", "5", "当在服真人数量达到该值时自动解除大厅预约并关闭 sv_allow_lobby_connect_only（0 = 关闭自动解绑）", FCVAR_NONE, true, 0.0, true, 32.0);
	g_cvSlotsDefault = CreateConVar("anne_slots_max", "0", "切图/过关时自动应用的 sv_maxplayers 席位数（0 = 不主动覆盖）", FCVAR_NONE, true, 0.0, true, 32.0);
	g_cvDisableSbFixAtFull = CreateConVar("anne_disable_sbfix_when_full", "0", "真人数量达到 survivor_limit 时是否自动关闭 sb_fix_enabled (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);

	g_cvSvMaxPlayers = FindConVar("sv_maxplayers");
	g_iConfiguredSlots = g_cvSlotsDefault.IntValue;

	g_cvGameDesc.AddChangeHook(OnGameDescChanged);
	g_cvSlotsDefault.AddChangeHook(OnSlotsDefaultChanged);

	RegAdminCmd("sm_slots", Command_SetSlots, ADMFLAG_GENERIC, "Set server max player slots (sm_slots <1-32>) and unreserve lobby if > 4");
}

public void OnMapStart()
{
	ApplyGameDescription();
	ApplyConfiguredSlots();
	CreateTimer(5.0, Timer_ReapplyGameDescription, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void OnConfigsExecuted()
{
	ApplyGameDescription();
	ApplyConfiguredSlots();
}

public void SteamWorks_SteamServersConnected()
{
	ApplyGameDescription();
}

public Action Timer_ReapplyGameDescription(Handle timer)
{
	ApplyGameDescription();
	return Plugin_Stop;
}

public void OnGameDescChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	ApplyGameDescription();
}

public void OnSlotsDefaultChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_iConfiguredSlots = convar.IntValue;
	ApplyConfiguredSlots();
}

void ApplyGameDescription()
{
	if (GetFeatureStatus(FeatureType_Native, "SteamWorks_SetGameDescription") != FeatureStatus_Available)
		return;

	char desc[128];
	g_cvGameDesc.GetString(desc, sizeof(desc));
	TrimString(desc);
	if (desc[0] != '\0')
	{
		SteamWorks_SetGameDescription(desc);
	}
}

void ApplyConfiguredSlots()
{
	if (g_iConfiguredSlots <= 0)
		return;

	if (g_cvSvMaxPlayers == null)
		g_cvSvMaxPlayers = FindConVar("sv_maxplayers");
	if (g_cvSvMaxPlayers != null)
		g_cvSvMaxPlayers.SetInt(g_iConfiguredSlots);

	if (g_iConfiguredSlots > 4)
		UnreserveServerLobby();
}

void UnreserveServerLobby()
{
	if (GetFeatureStatus(FeatureType_Native, "L4D_LobbyUnreserve") == FeatureStatus_Available)
		L4D_LobbyUnreserve();

	ConVar lobbyOnly = FindConVar("sv_allow_lobby_connect_only");
	if (lobbyOnly != null)
		lobbyOnly.SetInt(0);
}

public void OnClientPutInServer(int client)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return;

	int humans = CountConnectedHumans();
	int threshold = g_cvUnreserveThreshold.IntValue;
	if (threshold > 0 && humans >= threshold)
	{
		UnreserveServerLobby();
	}

	if (g_cvDisableSbFixAtFull.BoolValue)
	{
		ConVar surLimit = FindConVar("survivor_limit");
		int limit = surLimit != null ? surLimit.IntValue : 4;
		if (humans >= limit)
		{
			ConVar sbFix = FindConVar("sb_fix_enabled");
			if (sbFix != null && sbFix.BoolValue)
				sbFix.SetInt(0);
		}
	}
}

public Action Command_SetSlots(int client, int args)
{
	if (args < 1)
	{
		int current = (g_cvSvMaxPlayers != null) ? g_cvSvMaxPlayers.IntValue : MaxClients;
		ReplyToCommand(client, "[Slots] 当前席位上限: %d | 用法: sm_slots <1-32>", current);
		return Plugin_Handled;
	}

	char arg[16];
	GetCmdArg(1, arg, sizeof(arg));
	int slots = StringToInt(arg);
	if (slots < 1 || slots > 32)
	{
		ReplyToCommand(client, "[Slots] 席位数必须在 1 到 32 之间。");
		return Plugin_Handled;
	}

	g_iConfiguredSlots = slots;
	if (g_cvSvMaxPlayers == null)
		g_cvSvMaxPlayers = FindConVar("sv_maxplayers");
	if (g_cvSvMaxPlayers != null)
		g_cvSvMaxPlayers.SetInt(slots);

	if (slots > 4)
		UnreserveServerLobby();

	PrintToChatAll("\x04[Slots]\x01 服务器最大人数已调整为 \x05%d\x01 人。", slots);
	return Plugin_Handled;
}

int CountConnectedHumans()
{
	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidClient(i) && !IsFakeClient(i))
			count++;
	}
	return count;
}
