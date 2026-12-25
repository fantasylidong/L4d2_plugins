#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#undef REQUIRE_PLUGIN
#include <SteamWorks>

#define PLUGIN_VERSION "2.0.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define DONATE_CONFIG_FILE "configs/anne_donate.cfg"
#define DONATE_MAX_OPTIONS 16
#define DONATE_HINT_INTERVAL 4.0
#define DONATE_CHAT_REMIND_TICKS 15
#define DONATE_HTTP_TIMEOUT_MS 30000

public Plugin myinfo =
{
	name = "Anne In-Game Sponsor & Order Verifier",
	author = "东 (Decoupled for L4d2_plugins)",
	description = "Optional in-game donation tier menu (!donate) and SteamWorks HTTP payment completion callback (!finish / !wc).",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

bool g_bDonateHttpPending[MAXPLAYERS + 1] = { false };
char g_sDonateAmount[MAXPLAYERS + 1][16];
char g_sDonateMethod[MAXPLAYERS + 1][16];
char g_sDonateNote[MAXPLAYERS + 1][128];
char g_sDonateOptionAmount[DONATE_MAX_OPTIONS][16];
char g_sDonateOptionDisplay[DONATE_MAX_OPTIONS][64];
Handle g_hDonateRemindTimer[MAXPLAYERS + 1];
int g_iDonateOptionCount = 0;
int g_iDonateRemindTicks[MAXPLAYERS + 1] = { 0 };

ConVar hCvarDonateUrl;
ConVar hCvarDonateTitle;
ConVar hCvarDonateLangRedirect;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("SteamWorks_CreateHTTPRequest");
	MarkNativeAsOptional("SteamWorks_SetHTTPRequestAbsoluteTimeoutMS");
	MarkNativeAsOptional("SteamWorks_SetHTTPRequestGetOrPostParameter");
	MarkNativeAsOptional("SteamWorks_SetHTTPRequestContextValue");
	MarkNativeAsOptional("SteamWorks_SetHTTPCallbacks");
	MarkNativeAsOptional("SteamWorks_SendHTTPRequest");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("join.phrases");

	hCvarDonateUrl = CreateConVar("sm_donate_url", "", "赞助下单与完单校验接口 URL（默认留空关闭，需服主自行配置后端地址）");
	hCvarDonateTitle = CreateConVar("sm_donate_title", "Server Sponsor", "赞助 MOTD 面板标题");
	hCvarDonateLangRedirect = CreateConVar("sm_donate_language_redirect", "1", "是否根据客户端语言向赞助 URL 追加 lang 参数", FCVAR_NONE, true, 0.0, true, 1.0);

	RegConsoleCmd("sm_donate", Command_DonateServer, "Open sponsor tier menu");
	RegConsoleCmd("sm_wc", Command_FinishDonatePayment, "Confirm sponsor payment with email");
	RegConsoleCmd("sm_wanchen", Command_FinishDonatePayment, "Confirm sponsor payment with email");
	RegConsoleCmd("sm_finish", Command_FinishDonatePayment, "Confirm sponsor payment with email");
	RegConsoleCmd("sm_wccancel", Command_CancelDonatePayment, "Cancel pending sponsor reminder");
	RegAdminCmd("sm_donate_reload", Command_ReloadDonateConfig, ADMFLAG_CONFIG, "Reload configs/anne_donate.cfg");

	LoadDonateConfig();
}

public void OnClientDisconnect(int client)
{
	ResetDonateClientState(client);
}

bool HasConfiguredDonateUrl(int notifyClient = 0)
{
	char baseUrl[192];
	GetDonateBaseUrl(baseUrl, sizeof(baseUrl));
	if (baseUrl[0] != '\0')
		return true;

	if (notifyClient > 0 && IsValidClient(notifyClient))
		CPrintToChat(notifyClient, "{olive}[Donate]{default} 服务器尚未配置 {green}sm_donate_url{default}。");
	return false;
}

