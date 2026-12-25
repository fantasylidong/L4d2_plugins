#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#include <ripext>
#include <veterans>

#undef REQUIRE_PLUGIN
#include <l4dstats>

#define PLUGIN_VERSION "1.5.0"
#define STEAM_API_HOST "https://api.steampowered.com"
#define ENDPOINT_OWNED_GAMES "/IPlayerService/GetOwnedGames/v1"
#define ENDPOINT_USER_STATS  "/ISteamUserStats/GetUserStatsForGame/v2"
#define ENDPOINT_USER_GROUPS "/ISteamUser/GetUserGroupList/v1"

enum struct VeteranData
{
	int totalPlaytime;
	int realPlaytime;
	int last2WeeksTime;
	int serverTime;
	int isGroupMember;
	bool steamQueried;
	bool statsQueried;
}

VeteranData g_Player[MAXPLAYERS + 1];
bool g_bConnectAnnounce[MAXPLAYERS + 1];
bool g_bMapChanging = false;
bool g_bL4DStatsAvailable = false;

StringMap g_hAnnouncedMap = null;
GlobalForward g_fwdDataReady = null;

ConVar g_cvEnable;
ConVar g_cvApiKey;
ConVar g_cvGameId;
ConVar g_cvCacheTime;
ConVar g_cvGroupCount;
ConVar g_cvAnnounce;
ConVar g_cvSteamGroup;

char g_sCacheFile[PLATFORM_MAX_PATH];

public Plugin myinfo =
{
	name = "Veterans Playtime Core (Steam 与本服时长查询核心)",
	author = "Soroush Falahati, 东 (fantasylidong)",
	description = "基于 ripext 与官方 Steam Web API / l4d_stats 的玩家游戏时长查询、缓存与 Veterans_Get Native 核心服务（不含强制踢人）",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("veterans");
	CreateNative("Veterans_Get", Native_VeteransGet);
	g_fwdDataReady = new GlobalForward("Veterans_OnClientDataReady", ET_Ignore, Param_Cell);
	return APLRes_Success;
}

public any Native_VeteransGet(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);
	if (client < 1 || client > MaxClients)
	{
		return ThrowNativeError(SP_ERROR_NATIVE, "Invalid client index (%d)", client);
	}
	if (!IsClientConnected(client))
	{
		return ThrowNativeError(SP_ERROR_NATIVE, "Client %d is not connected", client);
	}

	TARGET_OPTION_INDEX option = view_as<TARGET_OPTION_INDEX>(GetNativeCell(2));
	switch (option)
	{
		case TIME_TOTAL:   return g_Player[client].totalPlaytime;
		case TIME_REAL:    return g_Player[client].realPlaytime;
		case TIME_SERVER:  return g_Player[client].serverTime;
		case TIME_2WEEK:   return g_Player[client].last2WeeksTime;
		case GOURP_MEMBER: return g_Player[client].isGroupMember;
	}
	return 0;
}

