#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <colors>
#include <left4dhooks>
#undef REQUIRE_PLUGIN
#include <infected_control>

native bool AnneSteamAuth_IsClientBlocked(int client);

#define PLUGIN_VERSION "2.0.0"
#define IsValidClient(%1)		(1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define IsValidAliveClient(%1)	(1 <= (%1) <= MaxClients && IsClientInGame(%1) && IsPlayerAlive(%1))
#define ANNE_INFECTED_ENFORCE_INTERVAL 10.0
#define TEAM_SPECTATOR 1
#define TEAM_SURVIVOR_ID 2
#define TEAM_INFECTED 3
#define OBS_MODE_IN_EYE 4
#define OBS_MODE_CHASE 5
#define ZC_TANK 8

public Plugin myinfo =
{
	name = "Anne Join & Team Switcher",
	author = "东 (Decoupled for L4d2_plugins)",
	description = "Pure survivor/spectator/infected team switching and smart watched-bot takeover with zero DB/Web/SteamWorks dependencies.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

bool g_bInfectedControlAvailable = false;
Handle g_hAwayTimer[MAXPLAYERS + 1];
ConVar hCvarEnableInf;
ConVar hCvarAwayDelay;
ConVar hCvarTraitorEnable;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("AnneSteamAuth_IsClientBlocked");
	MarkNativeAsOptional("InfectedControl_IsTraitorClient");
	MarkNativeAsOptional("InfectedControl_IsTraitorModeEnabled");
	MarkNativeAsOptional("InfectedControl_IsTraitorRegistered");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("join.phrases");

	hCvarEnableInf = CreateConVar("join_enable_inf", "1", "是否允许玩家手动加入特感阵营 (0=禁止, 1=允许)", FCVAR_NONE, true, 0.0, true, 1.0);
	hCvarAwayDelay = CreateConVar("join_away_delay", "3.0", "生还者执行 !away/!s 进入旁观前的延迟秒数 (0=立即切换)", FCVAR_NONE, true, 0.0, true, 15.0);

	RegConsoleCmd("sm_away", AFKTurnClientToSpe, "Switch to spectator after safe delay");
	RegConsoleCmd("sm_afk", AFKTurnClientToSpe, "Switch to spectator after safe delay");
	RegConsoleCmd("sm_spec", AFKTurnClientToSpe, "Switch to spectator after safe delay");
	RegConsoleCmd("sm_s", AFKTurnClientToSpe, "Switch to spectator after safe delay");

	RegConsoleCmd("sm_joininfected", TurnClientToInfected, "Join infected team");
	RegConsoleCmd("sm_team3", TurnClientToInfected, "Join infected team");
	RegConsoleCmd("sm_inf", TurnClientToInfected, "Join infected team");
	RegConsoleCmd("sm_infected", TurnClientToInfected, "Join infected team");
	RegConsoleCmd("sm_zombie", TurnClientToInfected, "Join infected team");

	RegConsoleCmd("sm_join", TurnClientToSurvivors, "Join survivor team or take over watched bot");
	RegConsoleCmd("sm_jg", TurnClientToSurvivors, "Join survivor team or take over watched bot");
	RegConsoleCmd("sm_team2", TurnClientToSurvivors, "Join survivor team or take over watched bot");
	RegConsoleCmd("sm_joingame", TurnClientToSurvivors, "Join survivor team or take over watched bot");
	RegConsoleCmd("sm_survivor", TurnClientToSurvivors, "Join survivor team or take over watched bot");
	RegConsoleCmd("sm_getbot", Command_GetBotMenu, "Choose a free survivor bot to take over");

	AddCommandListener(Command_JoinTeamGuard, "jointeam");
	AddCommandListener(Command_ChooseTeamGuard, "chooseteam");

	HookEvent("player_team", Event_PlayerTeam);
	CreateTimer(ANNE_INFECTED_ENFORCE_INTERVAL, Timer_EnforceAnneInfectedTeam, _, TIMER_REPEAT);
}

