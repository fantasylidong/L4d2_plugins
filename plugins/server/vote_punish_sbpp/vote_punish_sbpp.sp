#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <builtinvotes>
#include <colors>
#undef REQUIRE_PLUGIN
#include <sourcebanspp>
#include <l4dstats>

public Plugin myinfo =
{
	name = "Anne Vote Kick & SourceBans++ Punish",
	description = "独立的 !votekick 与 !voteban 玩家投票踢出/封禁模块（自动联动可选的 SourceBans++ 与 l4d_stats 积分门槛）",
	author = "东",
	version = "1.6.0",
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

bool g_bSourceBansAvailable = false;
bool g_bL4dStatsAvailable = false;

Handle g_hVoteKick = null;
Handle g_hVoteBan = null;

int g_iKickTargetUserId = 0;
int g_iBanTargetUserId = 0;

ConVar g_hCvarEnableKick = null;
ConVar g_hCvarEnableBan = null;
ConVar g_hCvarBanMinutes = null;
ConVar g_hCvarBanMinScore = null;
ConVar g_hCvarPassRatio = null;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("SBPP_BanPlayer");
	MarkNativeAsOptional("l4dstats_GetClientScore");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("vote.phrases");

	g_hCvarEnableKick = CreateConVar("sm_votekick_enable", "1", "是否允许玩家发起 !votekick 投票踢人 (1=开启, 0=关闭)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_hCvarEnableBan = CreateConVar("sm_voteban_enable", "1", "是否允许玩家发起 !voteban 投票封禁 (1=开启, 0=关闭)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_hCvarBanMinutes = CreateConVar("sm_voteban_duration", "1440", "投票封禁持续时长（分钟，默认 1440 = 1 天）", FCVAR_NONE, true, 1.0);
	g_hCvarBanMinScore = CreateConVar("sm_voteban_min_score", "100000", "当加载 l4d_stats 时，发起 !voteban 所需的最低玩家积分（0=不限制）", FCVAR_NONE, true, 0.0);
	g_hCvarPassRatio = CreateConVar("sm_votepunish_pass_ratio", "0.60", "投票踢出/封禁通过所需的赞成票比例", FCVAR_NONE, true, 0.1, true, 1.0);

	RegConsoleCmd("sm_votekick", KickRequest, "打开玩家投票踢出菜单");
	RegConsoleCmd("sm_voteban", BanRequest, "打开玩家投票封禁菜单");
}

public void OnAllPluginsLoaded()
{
	g_bSourceBansAvailable = LibraryExists("sourcebans++") && (GetFeatureStatus(FeatureType_Native, "SBPP_BanPlayer") == FeatureStatus_Available);
	g_bL4dStatsAvailable = LibraryExists("l4d_stats") && (GetFeatureStatus(FeatureType_Native, "l4dstats_GetClientScore") == FeatureStatus_Available);
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "sourcebans++"))
	{
		g_bSourceBansAvailable = (GetFeatureStatus(FeatureType_Native, "SBPP_BanPlayer") == FeatureStatus_Available);
	}
	else if (StrEqual(name, "l4d_stats"))
	{
		g_bL4dStatsAvailable = (GetFeatureStatus(FeatureType_Native, "l4dstats_GetClientScore") == FeatureStatus_Available);
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "sourcebans++"))
	{
		g_bSourceBansAvailable = false;
	}
	else if (StrEqual(name, "l4d_stats"))
	{
		g_bL4dStatsAvailable = false;
	}
}

bool IsValidHumanPlayer(int client)
{
	return (client > 0 && client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client));
}

bool IsActiveTeamPlayer(int client)
{
	int team = GetClientTeam(client);
	return (team == 2 || team == 3);
}