public void OnPluginStart()
{
	LoadTranslations("veterans.phrases");

	CreateConVar("sm_veterans_version", PLUGIN_VERSION, "Veterans Playtime Core Version", FCVAR_SPONLY | FCVAR_DONTRECORD);
	g_cvApiKey     = CreateConVar("l4d2_playtime_apikey", "", "Steam Web API Key（留空则仅展示 l4d_stats 本服时长，不发起外部请求）", FCVAR_PROTECTED);
	g_cvEnable     = CreateConVar("sm_veterans_enable", "1", "是否启用玩家游戏时长查询与缓存核心 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvGameId     = CreateConVar("sm_veterans_gameid", "550", "要查询时长的 Steam AppID (550 = Left 4 Dead 2)", FCVAR_NONE, true, 1.0);
	g_cvCacheTime  = CreateConVar("sm_veterans_cachetime", "14400", "本地时长缓存有效时间（秒，默认 4 小时）", FCVAR_NONE, true, 0.0);
	g_cvGroupCount = CreateConVar("sm_veterans_excludegroupmembercount", "2", "检查 sv_steamgroup 前多少个组 ID 作为本服群组成员判定（0=检查全部）", FCVAR_NONE, true, 0.0);
	g_cvAnnounce   = CreateConVar("sm_veterans_announce", "1", "玩家进服时是否公屏播报游戏时长概览 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);

	g_cvSteamGroup = FindConVar("sv_steamgroup");
	g_hAnnouncedMap = new StringMap();

	ConVar cvPort = FindConVar("hostport");
	int port = (cvPort != null) ? cvPort.IntValue : 27015;
	BuildPath(Path_SM, g_sCacheFile, sizeof(g_sCacheFile), "data/veterans_cache_%d.txt", port);

	CleanupPlaytimeCache(false);

	RegConsoleCmd("sm_time", Cmd_ShowTime, "查看自己的 Steam 总时长、真实时长与本服时长");
	RegAdminCmd("sm_timeall", Cmd_ShowAllTime, ADMFLAG_GENERIC, "查看当前服务器内所有玩家的时长统计");
	RegAdminCmd("sm_veterans_clear", Cmd_ClearCache, ADMFLAG_GENERIC, "清空本地玩家时长缓存文件");
	RegAdminCmd("sm_clear", Cmd_ClearCache, ADMFLAG_GENERIC, "清空本地玩家时长缓存文件");

	HookEvent("map_transition", Event_MapTransition, EventHookMode_Pre);
	HookEvent("finale_win", Event_MapTransition, EventHookMode_Pre);
}

public void OnAllPluginsLoaded()
{
	g_bL4DStatsAvailable = LibraryExists("l4d_stats");
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "l4d_stats"))
	{
		g_bL4DStatsAvailable = true;
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "l4d_stats"))
	{
		g_bL4DStatsAvailable = false;
	}
}

public void OnPluginEnd()
{
	delete g_hAnnouncedMap;
}

public void OnMapStart()
{
	g_bMapChanging = false;
	CleanupPlaytimeCache(false);
}

public void OnMapEnd()
{
	StopMapChangeAnnounces();
}

public Action Event_MapTransition(Event event, const char[] name, bool dontBroadcast)
{
	StopMapChangeAnnounces();
	return Plugin_Continue;
}

void StopMapChangeAnnounces()
{
	g_bMapChanging = true;
	for (int i = 1; i <= MaxClients; i++)
	{
		g_bConnectAnnounce[i] = false;
	}
}

void ResetClientData(int client)
{
	g_Player[client].totalPlaytime = 0;
	g_Player[client].realPlaytime = 0;
	g_Player[client].last2WeeksTime = 0;
	g_Player[client].serverTime = 0;
	g_Player[client].isGroupMember = 0;
	g_Player[client].steamQueried = false;
	g_Player[client].statsQueried = false;
}

void NotifyClientDataReady(int client)
{
	if (!IsValidHuman(client) || g_fwdDataReady == null)
	{
		return;
	}
	Call_StartForward(g_fwdDataReady);
	Call_PushCell(client);
	Call_Finish();
}

public void OnClientDisconnect(int client)
{
	g_bConnectAnnounce[client] = false;
	if (!IsFakeClient(client) && !g_bMapChanging && g_hAnnouncedMap != null)
	{
		char steamId[64];
		if (GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId)) && !StrEqual(steamId, "BOT", false))
		{
			g_hAnnouncedMap.Remove(steamId);
		}
	}
	ResetClientData(client);
}

bool BeginConnectAnnounce(const char[] steamId)
{
	if (StrEqual(steamId, "BOT", false) || g_hAnnouncedMap == null)
	{
		return false;
	}
	int dummy;
	if (g_hAnnouncedMap.GetValue(steamId, dummy))
	{
		return false;
	}
	g_hAnnouncedMap.SetValue(steamId, 1);
	return true;
}