public void OnAllPluginsLoaded()
{
	g_bInfectedControlAvailable = LibraryExists("infected_control");
	RefreshTraitorEnableConVar();
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "infected_control"))
	{
		g_bInfectedControlAvailable = true;
		RefreshTraitorEnableConVar();
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "infected_control"))
	{
		g_bInfectedControlAvailable = false;
		hCvarTraitorEnable = null;
	}
}

public void OnMapEnd()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		CancelAwayTimer(client);
	}
}

public void OnClientPutInServer(int client)
{
	if (client > 0 && IsClientConnected(client) && !IsFakeClient(client) && ShouldRestrictInfectedTeam())
	{
		CreateTimer(3.0, Timer_CheckInfectedCleanup, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public void OnClientDisconnect(int client)
{
	if (1 <= client <= MaxClients)
	{
		CancelAwayTimer(client);
	}
}

bool IsClientBlockedBySteamAuthGuard(int client)
{
	return LibraryExists("anne_steam_auth_guard")
		&& GetFeatureStatus(FeatureType_Native, "AnneSteamAuth_IsClientBlocked") == FeatureStatus_Available
		&& AnneSteamAuth_IsClientBlocked(client);
}

public Action Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
	int target = GetClientOfUserId(event.GetInt("userid"));
	int team = event.GetInt("team");
	bool disconnect = event.GetBool("disconnect");

	if (IsValidPlayer(target) && event.GetInt("oldteam") != team)
	{
		CancelAwayTimer(target);
	}

	if (IsValidPlayer(target) && !disconnect && team == TEAM_INFECTED && ShouldRestrictInfectedTeam())
	{
		if (IsFakeClient(target))
			return Plugin_Handled;

		if (!IsProtectedInfectedControlTraitor(target))
			MoveClientToSpectator(target, true, true);

		CreateTimer(0.1, Timer_CheckInfectedCleanup, GetClientUserId(target), TIMER_FLAG_NO_MAPCHANGE);
	}
	return Plugin_Continue;
}

public Action Timer_CheckInfectedCleanup(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (client <= 0 || IsProtectedInfectedControlTraitor(client))
		return Plugin_Stop;

	if (IsValidPlayerInTeam(client, TEAM_INFECTED))
		MoveClientToSpectator(client, true, true);
	return Plugin_Stop;
}

public Action Timer_EnforceAnneInfectedTeam(Handle timer)
{
	if (!IsAnneManagedMode() || !ShouldRestrictInfectedTeam())
		return Plugin_Continue;

	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsValidClient(client)
			|| IsFakeClient(client)
			|| GetClientTeam(client) != TEAM_INFECTED
			|| IsProtectedInfectedControlTraitor(client))
		{
			continue;
		}
		MoveClientToSpectator(client, true, true);
	}
	return Plugin_Continue;
}

