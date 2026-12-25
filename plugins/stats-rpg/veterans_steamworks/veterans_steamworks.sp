#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#include <SteamWorks>
#include <veterans>

#undef REQUIRE_PLUGIN
#include <l4dstats>

#define PLUGIN_VERSION "1.5.0"
#define STEAM_OWNED_GAMES_URL "https://api.steampowered.com/IPlayerService/GetOwnedGames/v1/"
#define STEAM_USER_STATS_URL  "https://api.steampowered.com/ISteamUserStats/GetUserStatsForGame/v2/"
#define STEAM_USER_GROUPS_URL "https://api.steampowered.com/ISteamUser/GetUserGroupList/v1/"

enum struct SwVeteranData
{
	int totalPlaytime;
	int realPlaytime;
	int last2WeeksTime;
	int serverTime;
	int isGroupMember;
}

SwVeteranData g_Player[MAXPLAYERS + 1];
bool g_bConnectAnnounce[MAXPLAYERS + 1];
bool g_bMapChanging = false;
bool g_bL4DStatsAvailable = false;

StringMap g_hAnnouncedMap = null;
GlobalForward g_fwdDataReady = null;

ConVar g_cvEnable;
ConVar g_cvApiKey;
ConVar g_cvProxyUrl;
ConVar g_cvGameId;
ConVar g_cvTimeout;
ConVar g_cvCacheTime;
ConVar g_cvGroupId;
ConVar g_cvGroupCount;
ConVar g_cvAnnounce;
ConVar g_cvSteamGroup;

char g_sCacheFile[PLATFORM_MAX_PATH];