public void OnClientAuthorized(int client, const char[] steamId)
{
	g_bConnectAnnounce[client] = false;
	ResetClientData(client);

	if (!g_cvEnable.BoolValue || StrEqual(steamId, "BOT", false) || IsFakeClient(client))
	{
		return;
	}

	g_bConnectAnnounce[client] = BeginConnectAnnounce(steamId);

	int accountKey = SteamIdToInt(steamId);
	if (QueryCachedData(accountKey,
		g_Player[client].totalPlaytime,
		g_Player[client].last2WeeksTime,
		g_Player[client].isGroupMember,
		g_Player[client].serverTime,
		g_Player[client].realPlaytime))
	{
		g_Player[client].steamQueried = true;
		ScheduleGroupRefresh(client);
		NotifyClientDataReady(client);
	}
	else
	{
		RequestSteamPlaytime(client);
	}
}

public void l4dstats_SuccessGetPlayerTime(int client)
{
	if (!IsValidHuman(client))
	{
		return;
	}
	if (g_bL4DStatsAvailable && GetFeatureStatus(FeatureType_Native, "l4dstats_GetClientPlayTime") == FeatureStatus_Available)
	{
		g_Player[client].serverTime = l4dstats_GetClientPlayTime(client);
		g_Player[client].statsQueried = true;
		NotifyClientDataReady(client);
	}
}

public void l4dstats_AnnounceGameTime(int client)
{
	if (!g_cvAnnounce.BoolValue || client < 1 || client > MaxClients || !g_bConnectAnnounce[client])
	{
		return;
	}
	CreateTimer(0.3, Timer_AnnounceTime, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_AnnounceTime(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client) || !IsClientInGame(client))
	{
		return Plugin_Stop;
	}
	if (g_Player[client].totalPlaytime > 0 || g_Player[client].realPlaytime > 0)
	{
		CPrintToChatAll("%t", "Veterans_PlayerTimeDetectionPlayerTotal",
			client,
			g_Player[client].totalPlaytime / 60.0,
			g_Player[client].realPlaytime / 60.0,
			g_Player[client].serverTime / 60.0);
	}
	else
	{
		CPrintToChatAll("%t", "Veterans_PlayerTimeDetectionPlayerPlaying",
			client,
			g_Player[client].serverTime / 60.0);
	}
	return Plugin_Stop;
}

bool HasConfiguredApiKey(char[] apiKey, int maxlen)
{
	g_cvApiKey.GetString(apiKey, maxlen);
	TrimString(apiKey);
	return apiKey[0] != '\0';
}

void ScheduleGroupRefresh(int client)
{
	char apiKey[96];
	if (!HasConfiguredApiKey(apiKey, sizeof(apiKey)))
	{
		return;
	}
	int userid = GetClientUserId(client);
	CreateTimer(1.0, Timer_QueryUserGroups, userid, TIMER_FLAG_NO_MAPCHANGE);
	CreateTimer(35.0, Timer_SaveClientCache, userid, TIMER_FLAG_NO_MAPCHANGE);
}

