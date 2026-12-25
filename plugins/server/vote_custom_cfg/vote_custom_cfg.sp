#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <builtinvotes>
#include <left4dhooks>
#include <colors>
#include <anne_ai_version>
#undef REQUIRE_PLUGIN
#include <confogl>

#define VOTE_DEFAULT_CONFIG "configs/cfgs.txt"
#define VOTE_LOBBY_UNRESERVE_COMMAND "sm_lobby_unreserve"
#define VOTE_LOBBY_UNRESERVE_MESSAGE "删除大厅，允许更多玩家进入"
#define LOBBY_UNRESERVE_TYPE_AUTOMATIC 1

public Plugin myinfo =
{
	name = "Anne Custom Config & Command Vote",
	description = "使用 !vote 投票执行自定义菜单命令或 cfg 配置文件（已从 vote.sp 解耦封禁踢人逻辑，零 SourceBans++ 强依赖）",
	author = "东",
	version = "1.6.0",
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

Handle g_hVote = null;
KeyValues g_hCfgsKV = null;
ConVar g_hVoteFilelocation = null;
char g_sCfg[128];
char g_sVoteFile[128];
Handle g_hDefaultVoteFileTimer = null;
ConVar g_hAnneVersion = null;
int g_iAnneVersionRevision;
int g_iVoteAnneVersionRevision;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("LGO_IsMatchModeLoaded");
	return APLRes_Success;
}

public void OnAllPluginsLoaded()
{
	RestoreDefaultVoteFileIfNoMatchMode();
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "confogl"))
	{
		RestoreDefaultVoteFileIfNoMatchMode();
	}
}

public void OnPluginStart()
{
	LoadTranslations("vote.phrases");
	g_hVoteFilelocation = CreateConVar("votecfgfile", VOTE_DEFAULT_CONFIG, "投票配置文件路径（相对于 addons/sourcemod/ 目录）", FCVAR_NONE);
	g_hVoteFilelocation.GetString(g_sVoteFile, sizeof(g_sVoteFile));
	RegConsoleCmd("sm_vote", VoteRequest, "打开自定义配置与指令投票菜单");
	RegAdminCmd("sm_cancelvote", VoteCancle, ADMFLAG_GENERIC, "管理员终止当前进行中的 BuiltinVotes 投票");
	g_hVoteFilelocation.AddChangeHook(FileLocationChanged);
	ReloadVoteKeyValues();
}

void ReloadVoteKeyValues()
{
	delete g_hCfgsKV;
	g_hCfgsKV = new KeyValues("Cfgs");
	char sBuffer[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, sBuffer, sizeof(sBuffer), "%s", g_sVoteFile);
	if (!g_hCfgsKV.ImportFromFile(sBuffer))
	{
		SetFailState("无法加载投票菜单配置文件: %s", g_sVoteFile);
	}
}

public void FileLocationChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_hVoteFilelocation.GetString(g_sVoteFile, sizeof(g_sVoteFile));
	ReloadVoteKeyValues();
}

public void OnPluginEnd()
{
	delete g_hDefaultVoteFileTimer;
	delete g_hCfgsKV;
}

public void LGO_OnMatchModeUnloaded()
{
	QueueRestoreDefaultVoteFile();
}

public Action VoteCancle(int client, int args)
{
	if (IsBuiltinVoteInProgress())
	{
		CancelBuiltinVote();
		CPrintToChatAll("%t", "Vote_AdministratorCanceledCurrentVote");
		return Plugin_Handled;
	}
	ReplyToCommand(client, "%t", "Vote_NoVoteInProgress");
	return Plugin_Handled;
}

stock bool IsValidClient(int client)
{
	return (client > 0 && client <= MaxClients && IsClientConnected(client) && IsClientInGame(client));
}

stock bool IsPlayer(int client)
{
	int team = GetClientTeam(client);
	return (team == 2 || team == 3);
}

public Action VoteRequest(int client, int args)
{
	if (!client)
	{
		return Plugin_Handled;
	}
	if (IsValidClient(client) && !IsPlayer(client))
	{
		CPrintToChat(client, "%t", "Vote_BystandersNotAllowedVoteExecute");
		return Plugin_Handled;
	}
	if (args > 0)
	{
		char sCfg[128];
		char sBuffer[PLATFORM_MAX_PATH];
		GetCmdArg(1, sCfg, sizeof(sCfg));
		BuildPath(Path_SM, sBuffer, sizeof(sBuffer), "../../cfg/%s", sCfg);
		if (DirExists(sBuffer))
		{
			FindConfigName(sCfg, sBuffer, sizeof(sBuffer));
			if (StartVote(client, sBuffer, sCfg))
			{
				strcopy(g_sCfg, sizeof(g_sCfg), sCfg);
				FakeClientCommand(client, "Vote Yes");
			}
			return Plugin_Handled;
		}
	}
	ShowVoteMenu(client);
	return Plugin_Handled;
}