public Plugin myinfo =
{
	name = "Veterans SteamWorks Edition (免 ripext 的 SteamWorks 时长查询核心)",
	author = "Soroush Falahati, 东 (fantasylidong)",
	description = "基于 SteamWorks HTTP 扩展的玩家游戏时长查询核心，支持直连官方 Steam Web API 或自定义代理端点并提供 Veterans_Get Native",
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

	CreateConVar("sm_veterans_sw_version", PLUGIN_VERSION, "Veterans SteamWorks Edition Version", FCVAR_SPONLY | FCVAR_DONTRECORD);
	g_cvApiKey     = CreateConVar("l4d2_playtime_apikey", "", "Steam Web API Key（配置后直连官方 api.steampowered.com 查询）", FCVAR_PROTECTED);
	g_cvProxyUrl   = CreateConVar("sm_veterans_url", "", "可选自建时长查询代理 URL（仅在未填 API Key 时作为备选，默认为空不请求）", FCVAR_PROTECTED);
	g_cvEnable     = CreateConVar("sm_veterans_enable", "1", "是否启用 SteamWorks 玩家游戏时长查询核心 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvGameId     = CreateConVar("sm_veterans_gameid", "550", "要查询的 Steam 游戏 AppID (550 = L4D2)", FCVAR_NONE, true, 1.0);
	g_cvTimeout    = CreateConVar("sm_veterans_timeout", "10", "SteamWorks HTTP 请求超时时间（秒）", FCVAR_NONE, true, 2.0, true, 120.0);
	g_cvCacheTime  = CreateConVar("sm_veterans_cachetime", "14400", "本地时长缓存有效时间（秒，默认 4 小时）", FCVAR_NONE, true, 0.0);
	g_cvGroupId    = CreateConVar("sm_veterans_groupid", "", "本服豁免 Steam 群组 ID（留空则自动读取 sv_steamgroup）");
	g_cvGroupCount = CreateConVar("sm_veterans_excludegroupmembercount", "2", "读取 sv_steamgroup 时检查前几个组 ID（0=全部）", FCVAR_NONE, true, 0.0);
	g_cvAnnounce   = CreateConVar("sm_veterans_announce", "1", "玩家进服时是否公屏播报游戏时长概览 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);

	g_cvSteamGroup = FindConVar("sv_steamgroup");
	g_hAnnouncedMap = new StringMap();

	ConVar cvPort = FindConVar("hostport");
	int port = (cvPort != null) ? cvPort.IntValue : 27015;
	BuildPath(Path_SM, g_sCacheFile, sizeof(g_sCacheFile), "data/veterans_cache_%d.txt", port);

	CleanupPlaytimeCache(false);

	RegConsoleCmd("sm_time", Cmd_ShowTime, "查看自己的 Steam 总时长、真实时长与本服时长");
	RegAdminCmd("sm_timeall", Cmd_ShowAllTime, ADMFLAG_GENERIC, "查看当前服务器所有玩家时长");
	RegAdminCmd("sm_veterans_clear", Cmd_ClearCache, ADMFLAG_GENERIC, "清空本地玩家时长缓存");
	RegAdminCmd("sm_clear", Cmd_ClearCache, ADMFLAG_GENERIC, "清空本地玩家时长缓存");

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

public void OnClientAuthorized(int client, const char[] steamId)
{
	g_bConnectAnnounce[client] = false;
	ResetClientData(client);

	if (!g_cvEnable.BoolValue || StrEqual(steamId, "BOT", false) || IsFakeClient(client))
	{
		return;
	}

	if (g_hAnnouncedMap != null)
	{
		int dummy;
		if (!g_hAnnouncedMap.GetValue(steamId, dummy))
		{
			g_hAnnouncedMap.SetValue(steamId, 1);
			g_bConnectAnnounce[client] = true;
		}
	}

	int accountKey = SteamIdToInt(steamId);
	if (QueryCachedData(accountKey,
		g_Player[client].totalPlaytime,
		g_Player[client].last2WeeksTime,
		g_Player[client].isGroupMember,
		g_Player[client].serverTime,
		g_Player[client].realPlaytime))
	{
		NotifyClientDataReady(client);
	}
	else
	{
		DispatchHttpQueries(client, steamId);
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

void DispatchHttpQueries(int client, const char[] steamId2)
{
	char apiKey[96];
	g_cvApiKey.GetString(apiKey, sizeof(apiKey));
	TrimString(apiKey);

	int userid = GetClientUserId(client);
	int timeout = g_cvTimeout.IntValue;

	if (apiKey[0] != '\0')
	{
		char steamId64[65];
		if (!GetClientAuthId(client, AuthId_SteamID64, steamId64, sizeof(steamId64)) || steamId64[0] == '\0')
		{
			return;
		}
		char gameIdStr[16];
		g_cvGameId.GetString(gameIdStr, sizeof(gameIdStr));

		Handle reqOwned = SteamWorks_CreateHTTPRequest(k_EHTTPMethodGET, STEAM_OWNED_GAMES_URL);
		if (reqOwned != null)
		{
			SteamWorks_SetHTTPRequestNetworkActivityTimeout(reqOwned, timeout);
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqOwned, "key", apiKey);
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqOwned, "steamid", steamId64);
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqOwned, "appids_filter[0]", gameIdStr);
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqOwned, "include_appinfo", "0");
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqOwned, "include_played_free_games", "0");
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqOwned, "format", "json");
			SteamWorks_SetHTTPCallbacks(reqOwned, SW_OnOwnedGames);
			SteamWorks_SetHTTPRequestContextValue(reqOwned, userid);
			SteamWorks_SendHTTPRequest(reqOwned);
		}

		CreateTimer(1.0, Timer_SwQueryStats, userid, TIMER_FLAG_NO_MAPCHANGE);
		CreateTimer(2.0, Timer_SwQueryGroups, userid, TIMER_FLAG_NO_MAPCHANGE);
		CreateTimer(25.0, Timer_SaveClientCache, userid, TIMER_FLAG_NO_MAPCHANGE);
		return;
	}

	char proxyUrl[256];
	g_cvProxyUrl.GetString(proxyUrl, sizeof(proxyUrl));
	TrimString(proxyUrl);
	if (proxyUrl[0] == '\0')
	{
		return;
	}

	char gameIdStr[16];
	g_cvGameId.GetString(gameIdStr, sizeof(gameIdStr));

	Handle reqProxy = SteamWorks_CreateHTTPRequest(k_EHTTPMethodGET, proxyUrl);
	if (reqProxy != null)
	{
		SteamWorks_SetHTTPRequestNetworkActivityTimeout(reqProxy, timeout);
		SteamWorks_SetHTTPRequestGetOrPostParameter(reqProxy, "gameId", gameIdStr);
		SteamWorks_SetHTTPRequestGetOrPostParameter(reqProxy, "steamId", steamId2);

		char groupBuf[64];
		GetPrimaryGroupString(groupBuf, sizeof(groupBuf));
		if (groupBuf[0] != '\0')
		{
			SteamWorks_SetHTTPRequestGetOrPostParameter(reqProxy, "groupId", groupBuf);
		}

		SteamWorks_SetHTTPCallbacks(reqProxy, SW_OnCustomProxy);
		SteamWorks_SetHTTPRequestContextValue(reqProxy, SteamIdToInt(steamId2), userid);
		SteamWorks_SendHTTPRequest(reqProxy);
	}
}