void RequestSteamPlaytime(int client)
{
	char apiKey[96];
	if (!HasConfiguredApiKey(apiKey, sizeof(apiKey)))
	{
		return;
	}

	char steamId64[65];
	if (!GetClientSteamID64Safe(client, steamId64, sizeof(steamId64)))
	{
		return;
	}

	int userid = GetClientUserId(client);
	int gameId = g_cvGameId.IntValue;

	HTTPRequest req = new HTTPRequest(STEAM_API_HOST ... ENDPOINT_OWNED_GAMES);
	req.AppendQueryParam("key", "%s", apiKey);
	req.AppendQueryParam("steamid", "%s", steamId64);
	req.AppendQueryParam("appids_filter[0]", "%d", gameId);
	req.AppendQueryParam("include_appinfo", "%d", 0);
	req.AppendQueryParam("include_played_free_games", "%d", 0);
	req.Get(HTTP_OnOwnedGames, userid);

	CreateTimer(1.0, Timer_QueryRealPlaytime, userid, TIMER_FLAG_NO_MAPCHANGE);
	CreateTimer(2.0, Timer_QueryUserGroups, userid, TIMER_FLAG_NO_MAPCHANGE);
	CreateTimer(35.0, Timer_SaveClientCache, userid, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_QueryRealPlaytime(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return Plugin_Stop;
	}

	char apiKey[96], steamId64[65];
	if (!HasConfiguredApiKey(apiKey, sizeof(apiKey)) || !GetClientSteamID64Safe(client, steamId64, sizeof(steamId64)))
	{
		return Plugin_Stop;
	}

	HTTPRequest req = new HTTPRequest(STEAM_API_HOST ... ENDPOINT_USER_STATS);
	req.AppendQueryParam("key", "%s", apiKey);
	req.AppendQueryParam("steamid", "%s", steamId64);
	req.AppendQueryParam("appid", "%d", g_cvGameId.IntValue);
	req.Get(HTTP_OnUserStats, userid);
	return Plugin_Stop;
}

public Action Timer_QueryUserGroups(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return Plugin_Stop;
	}

	char apiKey[96], steamId64[65];
	if (!HasConfiguredApiKey(apiKey, sizeof(apiKey)) || !GetClientSteamID64Safe(client, steamId64, sizeof(steamId64)))
	{
		return Plugin_Stop;
	}

	HTTPRequest req = new HTTPRequest(STEAM_API_HOST ... ENDPOINT_USER_GROUPS);
	req.AppendQueryParam("key", "%s", apiKey);
	req.AppendQueryParam("steamid", "%s", steamId64);
	req.Get(HTTP_OnUserGroups, userid);
	return Plugin_Stop;
}

public Action Timer_SaveClientCache(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return Plugin_Stop;
	}
	char steamId[64];
	if (!GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId)) || StrEqual(steamId, "BOT", false))
	{
		return Plugin_Stop;
	}
	CacheUserData(SteamIdToInt(steamId),
		g_Player[client].totalPlaytime,
		g_Player[client].last2WeeksTime,
		g_Player[client].isGroupMember,
		g_Player[client].serverTime,
		g_Player[client].realPlaytime);
	return Plugin_Stop;
}

public void HTTP_OnOwnedGames(HTTPResponse response, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return;
	}
	if (response.Status != HTTPStatus_OK || response.Data == null)
	{
		LogError("[veterans_core] GetOwnedGames failed (HTTP %d)", view_as<int>(response.Status));
		return;
	}

	JSONObject root = view_as<JSONObject>(response.Data);
	if (!root.HasKey("response") || root.IsNull("response"))
	{
		return;
	}

	JSONObject dataObj = view_as<JSONObject>(root.Get("response"));
	if (dataObj == null)
	{
		return;
	}
	if (!dataObj.Size || !dataObj.HasKey("games") || dataObj.IsNull("games"))
	{
		g_Player[client].totalPlaytime = 0;
		g_Player[client].last2WeeksTime = 0;
		g_Player[client].steamQueried = true;
		delete dataObj;
		NotifyClientDataReady(client);
		return;
	}

	JSONArray games = view_as<JSONArray>(dataObj.Get("games"));
	delete dataObj;

	if (games == null || games.Length <= 0)
	{
		delete games;
		g_Player[client].steamQueried = true;
		NotifyClientDataReady(client);
		return;
	}

	JSONObject game0 = view_as<JSONObject>(games.Get(0));
	if (game0 != null)
	{
		g_Player[client].totalPlaytime = game0.HasKey("playtime_forever") ? game0.GetInt("playtime_forever") : 0;
		g_Player[client].last2WeeksTime = game0.HasKey("playtime_2weeks") ? game0.GetInt("playtime_2weeks") : 0;
		delete game0;
	}
	delete games;

	g_Player[client].steamQueried = true;
	NotifyClientDataReady(client);
}

