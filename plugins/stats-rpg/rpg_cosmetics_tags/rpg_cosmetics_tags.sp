#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <clientprefs>
#include <colors>
#include <anne_db>

#undef REQUIRE_PLUGIN
#include <l4dstats>
#include <rpg>
#include <hextags>
#include <l4d_hats>

#define PLUGIN_VERSION "1.0.0"
#define DB_CONF_RPG "rpg"

ConVar g_cvEnable;
ConVar g_cvMinScore;
ConVar g_cvMaxBytes;
ConVar g_cvSyncDb;
ConVar g_cvTagColor;
ConVar g_cvNameColor;
ConVar g_cvChatColor;

Handle g_hTagCookie = null;
Database g_hDb = null;
int g_iDbConnectGen = 0;
bool g_bDbConnecting = false;

bool g_bStatsAvailable = false;
bool g_bRpgAvailable = false;
bool g_bHexTagsAvailable = false;
bool g_bHatsAvailable = false;

char g_sClientCustomTag[MAXPLAYERS + 1][MAXLENGTH_NAME];
bool g_bClientTagLoaded[MAXPLAYERS + 1];

public Plugin myinfo =
{
	name = "RPG Cosmetics & Custom Tags Bridge (自定义称号与外观桥接模块)",
	author = "东 (fantasylidong)",
	description = "独立解耦的 !setch / !unsetch / !applytags 自定义称号与帽子外观快捷桥接插件",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("rpg_cosmetics_tags");
	return APLRes_Success;
}

public void OnPluginStart()
{
	CreateConVar("rpg_cosmetics_tags_version", PLUGIN_VERSION, "RPG Cosmetics & Custom Tags Version", FCVAR_SPONLY | FCVAR_REPLICATED | FCVAR_DONTRECORD);

	g_cvEnable    = CreateConVar("rpg_tags_enable", "1", "是否启用自定义称号与外观桥接指令 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvMinScore  = CreateConVar("rpg_tags_min_score", "500000", "设置自定义称号所需的 l4d_stats 最低总积分 (0=无积分门槛；未加载 l4d_stats 时自动免门槛)", FCVAR_NONE, true, 0.0);
	g_cvMaxBytes  = CreateConVar("rpg_tags_max_bytes", "24", "自定义称号最大 UTF-8 字节长度", FCVAR_NONE, true, 4.0, true, 64.0);
	g_cvSyncDb    = CreateConVar("rpg_tags_sync_db", "1", "若 databases.cfg 配置了 rpg 库，是否同步读写 RPG.CHATTAG 列 (0=仅本地 clientprefs, 1=双向同步)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvTagColor  = CreateConVar("rpg_tags_tag_color", "{green}", "自定义聊天称号前缀颜色标签");
	g_cvNameColor = CreateConVar("rpg_tags_name_color", "{lightgreen}", "佩戴自定义称号时的玩家名称颜色标签");
	g_cvChatColor = CreateConVar("rpg_tags_chat_color", "{teamcolor}", "佩戴自定义称号时的聊天正文颜色标签");

	g_hTagCookie = RegClientCookie("anne_custom_chattag", "Custom Chat & Scoreboard Tag", CookieAccess_Private);

	RegConsoleCmd("sm_setch", Cmd_SetCustomTag, "设置自定义聊天与计分板称号: !setch <称号>");
	RegConsoleCmd("sm_unsetch", Cmd_UnsetCustomTag, "清除已设置的自定义称号");
	RegConsoleCmd("sm_applytags", Cmd_ApplyCustomTag, "重新佩戴已保存的自定义称号");
	RegConsoleCmd("sm_cosmetics", Cmd_CosmeticsMenu, "打开称号与装饰帽子综合快捷菜单");
	RegConsoleCmd("sm_waiguan", Cmd_CosmeticsMenu, "打开称号与装饰帽子综合快捷菜单");
}

public void OnAllPluginsLoaded()
{
	RefreshLibraryFlags();
}

public void OnLibraryAdded(const char[] name)
{
	RefreshLibraryFlags();
	if (StrEqual(name, "hextags"))
	{
		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsValidHuman(i) && g_sClientCustomTag[i][0] != '\0')
			{
				ApplyTagToHexTags(i, g_sClientCustomTag[i], false);
			}
		}
	}
}

public void OnLibraryRemoved(const char[] name)
{
	RefreshLibraryFlags();
}