public Action Timer_SwQueryStats(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return Plugin_Stop;
	}
	char apiKey[96], steamId64[65], gameIdStr[16];
	g_cvApiKey.GetString(apiKey, sizeof(apiKey));
	TrimString(apiKey);
	g_cvGameId.GetString(gameIdStr, sizeof(gameIdStr));
	if (apiKey[0] == '\0' || !GetClientAuthId(client, AuthId_SteamID64, steamId64, sizeof(steamId64)))
	{
		return Plugin_Stop;
	}

	Handle req = SteamWorks_CreateHTTPRequest(k_EHTTPMethodGET, STEAM_USER_STATS_URL);
	if (req != null)
	{
		SteamWorks_SetHTTPRequestNetworkActivityTimeout(req, g_cvTimeout.IntValue);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "key", apiKey);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "steamid", steamId64);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "appid", gameIdStr);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "format", "json");
		SteamWorks_SetHTTPCallbacks(req, SW_OnUserStats);
		SteamWorks_SetHTTPRequestContextValue(req, userid);
		SteamWorks_SendHTTPRequest(req);
	}
	return Plugin_Stop;
}

public Action Timer_SwQueryGroups(Handle timer, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return Plugin_Stop;
	}
	char apiKey[96], steamId64[65];
	g_cvApiKey.GetString(apiKey, sizeof(apiKey));
	TrimString(apiKey);
	if (apiKey[0] == '\0' || !GetClientAuthId(client, AuthId_SteamID64, steamId64, sizeof(steamId64)))
	{
		return Plugin_Stop;
	}

	Handle req = SteamWorks_CreateHTTPRequest(k_EHTTPMethodGET, STEAM_USER_GROUPS_URL);
	if (req != null)
	{
		SteamWorks_SetHTTPRequestNetworkActivityTimeout(req, g_cvTimeout.IntValue);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "key", apiKey);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "steamid", steamId64);
		SteamWorks_SetHTTPRequestGetOrPostParameter(req, "format", "json");
		SteamWorks_SetHTTPCallbacks(req, SW_OnUserGroups);
		SteamWorks_SetHTTPRequestContextValue(req, userid);
		SteamWorks_SendHTTPRequest(req);
	}
	return Plugin_Stop;
}

static int ExtractJsonIntAfterKey(const char[] json, const char[] keyToken, int startOffset = 0)
{
	int idx = StrContains(json[startOffset], keyToken, false);
	if (idx == -1)
	{
		return 0;
	}
	int pos = startOffset + idx + strlen(keyToken);
	while (json[pos] != '\0' && (json[pos] == ' ' || json[pos] == '\t' || json[pos] == ':' || json[pos] == '"'))
	{
		pos++;
	}
	return StringToInt(json[pos]);
}

public int SW_OnOwnedGames(Handle request, bool failure, bool requestSuccessful, EHTTPStatusCode statusCode, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client) || failure || !requestSuccessful || statusCode != k_EHTTPStatusCode200OK)
	{
		delete request;
		return 0;
	}

	int bodySize = 0;
	if (SteamWorks_GetHTTPResponseBodySize(request, bodySize) && bodySize > 0 && bodySize < 65536)
	{
		char[] body = new char[bodySize + 1];
		if (SteamWorks_GetHTTPResponseBodyData(request, body, bodySize))
		{
			body[bodySize] = '\0';
			g_Player[client].totalPlaytime  = ExtractJsonIntAfterKey(body, "\"playtime_forever\"");
			g_Player[client].last2WeeksTime = ExtractJsonIntAfterKey(body, "\"playtime_2weeks\"");
			NotifyClientDataReady(client);
		}
	}
	delete request;
	return 0;
}

public int SW_OnUserStats(Handle request, bool failure, bool requestSuccessful, EHTTPStatusCode statusCode, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client) || failure || !requestSuccessful || statusCode != k_EHTTPStatusCode200OK)
	{
		delete request;
		return 0;
	}

	int bodySize = 0;
	if (SteamWorks_GetHTTPResponseBodySize(request, bodySize) && bodySize > 0 && bodySize < 262144)
	{
		char[] body = new char[bodySize + 1];
		if (SteamWorks_GetHTTPResponseBodyData(request, body, bodySize))
		{
			body[bodySize] = '\0';
			int statIdx = StrContains(body, "\"Stat.TotalPlayTime.Total\"", false);
			if (statIdx != -1)
			{
				int seconds = ExtractJsonIntAfterKey(body, "\"value\"", statIdx);
				if (seconds > 0)
				{
					g_Player[client].realPlaytime = seconds / 60;
					NotifyClientDataReady(client);
				}
			}
		}
	}
	delete request;
	return 0;
}