public void HTTP_OnUserStats(HTTPResponse response, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return;
	}
	if (response.Status != HTTPStatus_OK || response.Data == null)
	{
		if (response.Status != HTTPStatus_BadRequest && response.Status != HTTPStatus_InternalServerError)
		{
			LogError("[veterans_core] GetUserStatsForGame failed (HTTP %d)", view_as<int>(response.Status));
		}
		return;
	}

	JSONObject root = view_as<JSONObject>(response.Data);
	if (!root.HasKey("playerstats") || root.IsNull("playerstats"))
	{
		return;
	}
	JSONObject statsRoot = view_as<JSONObject>(root.Get("playerstats"));
	if (statsRoot == null)
	{
		return;
	}
	if (!statsRoot.Size || !statsRoot.HasKey("stats") || statsRoot.IsNull("stats"))
	{
		delete statsRoot;
		return;
	}

	JSONArray arr = view_as<JSONArray>(statsRoot.Get("stats"));
	delete statsRoot;
	if (arr == null)
	{
		return;
	}

	char statName[64];
	int len = arr.Length;
	for (int i = 0; i < len; i++)
	{
		JSONObject item = view_as<JSONObject>(arr.Get(i));
		if (item == null)
		{
			continue;
		}
		if (item.GetString("name", statName, sizeof(statName)) && StrEqual(statName, "Stat.TotalPlayTime.Total"))
		{
			g_Player[client].realPlaytime = item.GetInt("value") / 60;
			delete item;
			break;
		}
		delete item;
	}
	delete arr;
	NotifyClientDataReady(client);
}

public void HTTP_OnUserGroups(HTTPResponse response, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return;
	}
	if (response.Status != HTTPStatus_OK || response.Data == null)
	{
		return;
	}

	JSONObject root = view_as<JSONObject>(response.Data);
	if (!root.HasKey("response") || root.IsNull("response"))
	{
		return;
	}
	JSONObject dataObj = view_as<JSONObject>(root.Get("response"));
	if (dataObj == null)
	{
		return;
	}
	if (!dataObj.Size || !dataObj.HasKey("groups") || dataObj.IsNull("groups"))
	{
		g_Player[client].isGroupMember = 0;
		delete dataObj;
		return;
	}

	JSONArray groups = view_as<JSONArray>(dataObj.Get("groups"));
	delete dataObj;
	if (groups == null)
	{
		return;
	}

	g_Player[client].isGroupMember = 0;
	char gid[64];
	int len = groups.Length;
	for (int i = 0; i < len; i++)
	{
		JSONObject item = view_as<JSONObject>(groups.Get(i));
		if (item == null)
		{
			continue;
		}
		if (item.GetString("gid", gid, sizeof(gid)) && IsConfiguredSteamGroup(gid))
		{
			g_Player[client].isGroupMember = 1;
			delete item;
			break;
		}
		delete item;
	}
	delete groups;
	NotifyClientDataReady(client);
}

bool IsConfiguredSteamGroup(const char[] gid)
{
	if (g_cvSteamGroup == null || gid[0] == '\0')
	{
		return false;
	}
	char raw[256];
	g_cvSteamGroup.GetString(raw, sizeof(raw));
	if (raw[0] == '\0')
	{
		return false;
	}

	char parts[32][32];
	int count = ExplodeString(raw, ",", parts, sizeof(parts), sizeof(parts[]));
	int limit = g_cvGroupCount.IntValue;
	if (limit > 0 && count > limit)
	{
		count = limit;
	}
	for (int i = 0; i < count; i++)
	{
		TrimString(parts[i]);
		if (parts[i][0] != '\0' && StrEqual(parts[i], gid, false))
		{
			return true;
		}
	}
	return false;
}

public Action Cmd_ShowTime(int client, int args)
{
	if (client < 1 || client > MaxClients || !IsClientInGame(client))
	{
		return Plugin_Handled;
	}
	CPrintToChat(client, "%t", "Veterans_PlayerTimeDetectionPlayerTotal",
		client,
		g_Player[client].totalPlaytime / 60.0,
		g_Player[client].realPlaytime / 60.0,
		g_Player[client].serverTime / 60.0);
	return Plugin_Handled;
}

