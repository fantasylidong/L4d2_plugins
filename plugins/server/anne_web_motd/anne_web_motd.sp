#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#undef REQUIRE_PLUGIN
#include <veterans>

#define PLUGIN_VERSION "2.0.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define JOIN_MOTD_DELAY 4.0

public Plugin myinfo =
{
	name = "Anne Localized Web MOTD & Links",
	author = "东 (Decoupled for L4d2_plugins)",
	description = "Multi-language MOTD guide popup on join and !web / !ip commands with optional veterans group-member exemption.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

bool g_bGroupSystemAvailable = false;

ConVar hCvarMotdTitle;
ConVar hCvarMotdUrl;
ConVar hCvarMotdLanguageRedirect;
ConVar hCvarMotdUrlEn;
ConVar hCvarMotdUrlChi;
ConVar hCvarMotdUrlZho;
ConVar hCvarMotdUrlJp;
ConVar hCvarMotdUrlKo;
ConVar hCvarNewPlayerGuideUrl;
ConVar hCvarIPUrl;
ConVar hCvarJoinPopup;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("Veterans_Get");
	return APLRes_Success;
}

public void OnPluginStart()
{
	hCvarMotdTitle = CreateConVar("sm_cfgmotd_title", "L4D2 Community Server", "MOTD 网页面板标题");
	hCvarMotdUrl = CreateConVar("sm_cfgmotd_url", "", "服务器社区主页 / 排行榜 URL（留空则关闭 !web 与默认 MOTD）");
	hCvarMotdLanguageRedirect = CreateConVar("sm_cfgmotd_language_redirect", "1", "是否根据客户端语言自动追加 lang 参数或选用语言专属 URL", FCVAR_NONE, true, 0.0, true, 1.0);
	hCvarMotdUrlEn = CreateConVar("sm_cfgmotd_url_en", "", "英语客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url");
	hCvarMotdUrlChi = CreateConVar("sm_cfgmotd_url_chi", "", "简体中文客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url");
	hCvarMotdUrlZho = CreateConVar("sm_cfgmotd_url_zho", "", "繁体中文客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url");
	hCvarMotdUrlJp = CreateConVar("sm_cfgmotd_url_jp", "", "日语客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url");
	hCvarMotdUrlKo = CreateConVar("sm_cfgmotd_url_ko", "", "韩语客户端专用 MOTD URL，留空则回退 sm_cfgmotd_url");
	hCvarNewPlayerGuideUrl = CreateConVar("sm_new_player_guide_url", "", "新玩家进服自动弹出的玩法指南 URL（留空则回退 sm_cfgmotd_url）");
	hCvarIPUrl = CreateConVar("sm_cfgip_url", "", "服务器列表 / IP 页面 URL（留空则关闭 !ip）");
	hCvarJoinPopup = CreateConVar("sm_cfgmotd_join_popup", "1", "玩家进服后是否自动弹出指南/MOTD 面板（需配置非空 URL）", FCVAR_NONE, true, 0.0, true, 1.0);

	RegConsoleCmd("sm_web", Command_ShowServerWeb, "Open community web panel");
	RegConsoleCmd("sm_ip", Command_ShowServerIP, "Open server IP list panel");
}

public void OnAllPluginsLoaded()
{
	g_bGroupSystemAvailable = LibraryExists("veterans");
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "veterans"))
		g_bGroupSystemAvailable = true;
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "veterans"))
		g_bGroupSystemAvailable = false;
}