public Action Command_DonateServer(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return Plugin_Handled;
	if (!HasConfiguredDonateUrl(client) || IsDonateHttpPending(client))
		return Plugin_Handled;

	CancelDonateRemindTimer(client);

	if (args >= 2)
	{
		char amount[16], method[16], note[128];
		note[0] = '\0';
		GetCmdArg(1, amount, sizeof(amount));
		GetCmdArg(2, method, sizeof(method));
		if (!IsDonateMethodAllowed(method))
		{
			CPrintToChat(client, "%t", "Join_AnneDonatePaymentMethodOnly");
			strcopy(g_sDonateAmount[client], sizeof(g_sDonateAmount[]), amount);
			g_sDonateMethod[client][0] = '\0';
			g_sDonateNote[client][0] = '\0';
			ShowDonateMethodMenu(client);
			return Plugin_Handled;
		}
		if (args >= 3)
			GetCmdArg(3, note, sizeof(note));

		strcopy(g_sDonateAmount[client], sizeof(g_sDonateAmount[]), amount);
		strcopy(g_sDonateMethod[client], sizeof(g_sDonateMethod[]), method);
		strcopy(g_sDonateNote[client], sizeof(g_sDonateNote[]), note);
		ShowDonateWebToPlayer(client, amount, method);
		return Plugin_Handled;
	}

	ShowDonateAmountMenu(client);
	return Plugin_Handled;
}

public Action Command_FinishDonatePayment(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client) || !HasConfiguredDonateUrl(client))
		return Plugin_Handled;

	if (args < 1)
	{
		CPrintToChat(client, "%t", "Join_FinishRemindsAdministratorVerify");
		return Plugin_Handled;
	}

	char email[128];
	GetCmdArg(1, email, sizeof(email));
	TrimString(email);
	if (email[0] == '\0')
	{
		CPrintToChat(client, "%t", "Join_FinishRemindsAdministratorVerify");
		return Plugin_Handled;
	}

	TrySubmitDonateFinish(client, email);
	return Plugin_Handled;
}

public Action Command_CancelDonatePayment(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client) || IsDonateHttpPending(client))
		return Plugin_Handled;

	ClearDonatePending(client);
	CancelDonateRemindTimer(client);
	CancelClientMenu(client, true);
	PrintHintText(client, " ");
	CPrintToChat(client, "%t", "Join_AnneDonateCancelled");
	return Plugin_Handled;
}

public Action Command_ReloadDonateConfig(int client, int args)
{
	LoadDonateConfig();
	ReplyToCommand(client, "[AnneDonate] 已重新读取赞助配置，共 %d 个档位。", g_iDonateOptionCount);
	return Plugin_Handled;
}

void CancelDonateRemindTimer(int client)
{
	if (!(1 <= client <= MaxClients))
		return;
	delete g_hDonateRemindTimer[client];
	g_hDonateRemindTimer[client] = null;
}

void ClearDonatePending(int client)
{
	if (!(1 <= client <= MaxClients))
		return;
	g_sDonateAmount[client][0] = '\0';
	g_sDonateMethod[client][0] = '\0';
	g_sDonateNote[client][0] = '\0';
}

void ResetDonateClientState(int client)
{
	ClearDonatePending(client);
	CancelDonateRemindTimer(client);
	if (1 <= client <= MaxClients)
		g_bDonateHttpPending[client] = false;
}

void RestartDonateRemindTimer(int client)
{
	CancelDonateRemindTimer(client);
	if (!IsValidClient(client) || IsFakeClient(client))
		return;

	g_iDonateRemindTicks[client] = 0;
	PrintHintText(client, "%T", "Join_AnneDonateCompletionHint", client);
	g_hDonateRemindTimer[client] = CreateTimer(DONATE_HINT_INTERVAL, Timer_DonateRemind, GetClientUserId(client), TIMER_REPEAT);
}

bool IsDonateHttpPending(int client)
{
	if (!(1 <= client <= MaxClients) || !g_bDonateHttpPending[client])
		return false;

	CPrintToChat(client, "%t", "Join_AnneDonatePaymentSubmitInProgress");
	return true;
}

void TrySubmitDonateFinish(int client, const char[] email)
{
	if (IsDonateHttpPending(client))
		return;

	if (g_sDonateAmount[client][0] == '\0' || g_sDonateMethod[client][0] == '\0')
	{
		CPrintToChat(client, "%t", "Join_AnneDonateSponsorshipConfirmedNot");
		ShowDonateAmountMenu(client);
		return;
	}

	char emailCopy[128];
	strcopy(emailCopy, sizeof(emailCopy), email);
	TrimString(emailCopy);
	if (emailCopy[0] != '\0' && !IsDonateEmailValid(emailCopy))
	{
		CPrintToChat(client, "%t", "Join_AnneDonateEmailInvalid");
		return;
	}

	SubmitDonateFinishRequest(client, g_sDonateAmount[client], g_sDonateMethod[client], g_sDonateNote[client], emailCopy);
}