public Action Cmd_ShowAllTime(int client, int args)
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientConnected(i) && IsClientInGame(i) && !IsFakeClient(i))
		{
			if (client == 0)
			{
				PrintToServer("[Veterans] %N: total=%.1fh real=%.1fh server=%.1fh group=%d",
					i,
					g_Player[i].totalPlaytime / 60.0,
					g_Player[i].realPlaytime / 60.0,
					g_Player[i].serverTime / 60.0,
					g_Player[i].isGroupMember);
			}
			else
			{
				CPrintToChat(client, "%t", "Veterans_PlayerTimeDetectionPlayerTotal",
					i,
					g_Player[i].totalPlaytime / 60.0,
					g_Player[i].realPlaytime / 60.0,
					g_Player[i].serverTime / 60.0);
			}
		}
	}
	return Plugin_Handled;
}

public Action Cmd_ClearCache(int client, int args)
{
	CleanupPlaytimeCache(true);
	ReplyToCommand(client, "[Veterans] 本地玩家游戏时长缓存已清空。");
	return Plugin_Handled;
}

void CleanupPlaytimeCache(bool clearAll)
{
	KeyValues kv = new KeyValues("VeteranPlayersCache");
	kv.ImportFromFile(g_sCacheFile);
	if (!kv.GotoFirstSubKey())
	{
		delete kv;
		return;
	}

	int maxTime = g_cvCacheTime.IntValue;
	int now = GetTime();
	bool hasMore = true;
	while (hasMore)
	{
		int lastUpdate = kv.GetNum("LastUpdate", 0);
		if (clearAll || (lastUpdate + maxTime < now))
		{
			hasMore = (kv.DeleteThis() == 1);
		}
		else
		{
			hasMore = kv.GotoNextKey();
		}
	}
	kv.Rewind();
	kv.ExportToFile(g_sCacheFile);
	delete kv;
}

void CacheUserData(int steamIntId, int totalTime, int last2Weeks, int isGroup, int serverTime, int realTime)
{
	char key[32];
	IntToString(steamIntId, key, sizeof(key));

	KeyValues kv = new KeyValues("VeteranPlayersCache");
	kv.ImportFromFile(g_sCacheFile);
	kv.JumpToKey(key, true);
	kv.SetNum("LastUpdate", GetTime());
	kv.SetNum("TotalTime", totalTime);
	kv.SetNum("Last2WeeksTime", last2Weeks);
	kv.SetNum("isGroupMember", isGroup);
	kv.SetNum("ServerPlayTime", serverTime);
	kv.SetNum("realplaytime", realTime);
	kv.Rewind();
	kv.ExportToFile(g_sCacheFile);
	delete kv;
}

bool QueryCachedData(int steamIntId, int &totalTime, int &last2Weeks, int &isGroup, int &serverTime, int &realTime)
{
	char key[32];
	IntToString(steamIntId, key, sizeof(key));

	KeyValues kv = new KeyValues("VeteranPlayersCache");
	if (!kv.ImportFromFile(g_sCacheFile) || !kv.JumpToKey(key, false))
	{
		delete kv;
		return false;
	}

	int lastUpdate = kv.GetNum("LastUpdate", 0);
	if (lastUpdate + g_cvCacheTime.IntValue < GetTime())
	{
		delete kv;
		return false;
	}

	totalTime  = kv.GetNum("TotalTime", 0);
	last2Weeks = kv.GetNum("Last2WeeksTime", 0);
	isGroup    = kv.GetNum("isGroupMember", 0);
	serverTime = kv.GetNum("ServerPlayTime", 0);
	realTime   = kv.GetNum("realplaytime", 0);
	delete kv;
	return true;
}

bool IsValidHuman(int client)
{
	return client >= 1 && client <= MaxClients && IsClientConnected(client) && !IsFakeClient(client);
}

bool GetClientSteamID64Safe(int client, char[] buf, int maxlen)
{
	if (!IsValidHuman(client))
	{
		return false;
	}
	return GetClientAuthId(client, AuthId_SteamID64, buf, maxlen) && buf[0] != '\0';
}

int SteamIdToInt(const char[] steamId)
{
	char subinfo[3][16];
	if (ExplodeString(steamId, ":", subinfo, sizeof(subinfo), sizeof(subinfo[])) < 3)
	{
		return 0;
	}
	return (StringToInt(subinfo[2]) * 2) + StringToInt(subinfo[1]);
}