public Action AFKTurnClientToSpe(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return Plugin_Handled;

	if (GetClientTeam(client) == TEAM_SPECTATOR)
		return Plugin_Handled;

	if (IsPinned(client))
	{
		CancelAwayTimer(client);
		CPrintToChat(client, "%t", "Join_AwayPinned");
		return Plugin_Handled;
	}

	if (IsGettingUp(client))
	{
		CancelAwayTimer(client);
		CPrintToChat(client, "%t", "Join_AwayGettingUp");
		return Plugin_Handled;
	}

	float delay = hCvarAwayDelay.FloatValue;
	if (delay <= 0.0)
	{
		MoveClientToSpectator(client, false, IsAnneManagedMode());
		return Plugin_Handled;
	}

	if (g_hAwayTimer[client] != null)
	{
		CPrintToChat(client, "%t", "Join_AwayPending");
		return Plugin_Handled;
	}

	g_hAwayTimer[client] = CreateTimer(delay, Timer_MoveClientToSpectator, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	CPrintToChat(client, "%t", "Join_AwayScheduled");
	return Plugin_Handled;
}

public Action Timer_MoveClientToSpectator(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (client <= 0)
		return Plugin_Stop;

	g_hAwayTimer[client] = null;
	if (!IsValidClient(client))
		return Plugin_Stop;

	if (IsPinned(client))
	{
		CPrintToChat(client, "%t", "Join_AwayPinned");
		return Plugin_Stop;
	}

	if (IsGettingUp(client))
	{
		CPrintToChat(client, "%t", "Join_AwayGettingUp");
		return Plugin_Stop;
	}

	MoveClientToSpectator(client, false, IsAnneManagedMode());
	return Plugin_Stop;
}

bool CancelAwayTimer(int client)
{
	if (g_hAwayTimer[client] == null)
		return false;

	delete g_hAwayTimer[client];
	g_hAwayTimer[client] = null;
	return true;
}

public Action TurnClientToInfected(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return Plugin_Handled;

	if (IsClientBlockedBySteamAuthGuard(client))
	{
		CPrintToChat(client, "%t", "Join_SteamAuthPending");
		return Plugin_Handled;
	}

	if (IsTraitorModeEnabled())
	{
		PrintTraitorTeamJoinBlocked(client);
		return Plugin_Handled;
	}

	if (!IsInfectTeamFull() && hCvarEnableInf.BoolValue)
	{
		ClientCommand(client, "jointeam infected");
	}
	return Plugin_Handled;
}

void EnsureMinimumSurvivorBots()
{
	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetClientTeam(i) == TEAM_SURVIVOR_ID)
			count++;
	}
	ConVar cvLimit = FindConVar("survivor_limit");
	int limit = cvLimit != null ? cvLimit.IntValue : 4;
	for (; count < limit; count++)
	{
		ServerCommand("sb_add");
	}
}

public Action TurnClientToSurvivors(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client) || IsClientInKickQueue(client))
		return Plugin_Handled;

	if (CancelAwayTimer(client))
	{
		CPrintToChat(client, "%t", "Join_AwayCancelled");
		return Plugin_Handled;
	}

	if (IsClientBlockedBySteamAuthGuard(client))
	{
		CPrintToChat(client, "%t", "Join_SteamAuthPending");
		return Plugin_Handled;
	}

	if (IsSurvivor(client))
		return Plugin_Handled;

	if (GetClientTeam(client) == TEAM_SPECTATOR)
	{
		int bot = FindSurvivorJoinBot(client);
		if (bot == 0)
			CPrintToChat(client, "%t", "Join_NoAvailableSurvivorBot");
		else if (!TakeOverSurvivorJoinBot(client, bot) && IsValidPlayerInTeam(client, TEAM_SPECTATOR))
			CPrintToChat(client, "%t", "Join_SurvivorBotTakeoverFailed");
		return Plugin_Handled;
	}

	EnsureMinimumSurvivorBots();
	if (!IsSurvivorTeamFull())
	{
		ReturnControlledInfectedToBot(client);
		ClientCommand(client, "jointeam survivor");
	}
	return Plugin_Handled;
}

public Action Command_GetBotMenu(int client, int args)
{
	if (!IsValidClient(client) || IsFakeClient(client))
		return Plugin_Handled;

	if (IsClientBlockedBySteamAuthGuard(client))
	{
		CPrintToChat(client, "%t", "Join_SteamAuthPending");
		return Plugin_Handled;
	}

	if (IsSurvivorTeamFull())
	{
		CPrintToChat(client, "%t", "Join_NoAvailableSurvivorBot");
		return Plugin_Handled;
	}

	Menu menu = new Menu(SwitchBotMenuHandler);
	menu.SetTitle("选择要接管的生还者 Bot:");
	char useridStr[12], botName[MAX_NAME_LENGTH];
	for (int bot = 1; bot <= MaxClients; bot++)
	{
		if (CanAssignSurvivorBot(client, bot))
		{
			IntToString(GetClientUserId(bot), useridStr, sizeof(useridStr));
			GetClientName(bot, botName, sizeof(botName));
			menu.AddItem(useridStr, botName);
		}
	}

	if (menu.ItemCount == 0)
	{
		delete menu;
		CPrintToChat(client, "%t", "Join_NoAvailableSurvivorBot");
		return Plugin_Handled;
	}

	menu.ExitButton = true;
	menu.Display(client, 20);
	return Plugin_Handled;
}