void RefreshLibraryFlags()
{
	g_bStatsAvailable   = LibraryExists("l4d_stats");
	g_bRpgAvailable     = LibraryExists("rpg");
	g_bHexTagsAvailable = LibraryExists("hextags");
	g_bHatsAvailable    = LibraryExists("l4d_hats");
}

public void OnConfigsExecuted()
{
	if (g_cvSyncDb.BoolValue && SQL_CheckConfig(DB_CONF_RPG))
	{
		EnsureDbConnected();
	}
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidHuman(i))
		{
			LoadClientTagState(i);
		}
	}
}

public void OnPluginEnd()
{
	DisconnectDb();
}

void DisconnectDb()
{
	g_iDbConnectGen++;
	g_bDbConnecting = false;
	if (g_hDb != null)
	{
		delete g_hDb;
		g_hDb = null;
	}
}

bool IsConnectionLostError(const char[] error)
{
	return StrContains(error, "Lost connection", false) != -1
		|| StrContains(error, "server has gone away", false) != -1
		|| StrContains(error, "communication packets", false) != -1;
}

void EnsureDbConnected()
{
	if (!g_cvSyncDb.BoolValue || g_hDb != null || g_bDbConnecting || !SQL_CheckConfig(DB_CONF_RPG))
	{
		return;
	}
	g_bDbConnecting = true;
	int gen = ++g_iDbConnectGen;
	AnneDB_ConnectCompat(SQL_OnDbConnected, DB_CONF_RPG, gen, AnneDBLane_Shared);
}

public void SQL_OnDbConnected(Database db, const char[] error, any data)
{
	int gen = view_as<int>(data);
	if (gen != g_iDbConnectGen)
	{
		if (db != null)
		{
			delete db;
		}
		return;
	}
	g_bDbConnecting = false;
	if (db == null)
	{
		LogError("[rpg_cosmetics_tags] Database connect failed: %s", error);
		return;
	}
	if (g_hDb != null)
	{
		delete g_hDb;
	}
	g_hDb = db;
	AnneDB_SetCharsetIfOwned(g_hDb, "utf8mb4");

	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidHuman(i))
		{
			QueryClientTagFromDb(i);
		}
	}
}

public void OnClientConnected(int client)
{
	g_sClientCustomTag[client][0] = '\0';
	g_bClientTagLoaded[client] = false;
}

public void OnClientDisconnect(int client)
{
	g_sClientCustomTag[client][0] = '\0';
	g_bClientTagLoaded[client] = false;
}

public void OnClientCookiesCached(int client)
{
	if (!IsValidHuman(client))
	{
		return;
	}
	LoadClientTagState(client);
}

public void OnClientPostAdminCheck(int client)
{
	if (!IsValidHuman(client))
	{
		return;
	}
	LoadClientTagState(client);
}

void LoadClientTagState(int client)
{
	if (AreClientCookiesCached(client))
	{
		char cookieTag[MAXLENGTH_NAME];
		GetClientCookie(client, g_hTagCookie, cookieTag, sizeof(cookieTag));
		TrimString(cookieTag);
		if (cookieTag[0] != '\0' && g_sClientCustomTag[client][0] == '\0')
		{
			strcopy(g_sClientCustomTag[client], sizeof(g_sClientCustomTag[]), cookieTag);
		}
		g_bClientTagLoaded[client] = true;
	}

	if (g_cvSyncDb.BoolValue && g_hDb != null)
	{
		QueryClientTagFromDb(client);
	}
	else if (g_sClientCustomTag[client][0] != '\0')
	{
		ApplyTagToHexTags(client, g_sClientCustomTag[client], false);
	}
}

void QueryClientTagFromDb(int client)
{
	if (g_hDb == null || !IsValidHuman(client))
	{
		return;
	}
	char steamId[64];
	if (!GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId)) || StrEqual(steamId, "BOT", false))
	{
		return;
	}
	char escSteam[129];
	g_hDb.Escape(steamId, escSteam, sizeof(escSteam));

	char query[256];
	FormatEx(query, sizeof(query), "SELECT CHATTAG FROM `RPG` WHERE steamid = '%s' LIMIT 1", escSteam);
	g_hDb.Query(SQL_OnTagLoaded, query, GetClientUserId(client));
}