public Action Timer_DonateRemind(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (client == 0)
		return Plugin_Stop;
	if (!IsClientInGame(client))
		return Plugin_Continue;

	if (IsFakeClient(client) || g_sDonateAmount[client][0] == '\0' || g_sDonateMethod[client][0] == '\0')
	{
		if (g_hDonateRemindTimer[client] == timer)
			g_hDonateRemindTimer[client] = null;
		return Plugin_Stop;
	}

	if (g_bDonateHttpPending[client])
		return Plugin_Continue;

	PrintHintText(client, "%T", "Join_AnneDonateCompletionHint", client);
	g_iDonateRemindTicks[client]++;
	if (g_iDonateRemindTicks[client] >= DONATE_CHAT_REMIND_TICKS)
	{
		g_iDonateRemindTicks[client] = 0;
		CPrintToChat(client, "%t", "Join_FinishRemindsAdministratorVerify");
	}
	return Plugin_Continue;
}

void ShowDonateWebToPlayer(int client, const char[] amount, const char[] method)
{
	char steam64[32], name[MAX_NAME_LENGTH], encodedName[MAX_NAME_LENGTH * 3 + 1], encodedAmount[48], encodedMethod[48];
	if (!GetClientAuthId(client, AuthId_SteamID64, steam64, sizeof(steam64), true))
		steam64[0] = '\0';

	GetClientName(client, name, sizeof(name));
	UrlEncode(name, encodedName, sizeof(encodedName));
	UrlEncode(amount, encodedAmount, sizeof(encodedAmount));
	UrlEncode(method, encodedMethod, sizeof(encodedMethod));

	char title[64], baseUrl[192], url[768], separator[2];
	hCvarDonateTitle.GetString(title, sizeof(title));
	GetDonateBaseUrl(baseUrl, sizeof(baseUrl));
	strcopy(separator, sizeof(separator), StrContains(baseUrl, "?", false) == -1 ? "?" : "&");

	if (amount[0] != '\0' && method[0] != '\0')
		FormatEx(url, sizeof(url), "%s%ssteam_id=%s&name=%s&game=1&amount=%s&method=%s", baseUrl, separator, steam64, encodedName, encodedAmount, encodedMethod);
	else
		FormatEx(url, sizeof(url), "%s%ssteam_id=%s&name=%s", baseUrl, separator, steam64, encodedName);

	AppendClientLanguageParam(client, url, sizeof(url));

	PrintToConsole(client, "[AnneDonate] Open donate url: %s", url);
	ShowMOTDPanel(client, title, url, MOTDPANEL_TYPE_URL);

	if (amount[0] != '\0' && method[0] != '\0')
	{
		CPrintToChat(client, "%t", "Join_FinishRemindsAdministratorVerify");
		RestartDonateRemindTimer(client);
	}
}

void ShowDonateAmountMenu(int client)
{
	char title[64], webOnly[64];
	FormatEx(title, sizeof(title), "%T", "Join_AnneDonateAmountMenuTitle", client);
	FormatEx(webOnly, sizeof(webOnly), "%T", "Join_AnneDonateAmountMenuWebOnly", client);

	Menu menu = new Menu(DonateAmountMenuHandler);
	menu.SetTitle(title);
	for (int i = 0; i < g_iDonateOptionCount; i++)
	{
		menu.AddItem(g_sDonateOptionAmount[i], g_sDonateOptionDisplay[i]);
	}
	menu.AddItem("web", webOnly);
	menu.ExitButton = true;
	menu.Display(client, 20);
}