public Action KickRequest(int client, int args)
{
	if (!IsValidHumanPlayer(client) || !g_hCvarEnableKick.BoolValue)
	{
		return Plugin_Handled;
	}
	if (!IsActiveTeamPlayer(client))
	{
		CPrintToChat(client, "%t", "Vote_BystandersNotAllowedVoteExecute");
		return Plugin_Handled;
	}
	CreateVotekickMenu(client);
	return Plugin_Handled;
}

void CreateVotekickMenu(int client)
{
	Menu menu = new Menu(Menu_Voteskick, MENU_ACTIONS_DEFAULT);
	menu.SetTitle("选择踢出玩家");
	char name[MAX_NAME_LENGTH];
	char useridStr[16];
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidHumanPlayer(i))
		{
			IntToString(GetClientUserId(i), useridStr, sizeof(useridStr));
			GetClientName(i, name, sizeof(name));
			menu.AddItem(useridStr, name, ITEMDRAW_DEFAULT);
		}
	}
	menu.Display(client, 30);
}

public int Menu_Voteskick(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_Select)
	{
		char useridStr[16];
		menu.GetItem(param2, useridStr, sizeof(useridStr));
		int targetUserId = StringToInt(useridStr);
		int target = GetClientOfUserId(targetUserId);
		if (IsValidHumanPlayer(target))
		{
			g_iKickTargetUserId = targetUserId;
			CPrintToChatAll("%t", "Vote_InitiatesVoteKick", param1, target);
			DisplayVoteKickMenu(param1, target);
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

bool DisplayVoteKickMenu(int client, int target)
{
	if (!IsBuiltinVoteInProgress())
	{
		char sBuffer[128];
		g_hVoteKick = CreateBuiltinVote(VoteActionHandler, BuiltinVoteType_Custom_YesNo, BuiltinVoteAction_Cancel | BuiltinVoteAction_VoteEnd | BuiltinVoteAction_End);
		FormatEx(sBuffer, sizeof(sBuffer), "踢出 '%N' ?", target);
		SetBuiltinVoteArgument(g_hVoteKick, sBuffer);
		SetBuiltinVoteInitiator(g_hVoteKick, client);
		SetBuiltinVoteResultCallback(g_hVoteKick, VoteResultHandler);
		DisplayBuiltinVoteToAllNonSpectators(g_hVoteKick, 20);
		FakeClientCommand(client, "Vote Yes");
		CPrintToChatAll("%t", "Vote_InitiatedVote", client);
		return true;
	}
	CPrintToChat(client, "%t", "Vote_AlreadyVoteProgress");
	return false;
}

public Action BanRequest(int client, int args)
{
	if (!IsValidHumanPlayer(client) || !g_hCvarEnableBan.BoolValue)
	{
		return Plugin_Handled;
	}
	int minScore = g_hCvarBanMinScore.IntValue;
	if (g_bL4dStatsAvailable && minScore > 0)
	{
		if (l4dstats_GetClientScore(client) < minScore)
		{
			CPrintToChat(client, "%t", "Vote_NotPreventBanMisusedRequires");
			return Plugin_Handled;
		}
		CPrintToChat(client, "%t", "Vote_UsePowerCautionAbuseBans");
	}
	CreateVoteBanMenu(client);
	return Plugin_Handled;
}

void CreateVoteBanMenu(int client)
{
	Menu menu = new Menu(Menu_VotesBan, MENU_ACTIONS_DEFAULT);
	menu.SetTitle("选择封禁玩家");
	char name[MAX_NAME_LENGTH];
	char useridStr[16];
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidHumanPlayer(i))
		{
			IntToString(GetClientUserId(i), useridStr, sizeof(useridStr));
			GetClientName(i, name, sizeof(name));
			menu.AddItem(useridStr, name, ITEMDRAW_DEFAULT);
		}
	}
	menu.Display(client, 30);
}