public int SwitchBotMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_End)
	{
		delete menu;
	}
	else if (action == MenuAction_Select && IsValidClient(client) && !IsFakeClient(client))
	{
		char useridStr[12];
		if (!menu.GetItem(item, useridStr, sizeof(useridStr)))
			return 0;
		int bot = GetClientOfUserId(StringToInt(useridStr));
		if (bot <= 0 || !CanAssignSurvivorBot(client, bot))
		{
			CPrintToChat(client, "%t", "Join_NoAvailableSurvivorBot");
			return 0;
		}
		if (GetClientTeam(client) != TEAM_SPECTATOR)
		{
			MoveClientToSpectator(client, false, IsAnneManagedMode());
		}
		if (!TakeOverSurvivorJoinBot(client, bot) && IsValidPlayerInTeam(client, TEAM_SPECTATOR))
		{
			CPrintToChat(client, "%t", "Join_SurvivorBotTakeoverFailed");
		}
	}
	return 0;
}

int FindSurvivorJoinBot(int client)
{
	int watched = 0;
	int observerMode = GetEntProp(client, Prop_Send, "m_iObserverMode");
	if (observerMode == OBS_MODE_IN_EYE || observerMode == OBS_MODE_CHASE)
		watched = GetEntPropEnt(client, Prop_Send, "m_hObserverTarget");

	int bots[MAXPLAYERS + 1], count = 0, humans = 0;
	for (int candidate = 1; candidate <= MaxClients; candidate++)
	{
		if (!IsSurvivor(candidate))
			continue;
		if (!IsFakeClient(candidate))
			humans++;
		else if (CanAssignSurvivorBot(client, candidate))
			bots[count++] = candidate;
	}

	ConVar cvLimit = FindConVar("survivor_limit");
	int limit = cvLimit != null ? cvLimit.IntValue : 4;
	if (humans >= limit)
		return 0;
	if (CanAssignSurvivorBot(client, watched))
		return watched;
	return count > 0 ? bots[GetRandomInt(0, count - 1)] : 0;
}

bool TakeOverSurvivorJoinBot(int client, int bot)
{
	int userid = GetClientUserId(client);
	int botId = GetClientUserId(bot);
	int previousBot = L4D_GetBotOfIdlePlayer(client);
	int previousBotId = previousBot > 0 ? GetClientUserId(previousBot) : 0;
	int observer = GetEntPropEnt(client, Prop_Send, "m_hObserverTarget");
	int observerRef = observer > 0 ? EntIndexToEntRef(observer) : INVALID_ENT_REFERENCE;

	if (AssignSurvivorBot(client, botId) && ResumeIdleCharacter(client, botId))
		return true;

	client = GetClientOfUserId(userid);
	if (!IsValidPlayerInTeam(client, TEAM_SPECTATOR))
		return false;

	if (previousBotId != botId)
	{
		bot = GetClientOfUserId(botId);
		if (IsSurvivor(bot) && IsFakeClient(bot) && L4D_GetIdlePlayerOfBot(bot) == client)
			SetEntProp(bot, Prop_Send, "m_humanSpectatorUserID", 0);
		if (previousBotId > 0)
			AssignSurvivorBot(client, previousBotId);
	}
	SetEntPropEnt(client, Prop_Send, "m_hObserverTarget", EntRefToEntIndex(observerRef));
	return false;
}