public void SQL_OnTagLoaded(Database db, DBResultSet results, const char[] error, any userid)
{
	if (results == null)
	{
		LogError("[rpg_cosmetics_tags] Query CHATTAG failed: %s", error);
		if (IsConnectionLostError(error) && db == g_hDb)
		{
			DisconnectDb();
			EnsureDbConnected();
		}
		return;
	}
	int client = GetClientOfUserId(view_as<int>(userid));
	if (!IsValidHuman(client))
	{
		return;
	}
	if (results.FetchRow() && !results.IsFieldNull(0))
	{
		char dbTag[MAXLENGTH_NAME];
		results.FetchString(0, dbTag, sizeof(dbTag));
		TrimString(dbTag);
		if (dbTag[0] != '\0')
		{
			strcopy(g_sClientCustomTag[client], sizeof(g_sClientCustomTag[]), dbTag);
			if (AreClientCookiesCached(client))
			{
				SetClientCookie(client, g_hTagCookie, dbTag);
			}
		}
	}
	g_bClientTagLoaded[client] = true;
	if (g_sClientCustomTag[client][0] != '\0')
	{
		ApplyTagToHexTags(client, g_sClientCustomTag[client], false);
	}
}

void PersistCustomTag(int client, const char[] tagValue)
{
	if (AreClientCookiesCached(client))
	{
		SetClientCookie(client, g_hTagCookie, tagValue);
	}

	if (!g_cvSyncDb.BoolValue)
	{
		return;
	}
	if (g_hDb == null)
	{
		EnsureDbConnected();
		return;
	}

	char steamId[64];
	if (!GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId)) || StrEqual(steamId, "BOT", false))
	{
		return;
	}

	char escSteam[129];
	char escTag[MAXLENGTH_NAME * 2 + 1];
	g_hDb.Escape(steamId, escSteam, sizeof(escSteam));
	g_hDb.Escape(tagValue, escTag, sizeof(escTag));

	char query[512];
	FormatEx(query, sizeof(query),
		"INSERT INTO `RPG` (`steamid`, `CHATTAG`) VALUES ('%s', '%s') ON DUPLICATE KEY UPDATE `CHATTAG` = VALUES(`CHATTAG`)",
		escSteam, escTag);
	g_hDb.Query(SQL_OnTagSaved, query);
}

public void SQL_OnTagSaved(Database db, DBResultSet results, const char[] error, any data)
{
	if (results == null)
	{
		LogError("[rpg_cosmetics_tags] Save CHATTAG failed: %s", error);
		if (IsConnectionLostError(error) && db == g_hDb)
		{
			DisconnectDb();
			EnsureDbConnected();
		}
	}
}

public void HexTags_OnTagsUpdated(int client)
{
	if (!g_cvEnable.BoolValue || client < 1 || client > MaxClients || g_sClientCustomTag[client][0] == '\0')
	{
		return;
	}
	RequestFrame(Frame_ReapplyTag, GetClientUserId(client));
}

public void Frame_ReapplyTag(any userid)
{
	int client = GetClientOfUserId(view_as<int>(userid));
	if (IsValidHuman(client) && g_sClientCustomTag[client][0] != '\0')
	{
		ApplyTagToHexTags(client, g_sClientCustomTag[client], false);
	}
}

bool IsValidHuman(int client)
{
	return client >= 1 && client <= MaxClients && IsClientConnected(client) && IsClientInGame(client) && !IsFakeClient(client);
}

bool CheckScoreRequirement(int client)
{
	int minScore = g_cvMinScore.IntValue;
	if (minScore <= 0 || !g_bStatsAvailable || CheckCommandAccess(client, "sm_setch_bypass", ADMFLAG_SLAY))
	{
		return true;
	}
	if (GetFeatureStatus(FeatureType_Native, "l4dstats_IsClientScoreReady") == FeatureStatus_Available
		&& l4dstats_IsClientScoreReady(client) == 0)
	{
		CPrintToChat(client, "{olive}[称号]{default} 您的积分数据仍在加载中，请稍后再试。");
		return false;
	}
	if (GetFeatureStatus(FeatureType_Native, "l4dstats_GetClientScore") == FeatureStatus_Available)
	{
		int curScore = l4dstats_GetClientScore(client);
		if (curScore < minScore)
		{
			CPrintToChat(client, "{olive}[称号]{default} 设置自定义称号需要至少 {green}%d{default} 积分（当前：{red}%d{default}）。", minScore, curScore);
			return false;
		}
	}
	return true;
}