public int DonateAmountMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		if (IsDonateHttpPending(client))
			return 0;

		char amount[16];
		menu.GetItem(item, amount, sizeof(amount));
		if (StrEqual(amount, "web"))
		{
			ClearDonatePending(client);
			CancelDonateRemindTimer(client);
			ShowDonateWebToPlayer(client, "", "");
		}
		else
		{
			strcopy(g_sDonateAmount[client], sizeof(g_sDonateAmount[]), amount);
			g_sDonateMethod[client][0] = '\0';
			g_sDonateNote[client][0] = '\0';
			CancelDonateRemindTimer(client);
			ShowDonateMethodMenu(client);
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void ShowDonateMethodMenu(int client)
{
	char title[64], wechat[32], alipay[32];
	FormatEx(title, sizeof(title), "%T", "Join_AnneDonateMethodMenuTitle", client);
	FormatEx(wechat, sizeof(wechat), "%T", "Join_AnneDonateMethodWeChat", client);
	FormatEx(alipay, sizeof(alipay), "%T", "Join_AnneDonateMethodAlipay", client);

	Menu menu = new Menu(DonateMethodMenuHandler);
	menu.SetTitle(title);
	menu.AddItem("wechat", wechat);
	menu.AddItem("alipay", alipay);
	menu.ExitButton = true;
	menu.Display(client, 20);
}

public int DonateMethodMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		if (IsDonateHttpPending(client))
			return 0;

		char method[16];
		menu.GetItem(item, method, sizeof(method));
		strcopy(g_sDonateMethod[client], sizeof(g_sDonateMethod[]), method);
		ShowDonateWebToPlayer(client, g_sDonateAmount[client], method);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

bool IsDonateMethodAllowed(const char[] method)
{
	return StrEqual(method, "wechat", false) || StrEqual(method, "alipay", false);
}

bool IsDonateEmailValid(char[] email)
{
	TrimString(email);
	int length = strlen(email);
	if (length < 3)
		return false;

	int atPos = FindCharInString(email, '@');
	int lastAtPos = FindCharInString(email, '@', true);
	int dotPos = FindCharInString(email, '.', true);

	if (atPos <= 0 || atPos != lastAtPos)
		return false;
	if (dotPos <= atPos + 1 || dotPos >= length - 1)
		return false;

	for (int i = 0; i < length; i++)
	{
		if (IsCharSpace(email[i]))
			return false;
	}
	return true;
}

void SubmitDonateFinishRequest(int client, const char[] amount, const char[] method, const char[] note, const char[] email)
{
	if (IsDonateHttpPending(client))
		return;

	char baseUrl[192], steam64[32], name[MAX_NAME_LENGTH];
	GetDonateBaseUrl(baseUrl, sizeof(baseUrl));
	if (baseUrl[0] == '\0')
		return;
	GetClientName(client, name, sizeof(name));

	if (!GetClientAuthId(client, AuthId_SteamID64, steam64, sizeof(steam64), true))
	{
		CPrintToChat(client, "%t", "Join_AnneDonateUnableObtainSteamID64");
		return;
	}

	if (GetFeatureStatus(FeatureType_Native, "SteamWorks_CreateHTTPRequest") != FeatureStatus_Available)
	{
		CPrintToChat(client, "%t", "Join_AnneDonateSteamWorksNotAvailable");
		return;
	}

	Handle request = SteamWorks_CreateHTTPRequest(k_EHTTPMethodPOST, baseUrl);
	if (request == null)
	{
		CPrintToChat(client, "%t", "Join_AnneDonatePaymentCompletionPrompt");
		return;
	}

	SteamWorks_SetHTTPRequestAbsoluteTimeoutMS(request, DONATE_HTTP_TIMEOUT_MS);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "direct_steam_id", steam64);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "direct_name", name);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "amount", amount);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "method", method);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "note", note);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "email", email);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "direct_email", email);
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "game", "1");
	SteamWorks_SetHTTPRequestGetOrPostParameter(request, "game_action", "paid");
	SteamWorks_SetHTTPRequestContextValue(request, GetClientUserId(client));
	SteamWorks_SetHTTPCallbacks(request, DonateFinishCompleted);

	g_bDonateHttpPending[client] = true;
	if (!SteamWorks_SendHTTPRequest(request))
	{
		g_bDonateHttpPending[client] = false;
		delete request;
		CPrintToChat(client, "%t", "Join_AnneDonatePaymentCompletionPrompt");
		return;
	}

	CancelDonateRemindTimer(client);
	CPrintToChat(client, "%t", "Join_AnneDonateRecordingPaymentCompletion");
}