bool CanAssignSurvivorBot(int client, int bot)
{
	if (!IsSurvivor(bot) || !IsFakeClient(bot) || !IsPlayerAlive(bot)
		|| GetClientHealth(bot) < 1 || IsClientInKickQueue(bot)
		|| !HasEntProp(bot, Prop_Send, "m_humanSpectatorUserID"))
		return false;

	int owner = L4D_GetIdlePlayerOfBot(bot);
	return owner <= 0 || owner == client;
}

bool AssignSurvivorBot(int client, int botId)
{
	int bot = GetClientOfUserId(botId);
	if (!IsValidPlayerInTeam(client, TEAM_SPECTATOR) || !CanAssignSurvivorBot(client, bot))
		return false;

	if (L4D_GetIdlePlayerOfBot(bot) != client)
	{
		ReleaseSurvivorBotOwnership(client);
		SetEntProp(bot, Prop_Send, "m_humanSpectatorUserID", 0);
		L4D_SetHumanSpec(bot, client);
		if (L4D_GetIdlePlayerOfBot(bot) != client)
			return false;
	}

	SetEntPropEnt(client, Prop_Send, "m_hObserverTarget", bot);
	return true;
}

bool ResumeIdleCharacter(int client, int botId)
{
	if (!IsValidPlayerInTeam(client, TEAM_SPECTATOR))
		return false;

	int bot = L4D_GetBotOfIdlePlayer(client);
	if (bot <= 0 || GetClientUserId(bot) != botId || IsClientInKickQueue(bot))
		return false;

	int character = GetEntProp(bot, Prop_Send, "m_survivorCharacter");
	char model[PLATFORM_MAX_PATH];
	GetClientModel(bot, model, sizeof(model));

	L4D_TakeOverBot(client);
	if (!IsSurvivor(client) || !IsPlayerAlive(client))
		return false;

	if (model[0] != '\0' && StrContains(model, "models/infected/", false) == -1)
	{
		char current[PLATFORM_MAX_PATH];
		GetClientModel(client, current, sizeof(current));
		if (!StrEqual(current, model, false))
		{
			if (!IsModelPrecached(model))
				PrecacheModel(model, true);
			SetEntityModel(client, model);
		}
	}
	if (character >= 0 && character < 8 && GetEntProp(client, Prop_Send, "m_survivorCharacter") != character)
		SetEntProp(client, Prop_Send, "m_survivorCharacter", character);

	return true;
}

void MoveClientToSpectator(int client, bool forcedTeamCleanup = false, bool preserveControlledInfected = false)
{
	if (!IsValidClient(client))
		return;

	int userid = GetClientUserId(client);
	ReleaseSurvivorBotOwnership(client);

	if (GetClientTeam(client) == TEAM_INFECTED && IsPlayerAlive(client))
	{
		int zombieClass = GetEntProp(client, Prop_Send, "m_zombieClass");
		bool isTank = zombieClass == ZC_TANK;
		bool isMaterialized = !GetEntProp(client, Prop_Send, "m_isGhost", 1);

		if (isTank && !forcedTeamCleanup && !IsAnneManagedMode())
			return;

		if (isTank || (preserveControlledInfected && isMaterialized))
			L4D_ReplaceWithBot(client);
	}

	ChangeClientTeam(client, TEAM_SPECTATOR);
	ReleaseSurvivorBotOwnership(client);
	CreateTimer(0.1, Timer_ReleaseSurvivorBotOwnership, userid, TIMER_FLAG_NO_MAPCHANGE);
}

void ReturnControlledInfectedToBot(int client)
{
	if (!IsAnneManagedMode()
		|| !IsValidClient(client)
		|| GetClientTeam(client) != TEAM_INFECTED
		|| !IsPlayerAlive(client)
		|| GetEntProp(client, Prop_Send, "m_isGhost", 1))
	{
		return;
	}
	L4D_ReplaceWithBot(client);
}

