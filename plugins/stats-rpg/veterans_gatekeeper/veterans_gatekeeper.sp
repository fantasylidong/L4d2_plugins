#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>

#undef REQUIRE_PLUGIN
#include <veterans>
#include <l4dstats>

#define PLUGIN_VERSION "1.0.0"

ConVar g_cvEnable;
ConVar g_cvAction;
ConVar g_cvBanTime;
ConVar g_cvMinTotal;
ConVar g_cvMinReal;
ConVar g_cvMinTotalMinus2W;
ConVar g_cvMinServer;
ConVar g_cvMaxTotal;
ConVar g_cvExcludePrivileged;
ConVar g_cvExcludeReserved;
ConVar g_cvExcludeGroup;
ConVar g_cvExcludeGroupPlay;
ConVar g_cvCheckDelay;

bool g_bVeteransAvailable = false;
bool g_bExempt[MAXPLAYERS + 1];
bool g_bSpectateOnly[MAXPLAYERS + 1];
bool g_bDecisionAnnounced[MAXPLAYERS + 1];

char g_sExcludeFile[PLATFORM_MAX_PATH];

public Plugin myinfo =
{
	name = "Veterans Admission Gatekeeper (游戏时长准入与旁观门禁)",
	author = "Soroush Falahati, 东 (fantasylidong)",
	description = "独立解耦的玩家游戏时长准入门禁策略插件，调用 Veterans_Get 执行最低/最高时长拦截、强制旁观或踢出",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

public void OnPluginStart()
{
	LoadTranslations("veterans.phrases");

	CreateConVar("sm_veterans_gatekeeper_version", PLUGIN_VERSION, "Veterans Gatekeeper Version", FCVAR_SPONLY | FCVAR_DONTRECORD);

	g_cvEnable            = CreateConVar("sm_veterans_gate_enable", "1", "是否启用游戏时长准入门禁策略 (0=关闭仅查询不踢人, 1=启用准入拦截)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAction            = CreateConVar("sm_veterans_action", "1", "不满足时长要求时的处置方式 (0=强制旁观禁止加入生还/特感, 1=踢出或临时封禁)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvBanTime           = CreateConVar("sm_veterans_bantime", "10", "sm_veterans_action=1 时封禁分钟数 (0=仅踢出不封禁)", FCVAR_NONE, true, 0.0);
	g_cvMinTotal          = CreateConVar("sm_veterans_mintotal", "0", "最低 Steam 总游玩时长门槛（分钟，0=不限制）", FCVAR_NONE, true, 0.0);
	g_cvMinReal           = CreateConVar("sm_veterans_minreal", "0", "最低 Steam 实际对局时长门槛（分钟，0=不限制）", FCVAR_NONE, true, 0.0);
	g_cvMinTotalMinus2W   = CreateConVar("sm_veterans_mintotalminuslastweeks", "0", "扣除最近两周后的最低 Steam 总时长门槛（分钟，防挂时长小号，0=不限制）", FCVAR_NONE, true, 0.0);
	g_cvMinServer         = CreateConVar("sm_veterans_minServertotal", "0", "最低本服累计游玩时长门槛（分钟，来自 l4d_stats，0=不限制）", FCVAR_NONE, true, 0.0);
	g_cvMaxTotal          = CreateConVar("sm_veterans_maxtotal", "0", "最高 Steam 总游玩时长上限（分钟，用于萌新专服防炸鱼，0=不限制）", FCVAR_NONE, true, 0.0);
	g_cvExcludePrivileged = CreateConVar("sm_veterans_excludeprivileged", "1", "是否豁免任何拥有管理员权限的玩家 (0=否, 1=是)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvExcludeReserved   = CreateConVar("sm_veterans_excludereservedslots", "1", "是否豁免拥有预留通道权限的玩家 (0=否, 1=是)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvExcludeGroup      = CreateConVar("sm_veterans_excludegroupmember", "1", "是否豁免本服 Steam 群组成员免于被踢出 (0=否, 1=是)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvExcludeGroupPlay  = CreateConVar("sm_veterans_excludegroupmemberplay", "1", "时长未达标的 Steam 群组成员是否允许上场游玩 (1=允许正常游玩, 0=免踢但仅限旁观)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvCheckDelay        = CreateConVar("sm_veterans_check_delay", "6.0", "玩家进服后首次执行准入复核的延迟秒数（等待异步 API/DB 返回）", FCVAR_NONE, true, 1.0, true, 60.0);

	BuildPath(Path_SM, g_sExcludeFile, sizeof(g_sExcludeFile), "data/veterans_exclude.txt");

	RegAdminCmd("sm_veterans_exclude", Cmd_AddWhitelist, ADMFLAG_GENERIC, "将指定 SteamID 加入时长门禁白名单: sm_veterans_exclude <STEAM_1:...>");
	RegAdminCmd("sm_veterans_include", Cmd_RemoveWhitelist, ADMFLAG_GENERIC, "将指定 SteamID 移出时长门禁白名单: sm_veterans_include <STEAM_1:...>");

	HookEvent("player_team", Event_PlayerTeam, EventHookMode_Post);
	AddCommandListener(Listener_JoinTeam, "jointeam");
}

public void OnAllPluginsLoaded()
{
	g_bVeteransAvailable = LibraryExists("veterans");
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "veterans"))
	{
		g_bVeteransAvailable = true;
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "veterans"))
	{
		g_bVeteransAvailable = false;
	}
}

public void OnClientConnected(int client)
{
	g_bExempt[client] = false;
	g_bSpectateOnly[client] = false;
	g_bDecisionAnnounced[client] = false;
}

public void OnClientDisconnect(int client)
{
	g_bExempt[client] = false;
	g_bSpectateOnly[client] = false;
	g_bDecisionAnnounced[client] = false;
}

public void OnClientPostAdminCheck(int client)
{
	if (!IsValidHuman(client) || !g_cvEnable.BoolValue)
	{
		return;
	}

	if (CheckAdminOrWhitelistExempt(client, true))
	{
		g_bExempt[client] = true;
		return;
	}

	CreateTimer(g_cvCheckDelay.FloatValue, Timer_DelayedEvaluate, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

public void Veterans_OnClientDataReady(int client)
{
	if (IsValidHuman(client) && g_cvEnable.BoolValue && IsClientAuthorized(client))
	{
		CreateTimer(0.5, Timer_DelayedEvaluate, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public void l4dstats_SuccessGetPlayerTime(int client)
{
	if (IsValidHuman(client) && g_cvEnable.BoolValue)
	{
		CreateTimer(0.5, Timer_DelayedEvaluate, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public Action Timer_DelayedEvaluate(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client) || !g_cvEnable.BoolValue)
	{
		return Plugin_Stop;
	}
	EvaluateClientAdmission(client);
	return Plugin_Stop;
}

bool HasAnyThresholdConfigured()
{
	return g_cvMinTotal.IntValue > 0
		|| g_cvMinReal.IntValue > 0
		|| g_cvMinTotalMinus2W.IntValue > 0
		|| g_cvMinServer.IntValue > 0
		|| g_cvMaxTotal.IntValue > 0;
}

bool CheckAdminOrWhitelistExempt(int client, bool announce)
{
	AdminId adminId = GetUserAdmin(client);
	if (adminId != INVALID_ADMIN_ID)
	{
		bool exempt = false;
		if (g_cvExcludePrivileged.BoolValue)
		{
			exempt = true;
		}
		else if (g_cvExcludeReserved.BoolValue && GetAdminFlag(adminId, Admin_Reservation))
		{
			exempt = true;
		}
		else if (GetAdminFlag(adminId, Admin_Generic) || GetAdminFlag(adminId, Admin_Root))
		{
			exempt = true;
		}

		if (exempt)
		{
			if (announce && !g_bDecisionAnnounced[client])
			{
				g_bDecisionAnnounced[client] = true;
				CPrintToChatAll("%t", "Veterans_PlayerDurationDetectionAdministratorExempt", client);
			}
			return true;
		}
	}

	char steamId[64];
	if (GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId)) && IsWhitelisted(steamId))
	{
		return true;
	}
	return false;
}

void EvaluateClientAdmission(int client)
{
	if (!g_cvEnable.BoolValue || !g_bVeteransAvailable || !HasAnyThresholdConfigured())
	{
		return;
	}
	if (GetFeatureStatus(FeatureType_Native, "Veterans_Get") != FeatureStatus_Available)
	{
		return;
	}
	if (g_bExempt[client] || CheckAdminOrWhitelistExempt(client, false))
	{
		g_bExempt[client] = true;
		g_bSpectateOnly[client] = false;
		return;
	}

	int totalTime  = view_as<int>(Veterans_Get(client, TIME_TOTAL));
	int realTime   = view_as<int>(Veterans_Get(client, TIME_REAL));
	int serverTime = view_as<int>(Veterans_Get(client, TIME_SERVER));
	int twoWeek    = view_as<int>(Veterans_Get(client, TIME_2WEEK));
	int isGroup    = view_as<int>(Veterans_Get(client, GOURP_MEMBER));

	int totalMinus2W = (totalTime > twoWeek) ? (totalTime - twoWeek) : 0;

	bool qualified = true;
	bool exceededMax = false;

	if (g_cvMinTotal.IntValue > 0 && totalTime < g_cvMinTotal.IntValue)
	{
		qualified = false;
	}
	if (g_cvMinReal.IntValue > 0 && realTime < g_cvMinReal.IntValue)
	{
		qualified = false;
	}
	if (g_cvMinTotalMinus2W.IntValue > 0 && totalMinus2W < g_cvMinTotalMinus2W.IntValue)
	{
		qualified = false;
	}
	if (g_cvMinServer.IntValue > 0 && serverTime < g_cvMinServer.IntValue)
	{
		qualified = false;
	}
	if (g_cvMaxTotal.IntValue > 0 && totalTime > g_cvMaxTotal.IntValue)
	{
		qualified = false;
		exceededMax = true;
	}

	if (qualified)
	{
		g_bSpectateOnly[client] = false;
		return;
	}

	if (!exceededMax && g_cvExcludeGroup.BoolValue && isGroup != 0)
	{
		if (g_cvExcludeGroupPlay.BoolValue)
		{
			g_bSpectateOnly[client] = false;
			if (!g_bDecisionAnnounced[client])
			{
				g_bDecisionAnnounced[client] = true;
				CPrintToChatAll("%t", "Veterans_PlayerDurationDetectionPlayerGame", client);
			}
			return;
		}
		else
		{
			g_bSpectateOnly[client] = true;
			if (!g_bDecisionAnnounced[client])
			{
				g_bDecisionAnnounced[client] = true;
				CPrintToChatAll("%t", "Veterans_PlayerTimeDetectionPlayerGame", client);
			}
			EnforceSpectatorIfInTeam(client);
			return;
		}
	}

	if (g_cvAction.IntValue == 0)
	{
		g_bSpectateOnly[client] = true;
		if (!g_bDecisionAnnounced[client])
		{
			g_bDecisionAnnounced[client] = true;
			CPrintToChat(client, "%t", "Veterans_PlayerDurationDetectionNotMeet");
		}
		EnforceSpectatorIfInTeam(client);
		return;
	}

	if (!g_bDecisionAnnounced[client])
	{
		g_bDecisionAnnounced[client] = true;
		CPrintToChatAll("%t", "Veterans_PlayerTimeDetectionPlayerGameTime", client);
	}

	char reason[256];
	if (exceededMax)
	{
		FormatEx(reason, sizeof(reason), "本服为新手专服，最高允许 %.1f 小时总时长（当前 %.1f 小时）",
			g_cvMaxTotal.FloatValue / 60.0, totalTime / 60.0);
	}
	else
	{
		FormatEx(reason, sizeof(reason), "%T", "REJECTED", client,
			g_cvMinServer.FloatValue / 60.0,
			g_cvMinTotal.FloatValue / 60.0,
			g_cvMinTotalMinus2W.FloatValue / 60.0);
	}
	PunishUnqualifiedClient(client, reason);
}

void EnforceSpectatorIfInTeam(int client)
{
	if (IsClientInGame(client) && GetClientTeam(client) > 1)
	{
		ChangeClientTeam(client, 1);
		CPrintToChat(client, "%t", "Veterans_PlayerDurationDetectionNotMeet");
	}
}

public Action Listener_JoinTeam(int client, const char[] command, int argc)
{
	if (!g_cvEnable.BoolValue || !IsValidHuman(client) || !g_bSpectateOnly[client])
	{
		return Plugin_Continue;
	}

	char arg[16];
	GetCmdArg(1, arg, sizeof(arg));
	int targetTeam = StringToInt(arg);
	if (targetTeam == 2 || targetTeam == 3 || StrEqual(arg, "Survivor", false) || StrEqual(arg, "Infected", false))
	{
		CPrintToChat(client, "%t", "Veterans_PlayerDurationDetectionNotMeet");
		return Plugin_Handled;
	}
	return Plugin_Continue;
}

public void Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_cvEnable.BoolValue || event.GetBool("isbot"))
	{
		return;
	}
	int client = GetClientOfUserId(event.GetInt("userid"));
	int newTeam = event.GetInt("team");
	if (IsValidHuman(client) && g_bSpectateOnly[client] && (newTeam == 2 || newTeam == 3))
	{
		RequestFrame(Frame_MoveToSpectator, GetClientUserId(client));
	}
}

public void Frame_MoveToSpectator(any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (IsValidHuman(client) && g_bSpectateOnly[client])
	{
		EnforceSpectatorIfInTeam(client);
	}
}

void PunishUnqualifiedClient(int client, const char[] reason)
{
	int banMinutes = g_cvBanTime.IntValue;
	if (banMinutes > 0)
	{
		BanClient(client, banMinutes, BANFLAG_AUTHID, reason, reason);
	}
	else
	{
		KickClient(client, "%s", reason);
	}
}

void NormalizeSteamId2(char[] steamId, int maxlen)
{
	TrimString(steamId);
	StripQuotes(steamId);
	if (strncmp(steamId, "STEAM_0:", 8, false) == 0)
	{
		steamId[6] = '1';
	}
	strcopy(steamId, maxlen, steamId);
}

public Action Cmd_AddWhitelist(int client, int args)
{
	if (args < 1)
	{
		ReplyToCommand(client, "用法: sm_veterans_exclude <STEAM_1:X:YYYYYY> [...]");
		return Plugin_Handled;
	}

	KeyValues kv = new KeyValues("VeteranExcludedPlayers");
	kv.ImportFromFile(g_sExcludeFile);

	for (int i = 1; i <= args; i++)
	{
		char steamId[32];
		GetCmdArg(i, steamId, sizeof(steamId));
		NormalizeSteamId2(steamId, sizeof(steamId));
		if (strncmp(steamId, "STEAM_1:", 8, false) == 0)
		{
			kv.JumpToKey(steamId, true);
			kv.SetNum("Excluded", 1);
			kv.Rewind();

			char msg[256];
			FormatEx(msg, sizeof(msg), "%T", "EXCLUDED", client, steamId);
			ReplyToCommand(client, "%s", msg);
		}
	}

	kv.ExportToFile(g_sExcludeFile);
	delete kv;
	return Plugin_Handled;
}

public Action Cmd_RemoveWhitelist(int client, int args)
{
	if (args < 1)
	{
		ReplyToCommand(client, "用法: sm_veterans_include <STEAM_1:X:YYYYYY> [...]");
		return Plugin_Handled;
	}

	KeyValues kv = new KeyValues("VeteranExcludedPlayers");
	kv.ImportFromFile(g_sExcludeFile);

	for (int i = 1; i <= args; i++)
	{
		char steamId[32];
		GetCmdArg(i, steamId, sizeof(steamId));
		NormalizeSteamId2(steamId, sizeof(steamId));
		if (kv.JumpToKey(steamId, false))
		{
			kv.DeleteThis();
			kv.Rewind();
		}
		char msg[256];
		FormatEx(msg, sizeof(msg), "%T", "INCLUDED", client, steamId);
		ReplyToCommand(client, "%s", msg);
	}

	kv.ExportToFile(g_sExcludeFile);
	delete kv;
	return Plugin_Handled;
}

bool IsWhitelisted(const char[] rawSteamId)
{
	char steamId[32];
	strcopy(steamId, sizeof(steamId), rawSteamId);
	NormalizeSteamId2(steamId, sizeof(steamId));

	KeyValues kv = new KeyValues("VeteranExcludedPlayers");
	if (!kv.ImportFromFile(g_sExcludeFile))
	{
		delete kv;
		return false;
	}

	bool excluded = false;
	if (kv.JumpToKey(steamId, false) && kv.GetNum("Excluded", 0) > 0)
	{
		excluded = true;
	}
	else
	{
		kv.Rewind();
		steamId[6] = '0';
		if (kv.JumpToKey(steamId, false) && kv.GetNum("Excluded", 0) > 0)
		{
			excluded = true;
		}
	}
	delete kv;
	return excluded;
}

bool IsValidHuman(int client)
{
	return client >= 1 && client <= MaxClients && IsClientConnected(client) && !IsFakeClient(client);
}