public void OnClientPutInServer(int client)
{
	if (!hCvarJoinPopup.BoolValue || !IsValidClient(client) || IsFakeClient(client))
		return;

	CreateTimer(JOIN_MOTD_DELAY, Timer_ShowJoinMotd, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_ShowJoinMotd(Handle timer, any userid)
{
	int client = GetClientOfUserId(userid);
	if (!IsValidClient(client) || IsFakeClient(client) || !hCvarJoinPopup.BoolValue)
		return Plugin_Stop;

	if (IsClientExemptFromJoinMotd(client))
		return Plugin_Stop;

	char url[768];
	BuildNewPlayerGuideUrl(client, url, sizeof(url));
	if (url[0] == '\0')
		return Plugin_Stop;

	char title[64];
	hCvarMotdTitle.GetString(title, sizeof(title));
	ShowMOTDPanel(client, title, url, MOTDPANEL_TYPE_URL);
	return Plugin_Stop;
}

bool IsClientExemptFromJoinMotd(int client)
{
	if (CheckCommandAccess(client, "", ADMFLAG_SLAY))
		return true;

	return g_bGroupSystemAvailable
		&& GetFeatureStatus(FeatureType_Native, "Veterans_Get") == FeatureStatus_Available
		&& Veterans_Get(client, view_as<TARGET_OPTION_INDEX>(GOURP_MEMBER));
}

public Action Command_ShowServerIP(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return Plugin_Handled;

	char baseUrl[192];
	hCvarIPUrl.GetString(baseUrl, sizeof(baseUrl));
	TrimString(baseUrl);
	if (baseUrl[0] == '\0')
	{
		CPrintToChat(client, "{olive}[MOTD]{default} 服务器尚未配置 {green}sm_cfgip_url{default}。");
		return Plugin_Handled;
	}

	char title[64], url[768], serverName[192], encodedServerName[576], separator[2];
	hCvarMotdTitle.GetString(title, sizeof(title));

	ConVar hHostname = FindConVar("hostname");
	if (hHostname != null)
		hHostname.GetString(serverName, sizeof(serverName));
	else
		serverName[0] = '\0';

	UrlEncode(serverName, encodedServerName, sizeof(encodedServerName));
	strcopy(separator, sizeof(separator), StrContains(baseUrl, "?", false) == -1 ? "?" : "&");
	FormatEx(url, sizeof(url), "%s%sserver=%s", baseUrl, separator, encodedServerName);
	AppendClientLanguageParam(client, url, sizeof(url));

	ShowMOTDPanel(client, title, url, MOTDPANEL_TYPE_URL);
	return Plugin_Handled;
}

public Action Command_ShowServerWeb(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return Plugin_Handled;

	char url[768];
	BuildLocalizedMotdUrl(client, url, sizeof(url));
	if (url[0] == '\0')
	{
		CPrintToChat(client, "{olive}[MOTD]{default} 服务器尚未配置 {green}sm_cfgmotd_url{default}。");
		return Plugin_Handled;
	}

	char title[64];
	hCvarMotdTitle.GetString(title, sizeof(title));
	ShowMOTDPanel(client, title, url, MOTDPANEL_TYPE_URL);
	return Plugin_Handled;
}

void BuildNewPlayerGuideUrl(int client, char[] url, int maxlen)
{
	hCvarNewPlayerGuideUrl.GetString(url, maxlen);
	TrimString(url);
	if (url[0] == '\0')
	{
		BuildLocalizedMotdUrl(client, url, maxlen);
		return;
	}
	AppendClientLanguageParam(client, url, maxlen);
}

void BuildLocalizedMotdUrl(int client, char[] url, int maxlen)
{
	hCvarMotdUrl.GetString(url, maxlen);
	TrimString(url);
	if (!hCvarMotdLanguageRedirect.BoolValue || !IsValidClient(client))
		return;

	char sourceCode[16], webCode[16];
	GetClientLanguageCode(client, sourceCode, sizeof(sourceCode));
	GetWebLanguageCode(sourceCode, webCode, sizeof(webCode));
	if (webCode[0] == '\0')
		return;

	char localizedUrl[768];
	if (GetLocalizedMotdOverride(sourceCode, localizedUrl, sizeof(localizedUrl)))
	{
		strcopy(url, maxlen, localizedUrl);
		return;
	}

	if (url[0] != '\0')
		AppendUrlParam(url, maxlen, "lang", webCode);
}

void GetClientLanguageCode(int client, char[] code, int maxlen)
{
	code[0] = '\0';
	int language = GetClientLanguage(client);
	GetLanguageInfo(language, code, maxlen);
}

void GetWebLanguageCode(const char[] sourceCode, char[] webCode, int maxlen)
{
	webCode[0] = '\0';
	if (StrEqual(sourceCode, "chi", false) || StrEqual(sourceCode, "zho", false))
		strcopy(webCode, maxlen, "zh-CN");
	else if (StrEqual(sourceCode, "en", false))
		strcopy(webCode, maxlen, "en");
	else if (StrEqual(sourceCode, "jp", false) || StrEqual(sourceCode, "ja", false))
		strcopy(webCode, maxlen, "ja");
	else if (StrEqual(sourceCode, "ko", false))
		strcopy(webCode, maxlen, "ko");
}

bool GetLocalizedMotdOverride(const char[] sourceCode, char[] url, int maxlen)
{
	url[0] = '\0';
	if (StrEqual(sourceCode, "chi", false))
		hCvarMotdUrlChi.GetString(url, maxlen);
	else if (StrEqual(sourceCode, "zho", false))
		hCvarMotdUrlZho.GetString(url, maxlen);
	else if (StrEqual(sourceCode, "en", false))
		hCvarMotdUrlEn.GetString(url, maxlen);
	else if (StrEqual(sourceCode, "jp", false) || StrEqual(sourceCode, "ja", false))
		hCvarMotdUrlJp.GetString(url, maxlen);
	else if (StrEqual(sourceCode, "ko", false))
		hCvarMotdUrlKo.GetString(url, maxlen);

	TrimString(url);
	return url[0] != '\0';
}

void AppendClientLanguageParam(int client, char[] url, int maxlen)
{
	if (!hCvarMotdLanguageRedirect.BoolValue || !IsValidClient(client) || url[0] == '\0')
		return;

	char sourceCode[16], webCode[16];
	GetClientLanguageCode(client, sourceCode, sizeof(sourceCode));
	GetWebLanguageCode(sourceCode, webCode, sizeof(webCode));
	if (webCode[0] != '\0')
		AppendUrlParam(url, maxlen, "lang", webCode);
}

void AppendUrlParam(char[] url, int maxlen, const char[] key, const char[] value)
{
	if (url[0] == '\0' || value[0] == '\0')
		return;

	char encodedValue[64], separator[2], nextUrl[768];
	UrlEncode(value, encodedValue, sizeof(encodedValue));
	strcopy(separator, sizeof(separator), StrContains(url, "?", false) == -1 ? "?" : "&");
	FormatEx(nextUrl, sizeof(nextUrl), "%s%s%s=%s", url, separator, key, encodedValue);
	strcopy(url, maxlen, nextUrl);
}

void UrlEncode(const char[] input, char[] output, int maxlen)
{
	int written = 0;
	for (int i = 0; input[i] != '\0' && written < maxlen - 1; i++)
	{
		int c = input[i];
		if (c < 0)
			c += 256;

		if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.' || c == '~')
		{
			output[written++] = view_as<char>(c);
		}
		else if (written < maxlen - 3)
		{
			FormatEx(output[written], maxlen - written, "%%%02X", c);
			written += 3;
		}
		else
		{
			break;
		}
	}
	output[written] = '\0';
}