public Action Timer_ReleaseSurvivorBotOwnership(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if (IsValidClient(client))
		ReleaseSurvivorBotOwnership(client);
	return Plugin_Stop;
}

void ReleaseSurvivorBotOwnership(int client)
{
	int userid = GetClientUserId(client);
	for (int bot = 1; bot <= MaxClients; bot++)
	{
		if (!IsClientInGame(bot)
			|| !IsFakeClient(bot)
			|| !HasEntProp(bot, Prop_Send, "m_humanSpectatorUserID")
			|| GetEntProp(bot, Prop_Send, "m_humanSpectatorUserID") != userid)
		{
			continue;
		}
		SetEntProp(bot, Prop_Send, "m_humanSpectatorUserID", 0);
	}
}

bool IsAnneMode()
{
	ConVar readyCfgName = FindConVar("l4d_ready_cfg_name");
	if (readyCfgName == null)
		return false;

	char cfgName[128];
	readyCfgName.GetString(cfgName, sizeof(cfgName));
	return StrContains(cfgName, "AnneHappy", false) != -1
		|| StrContains(cfgName, "AnneCoop", false) != -1
		|| StrContains(cfgName, "AnneRealism", false) != -1
		|| StrContains(cfgName, "AnneMutation4", false) != -1
		|| StrContains(cfgName, "AllCharger", false) != -1
		|| StrContains(cfgName, "1vHunters", false) != -1
		|| StrContains(cfgName, "WitchParty", false) != -1
		|| StrContains(cfgName, "Alone", false) != -1;
}

bool IsProtectedInfectedControlTraitor(int client)
{
	if (!IsTraitorModeEnabled())
		return false;

	return g_bInfectedControlAvailable
		&& GetFeatureStatus(FeatureType_Native, "InfectedControl_IsTraitorClient") == FeatureStatus_Available
		&& IsValidClient(client)
		&& InfectedControl_IsTraitorClient(client);
}

bool IsTraitorModeEnabled()
{
	if (!g_bInfectedControlAvailable)
		return false;

	if (GetFeatureStatus(FeatureType_Native, "InfectedControl_IsTraitorModeEnabled") == FeatureStatus_Available)
		return InfectedControl_IsTraitorModeEnabled();

	return hCvarTraitorEnable != null && hCvarTraitorEnable.BoolValue;
}

void RefreshTraitorEnableConVar()
{
	hCvarTraitorEnable = g_bInfectedControlAvailable ? FindConVar("inf_traitor_enable") : null;
}

bool IsRegisteredInfectedControlTraitor(int client)
{
	return g_bInfectedControlAvailable
		&& GetFeatureStatus(FeatureType_Native, "InfectedControl_IsTraitorRegistered") == FeatureStatus_Available
		&& IsValidClient(client)
		&& InfectedControl_IsTraitorRegistered(client);
}

bool ShouldRestrictInfectedTeam()
{
	return !hCvarEnableInf.BoolValue || IsTraitorModeEnabled();
}

bool IsAnneManagedMode()
{
	return g_bInfectedControlAvailable || IsAnneMode();
}

void PrintTraitorTeamJoinBlocked(int client)
{
	if (GetFeatureStatus(FeatureType_Native, "InfectedControl_IsTraitorRegistered") != FeatureStatus_Available)
	{
		CPrintToChat(client, "%t", "Join_TraitorStateSynchronizing");
		return;
	}
	if (IsRegisteredInfectedControlTraitor(client))
		CPrintToChat(client, "%t", "Join_TraitorTeamManagedAutomatically");
	else
		CPrintToChat(client, "%t", "Join_TraitorRegistrationRequired");
}