static void StripSingleOuterQuotes(char[] text, int maxlen)
{
	TrimString(text);
	int len = strlen(text);
	if (len >= 2)
	{
		if ((text[0] == '"' && text[len - 1] == '"') || (text[0] == '\'' && text[len - 1] == '\''))
		{
			char inner[MAXLENGTH_NAME];
			text[len - 1] = '\0';
			strcopy(inner, sizeof(inner), text[1]);
			strcopy(text, maxlen, inner);
			TrimString(text);
		}
	}
}

static bool HasControlChars(const char[] text)
{
	for (int i = 0; text[i] != '\0'; i++)
	{
		int c = text[i] & 0xFF;
		if (c < 0x20 || c == 0x7F)
		{
			return true;
		}
	}
	return false;
}

static void CopyUtf8Safe(char[] dest, int maxlen, const char[] src)
{
	if (maxlen <= 0)
	{
		return;
	}
	strcopy(dest, maxlen, src);
	int len = strlen(dest);
	if (len == 0 || strlen(src) < maxlen)
	{
		return;
	}
	int i = len - 1;
	while (i > 0 && ((dest[i] & 0xC0) == 0x80))
	{
		i--;
	}
	int lead = dest[i] & 0xFF;
	int charBytes = 1;
	if ((lead & 0x80) == 0x00)
	{
		charBytes = 1;
	}
	else if ((lead & 0xE0) == 0xC0)
	{
		charBytes = 2;
	}
	else if ((lead & 0xF0) == 0xE0)
	{
		charBytes = 3;
	}
	else if ((lead & 0xF8) == 0xF0)
	{
		charBytes = 4;
	}
	else
	{
		dest[i] = '\0';
		return;
	}
	if (i + charBytes > len)
	{
		dest[i] = '\0';
	}
}

bool ApplyTagToHexTags(int client, const char[] tagText, bool notifyMissing)
{
	if (!g_bHexTagsAvailable || GetFeatureStatus(FeatureType_Native, "HexTags_SetClientTag") != FeatureStatus_Available)
	{
		if (notifyMissing)
		{
			CPrintToChat(client, "{olive}[称号]{default} 称号已保存为 {green}<%s>{default}（当前服务器未加载 HexTags / HexTags Lite）。", tagText);
		}
		return false;
	}

	char safeScore[30];
	CopyUtf8Safe(safeScore, sizeof(safeScore), tagText);

	char scoreTag[32];
	FormatEx(scoreTag, sizeof(scoreTag), "<%s>", safeScore);
	HexTags_SetClientTag(client, ScoreTag, scoreTag);

	char tagColor[32], nameColor[32], chatColor[32];
	g_cvTagColor.GetString(tagColor, sizeof(tagColor));
	g_cvNameColor.GetString(nameColor, sizeof(nameColor));
	g_cvChatColor.GetString(chatColor, sizeof(chatColor));

	char chatTag[MAXLENGTH_NAME];
	FormatEx(chatTag, sizeof(chatTag), "%s<%s>", tagColor, tagText);
	HexTags_SetClientTag(client, ChatTag, chatTag);
	HexTags_SetClientTag(client, ChatColor, chatColor);
	HexTags_SetClientTag(client, NameColor, nameColor);
	return true;
}

public Action Cmd_SetCustomTag(int client, int args)
{
	if (!IsValidHuman(client))
	{
		return Plugin_Handled;
	}
	if (!g_cvEnable.BoolValue)
	{
		CPrintToChat(client, "{olive}[称号]{default} 当前服务器未开启自定义称号功能。");
		return Plugin_Handled;
	}
	if (!CheckScoreRequirement(client))
	{
		return Plugin_Handled;
	}

	char rawTag[MAXLENGTH_NAME];
	GetCmdArgString(rawTag, sizeof(rawTag));
	StripSingleOuterQuotes(rawTag, sizeof(rawTag));
	if (rawTag[0] == '\0')
	{
		CPrintToChat(client, "{olive}[称号]{default} 用法：{lightgreen}!setch \"你想要的称号\"{default}");
		return Plugin_Handled;
	}
	if (HasControlChars(rawTag))
	{
		CPrintToChat(client, "{olive}[称号]{default} 称号包含非法控制字符，请重新输入。");
		return Plugin_Handled;
	}

	int maxBytes = g_cvMaxBytes.IntValue;
	if (strlen(rawTag) > maxBytes)
	{
		CPrintToChat(client, "{olive}[称号]{default} 称号过长（上限 %d 字节，约 %d 个汉字）。", maxBytes, maxBytes / 3);
		return Plugin_Handled;
	}

	strcopy(g_sClientCustomTag[client], sizeof(g_sClientCustomTag[]), rawTag);
	PersistCustomTag(client, rawTag);
	if (ApplyTagToHexTags(client, rawTag, true))
	{
		CPrintToChat(client, "{olive}[称号]{default} 已成功设置并佩戴自定义称号：{green}<%s>{default}", rawTag);
	}
	return Plugin_Handled;
}