bool FindConfigName(const char[] cfg, char[] message, int maxlength)
{
	g_hCfgsKV.Rewind();
	if (g_hCfgsKV.GotoFirstSubKey(true))
	{
		while (g_hCfgsKV.JumpToKey(cfg, false))
		{
			if (g_hCfgsKV.GotoNextKey(true))
			{
			}
		}
		g_hCfgsKV.GetString("message", message, maxlength, cfg);
		return true;
	}
	return false;
}

void ShowVoteMenu(int client)
{
	DisplayBuiltinVoteMenu(client);
}

void DisplayBuiltinVoteMenu(int client)
{
	Menu hMenu = new Menu(VoteMenuHandler, MENU_ACTIONS_DEFAULT);
	hMenu.SetTitle("选择:");
	char sBuffer[64];
	g_hCfgsKV.Rewind();
	if (g_hCfgsKV.GotoFirstSubKey(true))
	{
		do
		{
			g_hCfgsKV.GetSectionName(sBuffer, sizeof(sBuffer));
			if (IsLockedAnneWeaponCategory(sBuffer))
				continue;
			if (!AnneAI_IsDynamicDifficultyAvailable() && IsDynamicAiVoteCategory())
				continue;
			hMenu.AddItem(sBuffer, sBuffer, ITEMDRAW_DEFAULT);
		}
		while (g_hCfgsKV.GotoNextKey(true));
	}
	if (ShouldOfferLobbyUnreserveVote())
	{
		hMenu.AddItem(VOTE_LOBBY_UNRESERVE_COMMAND, VOTE_LOBBY_UNRESERVE_MESSAGE, ITEMDRAW_DEFAULT);
	}
	hMenu.Display(client, 20);
}

bool DisplayBuiltinVoteCommandMenu(int client, const char[] category)
{
	if (IsLockedAnneWeaponCategory(category))
	{
		ShowVoteMenu(client);
		return true;
	}
	char sInfo[128];
	char sBuffer[128];
	g_hCfgsKV.Rewind();
	if (g_hCfgsKV.JumpToKey(category, false) && g_hCfgsKV.GotoFirstSubKey(true))
	{
		Menu hMenu = new Menu(ConfigsMenuHandler, MENU_ACTIONS_DEFAULT);
		FormatEx(sBuffer, sizeof(sBuffer), "选择 %s :", category);
		hMenu.SetTitle(sBuffer);
		do
		{
			g_hCfgsKV.GetSectionName(sInfo, sizeof(sInfo));
			g_hCfgsKV.GetString("message", sBuffer, sizeof(sBuffer), "");
			if (IsDynamicAiVoteCommand(sInfo) && !AnneAI_IsDynamicDifficultyAvailable())
				continue;
			int itemStyle = ITEMDRAW_DEFAULT;
			if (!IsWeaponVoteAllowed(sInfo)
				|| (AnneAI_IsArchivedVersion() && IsAiVoteCommand(sInfo))
				|| (L4D_HasAnySurvivorLeftSafeArea() && IsRestartMapVoteCommand(sInfo)))
			{
				itemStyle = ITEMDRAW_DISABLED;
			}
			hMenu.AddItem(sInfo, sBuffer, itemStyle);
		}
		while (g_hCfgsKV.GotoNextKey(true));
		if (hMenu.ItemCount == 0)
		{
			delete hMenu;
			CPrintToChat(client, "%t", "Vote_DynamicAiUnavailable");
			ShowVoteMenu(client);
			return true;
		}
		hMenu.Display(client, 20);
		return true;
	}
	return false;
}