public int Menu_VotesBan(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_Select)
	{
		char useridStr[16];
		menu.GetItem(param2, useridStr, sizeof(useridStr));
		int targetUserId = StringToInt(useridStr);
		int target = GetClientOfUserId(targetUserId);
		if (IsValidHumanPlayer(target))
		{
			g_iBanTargetUserId = targetUserId;
			CPrintToChatAll("%t", "Vote_InitiatesVoteBanOneDay", param1, target);
			DisplayVoteBanMenu(param1, target);
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

bool DisplayVoteBanMenu(int client, int target)
{
	if (!IsBuiltinVoteInProgress())
	{
		char sBuffer[128];
		g_hVoteBan = CreateBuiltinVote(VoteActionHandler, BuiltinVoteType_Custom_YesNo, BuiltinVoteAction_Cancel | BuiltinVoteAction_VoteEnd | BuiltinVoteAction_End);
		FormatEx(sBuffer, sizeof(sBuffer), "封禁 '%N' (%d 分钟)?", target, g_hCvarBanMinutes.IntValue);
		SetBuiltinVoteArgument(g_hVoteBan, sBuffer);
		SetBuiltinVoteInitiator(g_hVoteBan, client);
		SetBuiltinVoteResultCallback(g_hVoteBan, VoteResultHandler);
		DisplayBuiltinVoteToAll(g_hVoteBan, 20);
		FakeClientCommand(client, "Vote Yes");
		CPrintToChatAll("%t", "Vote_InitiatedVote", client);
		return true;
	}
	CPrintToChat(client, "%t", "Vote_AlreadyVoteProgress");
	return false;
}

public void VoteActionHandler(Handle vote, BuiltinVoteAction action, int param1, int param2)
{
	switch (action)
	{
		case BuiltinVoteAction_End:
		{
			if (g_hVoteKick == vote)
			{
				g_hVoteKick = null;
			}
			if (g_hVoteBan == vote)
			{
				g_hVoteBan = null;
			}
			delete vote;
		}
		case BuiltinVoteAction_Cancel:
		{
			DisplayBuiltinVoteFail(vote, view_as<BuiltinVoteFailReason>(param1));
		}
	}
}

public void VoteResultHandler(Handle vote, int num_votes, int num_clients, const int[][] client_info, int num_items, const int[][] item_info)
{
	float passRatio = g_hCvarPassRatio.FloatValue;
	for (int i = 0; i < num_items; i++)
	{
		if (item_info[i][BUILTINVOTEINFO_ITEM_INDEX] == BUILTINVOTES_VOTE_YES
			&& float(item_info[i][BUILTINVOTEINFO_ITEM_VOTES]) >= (float(num_votes) * passRatio))
		{
			if (g_hVoteKick == vote)
			{
				int target = GetClientOfUserId(g_iKickTargetUserId);
				if (IsValidHumanPlayer(target))
				{
					DisplayBuiltinVotePass(vote, "投票已完成...");
					KickClient(target, "投票踢出");
					return;
				}
				DisplayBuiltinVoteFail(vote, BuiltinVoteFail_Loses);
				return;
			}
			if (g_hVoteBan == vote)
			{
				int target = GetClientOfUserId(g_iBanTargetUserId);
				if (IsValidHumanPlayer(target))
				{
					int minutes = g_hCvarBanMinutes.IntValue;
					DisplayBuiltinVotePass(vote, "投票已完成...");
					if (g_bSourceBansAvailable && GetFeatureStatus(FeatureType_Native, "SBPP_BanPlayer") == FeatureStatus_Available)
					{
						SBPP_BanPlayer(0, target, minutes, "投票封禁");
					}
					else
					{
						BanClient(target, minutes, BANFLAG_AUTO, "投票封禁", "你已被当前服务器踢出，原因为投票封禁");
					}
					return;
				}
				DisplayBuiltinVoteFail(vote, BuiltinVoteFail_Loses);
				return;
			}
		}
	}
	DisplayBuiltinVoteFail(vote, BuiltinVoteFail_Loses);
}