public void DonateFinishCompleted(Handle request, bool failure, bool requestSuccessful, EHTTPStatusCode statusCode, any userid)
{
	int client = GetClientOfUserId(userid);
	bool httpFailed = failure || !requestSuccessful || statusCode < k_EHTTPStatusCode200OK || statusCode >= k_EHTTPStatusCode300MultipleChoices;

	if (1 <= client <= MaxClients)
	{
		g_bDonateHttpPending[client] = false;
		if (!httpFailed)
		{
			ClearDonatePending(client);
			CancelDonateRemindTimer(client);
		}
		else if (IsValidClient(client) && !IsFakeClient(client))
		{
			RestartDonateRemindTimer(client);
		}
	}

	if (IsValidClient(client) && !IsFakeClient(client))
	{
		if (httpFailed)
			CPrintToChat(client, "%t", "Join_AnneDonatePaymentCompletionPrompts", statusCode);
		else
			CPrintToChat(client, "%t", "Join_AnneDonatePaymentCompletionPromptSynchronized");
	}
	delete request;
}

void GetDonateBaseUrl(char[] baseUrl, int maxlen)
{
	hCvarDonateUrl.GetString(baseUrl, maxlen);
	TrimString(baseUrl);
}

void LoadDonateConfig()
{
	g_iDonateOptionCount = 0;

	char path[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, path, sizeof(path), DONATE_CONFIG_FILE);

	KeyValues kv = new KeyValues("AnneDonate");
	if (kv.ImportFromFile(path) && kv.JumpToKey("items") && kv.GotoFirstSubKey())
	{
		do
		{
			if (g_iDonateOptionCount >= DONATE_MAX_OPTIONS)
				break;

			kv.GetString("amount", g_sDonateOptionAmount[g_iDonateOptionCount], sizeof(g_sDonateOptionAmount[]));
			kv.GetString("display", g_sDonateOptionDisplay[g_iDonateOptionCount], sizeof(g_sDonateOptionDisplay[]));
			if (g_sDonateOptionAmount[g_iDonateOptionCount][0] != '\0' && g_sDonateOptionDisplay[g_iDonateOptionCount][0] != '\0')
				g_iDonateOptionCount++;
		}
		while (kv.GotoNextKey());
	}
	delete kv;

	if (g_iDonateOptionCount == 0)
	{
		AddDefaultDonateOption("20", "20 元 / 30 天");
		AddDefaultDonateOption("100", "100 元 / 180 天");
		AddDefaultDonateOption("168", "168 元 / 365 天");
	}
}

void AddDefaultDonateOption(const char[] amount, const char[] display)
{
	if (g_iDonateOptionCount >= DONATE_MAX_OPTIONS)
		return;
	strcopy(g_sDonateOptionAmount[g_iDonateOptionCount], sizeof(g_sDonateOptionAmount[]), amount);
	strcopy(g_sDonateOptionDisplay[g_iDonateOptionCount], sizeof(g_sDonateOptionDisplay[]), display);
	g_iDonateOptionCount++;
}

void AppendClientLanguageParam(int client, char[] url, int maxlen)
{
	if (!hCvarDonateLangRedirect.BoolValue || !IsValidClient(client) || url[0] == '\0')
		return;

	char sourceCode[16], webCode[16];
	int language = GetClientLanguage(client);
	GetLanguageInfo(language, sourceCode, sizeof(sourceCode));

	webCode[0] = '\0';
	if (StrEqual(sourceCode, "chi", false) || StrEqual(sourceCode, "zho", false))
		strcopy(webCode, sizeof(webCode), "zh-CN");
	else if (StrEqual(sourceCode, "en", false))
		strcopy(webCode, sizeof(webCode), "en");
	else if (StrEqual(sourceCode, "jp", false) || StrEqual(sourceCode, "ja", false))
		strcopy(webCode, sizeof(webCode), "ja");
	else if (StrEqual(sourceCode, "ko", false))
		strcopy(webCode, sizeof(webCode), "ko");

	if (webCode[0] != '\0')
	{
		char separator[2], nextUrl[768];
		strcopy(separator, sizeof(separator), StrContains(url, "?", false) == -1 ? "?" : "&");
		FormatEx(nextUrl, sizeof(nextUrl), "%s%slang=%s", url, separator, webCode);
		strcopy(url, maxlen, nextUrl);
	}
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