public Action Cmd_UnsetCustomTag(int client, int args)
{
	if (!IsValidHuman(client))
	{
		return Plugin_Handled;
	}
	if (!g_cvEnable.BoolValue)
	{
		return Plugin_Handled;
	}

	g_sClientCustomTag[client][0] = '\0';
	PersistCustomTag(client, "");

	if (g_bHexTagsAvailable && GetFeatureStatus(FeatureType_Native, "HexTags_ResetClientTag") == FeatureStatus_Available)
	{
		HexTags_ResetClientTag(client);
	}
	CPrintToChat(client, "{olive}[称号]{default} 已清除自定义称号并恢复默认段位/权限称号。");
	return Plugin_Handled;
}

public Action Cmd_ApplyCustomTag(int client, int args)
{
	if (!IsValidHuman(client))
	{
		return Plugin_Handled;
	}
	if (!g_cvEnable.BoolValue)
	{
		return Plugin_Handled;
	}
	if (g_sClientCustomTag[client][0] == '\0')
	{
		CPrintToChat(client, "{olive}[称号]{default} 你尚未设置自定义称号，请先输入 {lightgreen}!setch \"称号名\"{default}。");
		return Plugin_Handled;
	}
	if (ApplyTagToHexTags(client, g_sClientCustomTag[client], true))
	{
		CPrintToChat(client, "{olive}[称号]{default} 已佩戴自定义称号：{green}<%s>{default}", g_sClientCustomTag[client]);
	}
	return Plugin_Handled;
}

public Action Cmd_CosmeticsMenu(int client, int args)
{
	if (!IsValidHuman(client))
	{
		return Plugin_Handled;
	}

	Menu menu = new Menu(MenuHandler_Cosmetics);
	if (g_sClientCustomTag[client][0] != '\0')
	{
		menu.SetTitle("外观与称号中心\n当前自定义称号：<%s>\n————————————", g_sClientCustomTag[client]);
	}
	else
	{
		menu.SetTitle("外观与称号中心\n当前自定义称号：(未设置)\n————————————");
	}

	menu.AddItem("apply", "佩戴我的自定义称号 (!applytags)");
	menu.AddItem("unset", "清除自定义称号并恢复默认 (!unsetch)");
	menu.AddItem("help", "查看如何设置自定义称号 (!setch)");

	if (g_bHexTagsAvailable)
	{
		menu.AddItem("tagslist", "打开预设称号列表 (!ch / !tagslist)");
		menu.AddItem("toggletags", "切换称号显示开关 (!toggletags)");
	}
	if (g_bHatsAvailable)
	{
		menu.AddItem("hats", "打开装饰帽子菜单 (!hats)");
	}
	if (g_bRpgAvailable)
	{
		menu.AddItem("rpg", "打开 RPG 商店与轮廓/皮肤菜单 (!buy)");
	}

	menu.Display(client, 20);
	return Plugin_Handled;
}

public int MenuHandler_Cosmetics(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		char key[24];
		menu.GetItem(item, key, sizeof(key));
		if (StrEqual(key, "apply"))
		{
			Cmd_ApplyCustomTag(client, 0);
		}
		else if (StrEqual(key, "unset"))
		{
			Cmd_UnsetCustomTag(client, 0);
		}
		else if (StrEqual(key, "help"))
		{
			CPrintToChat(client, "{olive}[称号]{default} 在聊天框输入 {lightgreen}!setch \"称号内容\"{default} 即可自定义专属称号。");
		}
		else if (StrEqual(key, "tagslist"))
		{
			FakeClientCommand(client, "sm_tagslist");
		}
		else if (StrEqual(key, "toggletags"))
		{
			FakeClientCommand(client, "sm_toggletags");
		}
		else if (StrEqual(key, "hats"))
		{
			FakeClientCommand(client, "sm_hats");
		}
		else if (StrEqual(key, "rpg"))
		{
			FakeClientCommand(client, "sm_buy");
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}
