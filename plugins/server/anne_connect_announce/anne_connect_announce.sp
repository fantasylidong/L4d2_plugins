#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>

#define PLUGIN_VERSION "1.1.0"

public Plugin myinfo =
{
	name = "Anne Connect & Disconnect Announcer",
	author = "东 (Decoupled for L4d2_plugins)",
	description = "Localized player connect/admin-join notice, 12-reason disconnect translator, and L4D_idle_spectator chat spam suppressor.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

int g_iAdminJoinAnnouncedUserId[MAXPLAYERS + 1] = { 0 };

ConVar g_cvAnnounceConnect;
ConVar g_cvAnnounceAdmin;
ConVar g_cvAnnounceDisconnect;
ConVar g_cvBlockIdleText;

public void OnPluginStart()
{
	LoadTranslations("join.phrases");

	g_cvAnnounceConnect = CreateConVar("anne_announce_connect", "1", "是否播报玩家正在连接进服提示 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAnnounceAdmin = CreateConVar("anne_announce_admin_join", "1", "管理员通过 Steam 验证后是否播报进服提示 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAnnounceDisconnect = CreateConVar("anne_announce_disconnect", "1", "是否拦截原版离服提示并按客户端语言翻译 12 种断线原因 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvBlockIdleText = CreateConVar("anne_suppress_idle_textmsg", "1", "是否屏蔽系统自带的闲置聊天刷屏提示 L4D_idle_spectator (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);

	HookEvent("player_disconnect", Event_PlayerDisconnect, EventHookMode_Pre);

	UserMsg textMsg = GetUserMessageId("TextMsg");
	if (textMsg != INVALID_MESSAGE_ID)
	{
		HookUserMessage(textMsg, OnTextMsgUserMessage, true);
	}
}

public void OnClientConnected(int client)
{
	if (!IsFakeClient(client) && g_cvAnnounceConnect.BoolValue)
	{
		CPrintToChatAll("%t", "Join_CrawlingServer", client);
	}
}

public void OnClientPostAdminCheck(int client)
{
	if (IsFakeClient(client) || !g_cvAnnounceAdmin.BoolValue)
		return;

	int userId = GetClientUserId(client);
	if (g_iAdminJoinAnnouncedUserId[client] == userId)
		return;

	AdminId admin = GetUserAdmin(client);
	if (admin != INVALID_ADMIN_ID && (GetAdminFlags(admin, Access_Effective) & ~ADMFLAG_KICK) != 0)
	{
		g_iAdminJoinAnnouncedUserId[client] = userId;
		CPrintToChatAll("%t", "Join_AdminJoinedGame", client);
	}
}

public void OnClientDisconnect(int client)
{
	if (1 <= client <= MaxClients)
	{
		g_iAdminJoinAnnouncedUserId[client] = 0;
	}
}

public Action Event_PlayerDisconnect(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_cvAnnounceDisconnect.BoolValue)
		return Plugin_Continue;

	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!(1 <= client <= MaxClients) || !IsClientInGame(client) || IsFakeClient(client))
	{
		event.BroadcastDisabled = true;
		return Plugin_Handled;
	}

	char reason[64], phrase[64], message[128];
	event.GetString("reason", reason, sizeof(reason));

	if (StrContains(reason, "connection rejected", false) != -1)
		phrase = "Join_ReasonConnectionRejected";
	else if (StrContains(reason, "timed out", false) != -1)
		phrase = "Join_ReasonTimedOut";
	else if (StrContains(reason, "by console", false) != -1)
		phrase = "Join_ReasonKickedByConsole";
	else if (StrContains(reason, "by user", false) != -1)
		phrase = "Join_ReasonDisconnectByUser";
	else if (StrContains(reason, "ping is too high", false) != -1)
		phrase = "Join_ReasonPingTooHigh";
	else if (StrContains(reason, "No Steam logon", false) != -1)
		phrase = "Join_ReasonNoSteamLogon";
	else if (StrContains(reason, "Steam account is being used in another", false) != -1)
		phrase = "Join_ReasonSteamAccountInUse";
	else if (StrContains(reason, "Steam Connection lost", false) != -1)
		phrase = "Join_ReasonSteamConnectionLost";
	else if (StrContains(reason, "This Steam account does not own this game", false) != -1)
		phrase = "Join_ReasonGameNotOwned";
	else if (StrContains(reason, "Validation Rejected", false) != -1)
		phrase = "Join_ReasonValidationRejected";
	else if (StrContains(reason, "Certificate Length", false) != -1)
		phrase = "Join_ReasonCertificateLength";
	else if (StrContains(reason, "Pure server", false) != -1)
		phrase = "Join_ReasonPureServer";
	else
		phrase[0] = '\0';

	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsClientInGame(i) || IsFakeClient(i))
			continue;

		if (phrase[0] != '\0')
			FormatEx(message, sizeof(message), "%T", phrase, i);
		else
			strcopy(message, sizeof(message), reason);

		CPrintToChat(i, "%t", "Join_LeftGameReason", client, message);
	}

	event.BroadcastDisabled = true;
	return Plugin_Handled;
}

public Action OnTextMsgUserMessage(UserMsg msg_id, BfRead msg, const int[] players, int playersNum, bool reliable, bool init)
{
	if (!g_cvBlockIdleText.BoolValue)
		return Plugin_Continue;

	static char sBuffer[256];
	msg.ReadByte();
	msg.ReadString(sBuffer, sizeof(sBuffer));
	if (StrContains(sBuffer, "L4D_idle_spectator", false) != -1)
		return Plugin_Handled;

	return Plugin_Continue;
}