public int SW_OnUserGroups(Handle request, bool failure, bool requestSuccessful, EHTTPStatusCode statusCode, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client) || failure || !requestSuccessful || statusCode != k_EHTTPStatusCode200OK)
	{
		delete request;
		return 0;
	}

	int bodySize = 0;
	if (SteamWorks_GetHTTPResponseBodySize(request, bodySize) && bodySize > 0 && bodySize < 65536)
	{
		char[] body = new char[bodySize + 1];
		if (SteamWorks_GetHTTPResponseBodyData(request, body, bodySize))
		{
			body[bodySize] = '\0';
			g_Player[client].isGroupMember = CheckJsonContainsConfiguredGroup(body) ? 1 : 0;
			NotifyClientDataReady(client);
		}
	}
	delete request;
	return 0;
}

public int SW_OnCustomProxy(Handle request, bool failure, bool requestSuccessful, EHTTPStatusCode statusCode, any steamIntId, any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client) || failure || !requestSuccessful || statusCode != k_EHTTPStatusCode200OK)
	{
		delete request;
		return 0;
	}

	int bodySize = 0;
	if (SteamWorks_GetHTTPResponseBodySize(request, bodySize) && bodySize > 6 && bodySize < 4096)
	{
		char[] body = new char[bodySize + 1];
		if (SteamWorks_GetHTTPResponseBodyData(request, body, bodySize))
		{
			body[bodySize] = '\0';
			if (StrContains(body, "|") >= 0 && StrContains(body, "|0|0|0|") == -1)
			{
				char parts[5][16];
				if (ExplodeString(body, "|", parts, sizeof(parts), sizeof(parts[])) >= 4)
				{
					g_Player[client].totalPlaytime  = StringToInt(parts[1]);
					g_Player[client].last2WeeksTime = StringToInt(parts[2]);
					g_Player[client].isGroupMember  = StringToInt(parts[3]);
					CacheUserData(view_as<int>(steamIntId),
						g_Player[client].totalPlaytime,
						g_Player[client].last2WeeksTime,
						g_Player[client].isGroupMember,
						g_Player[client].serverTime,
						g_Player[client].realPlaytime);
					NotifyClientDataReady(client);
				}
			}
		}
	}
	delete request;
	return 0;
}

void GetPrimaryGroupString(char[] out, int maxlen)
{
	g_cvGroupId.GetString(out, maxlen);
	TrimString(out);
	if (out[0] == '\0' && g_cvSteamGroup != null)
	{
		g_cvSteamGroup.GetString(out, maxlen);
		TrimString(out);
	}
}

bool CheckJsonContainsConfiguredGroup(const char[] jsonBody)
{
	char raw[256];
	GetPrimaryGroupString(raw, sizeof(raw));
	if (raw[0] == '\0')
	{
		return false;
	}

	char groups[32][32];
	int count = ExplodeString(raw, ",", groups, sizeof(groups), sizeof(groups[]));
	int limit = g_cvGroupCount.IntValue;
	if (limit > 0 && count > limit)
	{
		count = limit;
	}

	char token[48];
	for (int i = 0; i < count; i++)
	{
		TrimString(groups[i]);
		if (groups[i][0] == '\0')
		{
			continue;
		}
		FormatEx(token, sizeof(token), "\"%s\"", groups[i]);
		if (StrContains(jsonBody, token, false) != -1)
		{
			return true;
		}
	}
	return false;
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
				PrintToServer("[Veterans-SW] %N: total=%.1fh real=%.1fh server=%.1fh group=%d",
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
	ReplyToCommand(client, "[Veterans-SW] 本地玩家游戏时长缓存已清空。");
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

int SteamIdToInt(const char[] steamId)
{
	char subinfo[3][16];
	if (ExplodeString(steamId, ":", subinfo, sizeof(subinfo), sizeof(subinfo[])) < 3)
	{
		return 0;
	}
	return (StringToInt(subinfo[2]) * 2) + StringToInt(subinfo[1]);
}