public int VoteMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_Select)
	{
		char sInfo[128];
		menu.GetItem(param2, sInfo, sizeof(sInfo));
		HandleVoteCategorySelected(param1, sInfo);
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

public int ConfigsMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_Select)
	{
		char sInfo[128];
		char sBuffer[128];
		int style;
		menu.GetItem(param2, sInfo, sizeof(sInfo), style, sBuffer, sizeof(sBuffer));
		HandleVoteCommandSelected(param1, sInfo, sBuffer);
	}
	else if (action == MenuAction_Cancel)
	{
		if (param2 == MenuCancel_ExitBack && IsValidClient(param1))
		{
			ShowVoteMenu(param1);
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void HandleVoteCategorySelected(int client, const char[] category)
{
	if (StrEqual(category, VOTE_LOBBY_UNRESERVE_COMMAND, false))
	{
		HandleVoteCommandSelected(client, VOTE_LOBBY_UNRESERVE_COMMAND, VOTE_LOBBY_UNRESERVE_MESSAGE);
		return;
	}
	if (!DisplayBuiltinVoteCommandMenu(client, category))
	{
		CPrintToChat(client, "%t", "Vote_NoRelatedFilesExist");
		ShowVoteMenu(client);
	}
}

bool ShouldOfferLobbyUnreserveVote()
{
	ConVar unreserveType = FindConVar("l4d2_lmm_unreserve_type");
	return unreserveType != null && unreserveType.IntValue != LOBBY_UNRESERVE_TYPE_AUTOMATIC;
}

void HandleVoteCommandSelected(int client, const char[] command, const char[] message)
{
	if (IsDelegatedClientMenuCommand(command))
	{
		FakeClientCommand(client, "%s", command);
		return;
	}
	if (StartVote(client, message, command))
	{
		FakeClientCommand(client, "Vote Yes");
	}
	else
	{
		ShowVoteMenu(client);
	}
}

bool IsDelegatedClientMenuCommand(const char[] command)
{
	return StrEqual(command, "sm_spawnvote", false)
		|| StrEqual(command, "sm_sivote", false)
		|| StrEqual(command, "sm刷特", false)
		|| StrEqual(command, "sm_votekick", false)
		|| StrEqual(command, "sm_voteban", false);
}

void QueueRestoreDefaultVoteFile()
{
	if (g_hDefaultVoteFileTimer != null)
	{
		return;
	}
	g_hDefaultVoteFileTimer = CreateTimer(0.2, Timer_RestoreDefaultVoteFile, _, TIMER_FLAG_NO_MAPCHANGE);
}

Action Timer_RestoreDefaultVoteFile(Handle timer)
{
	g_hDefaultVoteFileTimer = null;
	RestoreDefaultVoteFileIfNoMatchMode();
	return Plugin_Stop;
}

void RestoreDefaultVoteFileIfNoMatchMode()
{
	if (IsConfoglMatchModeLoaded())
	{
		return;
	}
	RestoreDefaultVoteFile();
}

bool IsConfoglMatchModeLoaded()
{
	if (GetFeatureStatus(FeatureType_Native, "LGO_IsMatchModeLoaded") != FeatureStatus_Available)
	{
		return false;
	}
	return LGO_IsMatchModeLoaded();
}

void RestoreDefaultVoteFile()
{
	if (g_hVoteFilelocation == null)
	{
		return;
	}
	char currentFile[128];
	g_hVoteFilelocation.GetString(currentFile, sizeof(currentFile));
	if (StrEqual(currentFile, VOTE_DEFAULT_CONFIG, false))
	{
		return;
	}
	g_hVoteFilelocation.RestoreDefault();
}

bool IsRestartMapVoteCommand(const char[] command)
{
	char sCommand[128];
	strcopy(sCommand, sizeof(sCommand), command);
	TrimString(sCommand);
	return StrEqual(sCommand, "sm_restartmap", false);
}

bool IsLockedAnneWeaponCategory(const char[] category)
{
	return StrEqual(category, "武器配置") && StrEqual(g_sVoteFile, "configs/annehappy.txt", false)
		&& !AnneAI_UsesLegacyWeaponRules();
}

bool IsAnneWeaponVoteCommand(const char[] command)
{
	return StrContains(command, "sm_cvar ZonemodWeapon ", false) == 0
		&& StrEqual(g_sVoteFile, "configs/annehappy.txt", false);
}

bool IsWeaponVoteAllowed(const char[] command)
{
	if (!IsAnneWeaponVoteCommand(command))
		return true;
	if (!AnneAI_UsesLegacyWeaponRules())
		return false;
	if (!StrEqual(command, "sm_cvar ZonemodWeapon 2", false))
		return true;

	ConVar limit = FindConVar("l4d_infected_limit");
	return limit != null && limit.IntValue >= 10;
}

bool IsDynamicAiVoteCommand(const char[] command)
{
	char name[64];
	BreakString(command, name, sizeof(name));
	return StrEqual(name, "sm_aidiff", false) || StrEqual(name, "sm_aidiff_reload", false);
}

bool IsAiVoteCommand(const char[] command)
{
	if (IsDynamicAiVoteCommand(command))
		return true;

	char name[64];
	char target[128];
	int next = BreakString(command, name, sizeof(name));
	if (StrContains(name, "ai_", false) == 0)
		return true;
	if (next == -1)
		return false;
	BreakString(command[next], target, sizeof(target));
	if (StrEqual(name, "sm_cvar", false))
		return StrContains(target, "ai_", false) == 0
			|| StrContains(target, "ah_ai_dynamic_", false) == 0;
	return StrEqual(name, "exec", false)
		&& (StrEqual(target, "vote/Consume_on.cfg", false)
			|| StrEqual(target, "vote/Consume_off.cfg", false));
}

bool IsDynamicAiVoteCategory()
{
	if (!g_hCfgsKV.GotoFirstSubKey(true))
		return false;
	bool dynamicOnly = true;
	char command[128];
	do
	{
		g_hCfgsKV.GetSectionName(command, sizeof(command));
		if (!IsDynamicAiVoteCommand(command))
			dynamicOnly = false;
	}
	while (g_hCfgsKV.GotoNextKey(true));
	g_hCfgsKV.GoBack();
	return dynamicOnly;
}

bool IsAiVoteAllowed(const char[] command, int client = 0)
{
	if (AnneAI_IsArchivedVersion() && IsAiVoteCommand(command))
	{
		if (client > 0)
			CPrintToChat(client, "%t", "Vote_ArchivedAiPreset");
		return false;
	}
	if (IsDynamicAiVoteCommand(command) && !AnneAI_IsDynamicDifficultyAvailable())
	{
		if (client > 0)
			CPrintToChat(client, "%t", "Vote_DynamicAiUnavailable");
		return false;
	}
	return true;
}

void RefreshAnneVersionHook()
{
	if (g_hAnneVersion != null)
		return;
	g_hAnneVersion = FindConVar("AnnePluginVersion");
	if (g_hAnneVersion != null)
		g_hAnneVersion.AddChangeHook(OnAnneVersionChanged);
}

void OnAnneVersionChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_iAnneVersionRevision++;
}

bool StartVote(int client, const char[] cfgname, const char[] command)
{
	if (!IsWeaponVoteAllowed(command) || !IsAiVoteAllowed(command, client))
		return false;

	if (L4D_HasAnySurvivorLeftSafeArea() && IsRestartMapVoteCommand(command))
	{
		CPrintToChat(client, "%t", "Vote_CannotVoteResetCurrentMap");
		return false;
	}

	if (!IsBuiltinVoteInProgress())
	{
		char sBuffer[64];
		RefreshAnneVersionHook();
		strcopy(g_sCfg, sizeof(g_sCfg), command);
		g_iVoteAnneVersionRevision = g_iAnneVersionRevision;
		g_hVote = CreateBuiltinVote(VoteActionHandler, BuiltinVoteType_Custom_YesNo, BuiltinVoteAction_Cancel | BuiltinVoteAction_VoteEnd | BuiltinVoteAction_End);
		FormatEx(sBuffer, sizeof(sBuffer), "执行 '%s' ?", cfgname);
		SetBuiltinVoteArgument(g_hVote, sBuffer);
		SetBuiltinVoteInitiator(g_hVote, client);
		SetBuiltinVoteResultCallback(g_hVote, VoteResultHandler);
		DisplayBuiltinVoteToAllNonSpectators(g_hVote, 20);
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
			if (g_hVote == vote)
			{
				g_hVote = null;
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
	for (int i = 0; i < num_items; i++)
	{
		if (item_info[i][BUILTINVOTEINFO_ITEM_INDEX] == BUILTINVOTES_VOTE_YES)
		{
			if (item_info[i][BUILTINVOTEINFO_ITEM_VOTES] >= (num_votes * 0.6))
			{
				if (g_hVote == vote)
				{
					if (IsAnneWeaponVoteCommand(g_sCfg) && (!IsWeaponVoteAllowed(g_sCfg)
						|| g_iVoteAnneVersionRevision != g_iAnneVersionRevision))
					{
						DisplayBuiltinVoteFail(vote, BuiltinVoteFail_Loses);
						return;
					}
					if (!IsAiVoteAllowed(g_sCfg)
						|| (IsAiVoteCommand(g_sCfg) && g_iVoteAnneVersionRevision != g_iAnneVersionRevision))
					{
						DisplayBuiltinVoteFail(vote, BuiltinVoteFail_Loses);
						CPrintToChatAll("%t", "Vote_AiSettingsChanged");
						return;
					}
					DisplayBuiltinVotePass(vote, "文件正在加载...");
					ServerCommand("%s", g_sCfg);
					return;
				}
			}
		}
	}
	DisplayBuiltinVoteFail(vote, BuiltinVoteFail_Loses);
}