public Action Command_JoinTeamGuard(int client, const char[] command, int args)
{
	char arg[32];
	GetCmdArg(1, arg, sizeof(arg));
	if (IsClientBlockedBySteamAuthGuard(client) && !StrEqual(arg, "spectator", false) && !StrEqual(arg, "1"))
	{
		CPrintToChat(client, "%t", "Join_SteamAuthPending");
		return Plugin_Handled;
	}
	if (IsTraitorModeEnabled() && (StrEqual(arg, "infected", false) || StrEqual(arg, "3")))
	{
		if (IsValidClient(client))
			PrintTraitorTeamJoinBlocked(client);
		return Plugin_Handled;
	}
	if (!hCvarEnableInf.BoolValue && (!StrEqual(arg, "survivor", false) || IsSurvivorTeamFull()))
	{
		return Plugin_Handled;
	}
	return Plugin_Continue;
}

public Action Command_ChooseTeamGuard(int client, const char[] command, int args)
{
	if (IsClientBlockedBySteamAuthGuard(client))
	{
		CPrintToChat(client, "%t", "Join_SteamAuthPending");
		return Plugin_Handled;
	}
	return hCvarEnableInf.BoolValue ? Plugin_Continue : Plugin_Handled;
}

bool IsInfectTeamFull()
{
	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetClientTeam(i) == TEAM_INFECTED)
			count++;
	}
	ConVar cvMaxZombies = FindConVar("z_max_player_zombies");
	int limit = cvMaxZombies != null ? cvMaxZombies.IntValue : 4;
	return count >= limit;
}

bool IsSurvivorTeamFull()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && GetClientTeam(i) == TEAM_SURVIVOR_ID && IsPlayerAlive(i) && IsFakeClient(i))
			return false;
	}
	return true;
}

bool IsSurvivor(int client)
{
	return client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == TEAM_SURVIVOR_ID;
}

bool IsValidPlayerInTeam(int client, int team)
{
	return IsValidPlayer(client) && GetClientTeam(client) == team;
}

bool IsValidPlayer(int client)
{
	return client >= 1 && client <= MaxClients && IsClientConnected(client) && IsClientInGame(client);
}

bool IsGettingUp(int client)
{
	if (!IsSurvivor(client) || !IsPlayerAlive(client))
		return false;

	PlayerAnimState anim = PlayerAnimState.FromPlayer(client);
	if (anim.m_bIsPouncedOn || anim.m_bIsHitByCharger || anim.m_bIsPounded
		|| anim.m_bIsSlammedIntoWall || anim.m_bIsSlammedIntoGround || anim.m_bIsPunchedByTank)
		return true;

	switch (anim.GetMainActivity())
	{
		case L4D2_ACT_TERROR_POUNCED_TO_STAND,
			L4D2_ACT_TERROR_HIT_BY_TANKPUNCH,
			L4D2_ACT_TERROR_IDLE_FALL_FROM_TANKPUNCH,
			L4D2_ACT_TERROR_TANKPUNCH_LAND,
			L4D2_ACT_TERROR_HIT_BY_CHARGER,
			L4D2_ACT_TERROR_IDLE_FALL_FROM_CHARGERHIT,
			L4D2_ACT_TERROR_CHARGERHIT_LAND_SLOW,
			L4D2_ACT_TERROR_CHARGER_PUMMELED,
			L4D2_ACT_TERROR_SLAMMED_WALL,
			L4D2_ACT_TERROR_SLAMMED_GROUND:
			return true;
	}
	return false;
}

bool IsPinned(int client)
{
	if (!IsSurvivor(client))
		return false;
	if (GetEntPropEnt(client, Prop_Send, "m_tongueOwner") > 0) return true;
	if (GetEntPropEnt(client, Prop_Send, "m_pounceAttacker") > 0) return true;
	if (GetEntPropEnt(client, Prop_Send, "m_carryAttacker") > 0) return true;
	if (GetEntPropEnt(client, Prop_Send, "m_pummelAttacker") > 0) return true;
	if (GetEntPropEnt(client, Prop_Send, "m_jockeyAttacker") > 0) return true;
	return false;
}
