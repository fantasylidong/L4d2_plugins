#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <colors>
#include <left4dhooks>
#include <anne_db>
#undef REQUIRE_PLUGIN
#include <confogl>
#include <adminmenu>
#include <rpg>
#include <l4d_hats>
#include <l4d2_survivor_set>
#include <anne_survivor_pref>

native bool AnneSteamAuth_IsClientBlocked(int client);

#define PLUGIN_VERSION "2.0.0"
#define IsValidClient(%1)		(1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define IsValidAliveClient(%1)	(1 <= (%1) <= MaxClients && IsClientInGame(%1) && IsPlayerAlive(%1))
#define TEAM_SPECTATOR 1
#define TEAM_SURVIVOR_ID 2

public Plugin myinfo =
{
	name = "Survivor Character Swap & Preference",
	author = "东, morzlee (Decoupled for L4d2_plugins)",
	description = "Safe-area survivor character swap (!swapchar), model menu (!csc), and multi-priority character preferences (!cpref) with anne_db/rpg persistence.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

// Standalone anne_db fallback state (used automatically when rpg_system (rpg.smx) is not loaded;
// strictly follows async anne_db generation-counter & connection-loss-only reconnect hygiene).
Database g_hPrefDb = null;
bool g_bPrefDbConnecting = false;
int g_iPrefDbGen = 0;
Handle g_hPrefReconnectTimer = null;
ConVar g_cvPrefDbConf;

bool g_bClientPrefLoaded[MAXPLAYERS + 1];
char g_sClientPrefCsv[MAXPLAYERS + 1][ANNE_PREF_CSV_LEN];
int g_iClientPrefForce[MAXPLAYERS + 1];

#include "join_character_select.inc"

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("anne_survivor_pref");
	MarkNativeAsOptional("AnneSteamAuth_IsClientBlocked");
	MarkNativeAsOptional("LGO_IsMatchModeLoaded");
	MarkNativeAsOptional("GetAdminTopMenu");
	MarkNativeAsOptional("L4D_RPG_GetSurvivorPref");
	MarkNativeAsOptional("L4D_RPG_SetSurvivorPref");
	MarkNativeAsOptional("Hats_GetClientHat");
	MarkNativeAsOptional("Hats_SetClientHat");
	MarkNativeAsOptional("L4D2_GetSurvivorSetMod");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("join.phrases");
	g_cvPrefDbConf = CreateConVar("join_survivor_pref_db", "l4dstats", "未加载 rpg_system (rpg.smx) 时用于持久化角色偏好的 databases.cfg 配置名", FCVAR_NONE);
	g_cvPrefDbConf.AddChangeHook(OnPrefDbConfChanged);

	InitSurvivorModelSelection();

	RegAdminCmd("sm_swapchar", Command_SwapCharacter, ADMFLAG_GENERIC, "Open the survivor character swap menu");
	RegConsoleCmd("sm_c", Command_SwapCharacterAlias, "Open the admin survivor character/model/preference menu");
	AddCommandListener(Listen_SwapCharacterAlias, "sm_c");
	HookEvent("player_team", Event_PlayerTeam);

	for (int i = 1; i <= MaxClients; i++)
	{
		ResetFallbackPrefCache(i);
	}
	EnsureFallbackDbConnected();
}

public void OnPluginEnd()
{
	DisconnectFallbackDb();
}

public void OnAllPluginsLoaded()
{
	EnsureFallbackDbConnected();
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "All_round_survivor_identity_select"))
	{
		UpdateSurvivorModelAdminMenu();
	}
	else if (StrEqual(name, "anne_db"))
	{
		EnsureFallbackDbConnected();
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "adminmenu"))
	{
		g_ModelAdminMenu = null;
		g_ModelAdminItem = INVALID_TOPMENUOBJECT;
	}
	else if (StrEqual(name, "All_round_survivor_identity_select"))
	{
		UpdateSurvivorModelAdminMenu();
	}
	else if (StrEqual(name, "rpg"))
	{
		EnsureFallbackDbConnected();
	}
}

// ============================================================================
// Dual Persistence Backend (rpg_system primary -> anne_db RPG table fallback)
// ============================================================================

void ResetFallbackPrefCache(int client)
{
	g_bClientPrefLoaded[client] = false;
	g_sClientPrefCsv[client][0] = '\0';
	g_iClientPrefForce[client] = 1;
}

bool IsSqlConnectionLost(const char[] error)
{
	if (error[0] == '\0')
		return false;
	return StrContains(error, "2006", false) != -1
		|| StrContains(error, "2013", false) != -1
		|| StrContains(error, "server has gone away", false) != -1
		|| StrContains(error, "lost connection", false) != -1
		|| StrContains(error, "can't connect", false) != -1
		|| StrContains(error, "connection refused", false) != -1;
}

void DisconnectFallbackDb()
{
	g_iPrefDbGen++;
	g_bPrefDbConnecting = false;
	if (g_hPrefReconnectTimer != null)
	{
		delete g_hPrefReconnectTimer;
		g_hPrefReconnectTimer = null;
	}
	if (g_hPrefDb != null)
	{
		delete g_hPrefDb;
		g_hPrefDb = null;
	}
}

void ScheduleFallbackDbReconnect()
{
	if (g_hPrefReconnectTimer != null || g_bPrefDbConnecting)
		return;
	g_hPrefReconnectTimer = CreateTimer(5.0, Timer_FallbackDbReconnect);
}

public Action Timer_FallbackDbReconnect(Handle timer)
{
	g_hPrefReconnectTimer = null;
	EnsureFallbackDbConnected();
	return Plugin_Stop;
}

public void OnPrefDbConfChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	DisconnectFallbackDb();
	for (int i = 1; i <= MaxClients; i++)
		ResetFallbackPrefCache(i);
	EnsureFallbackDbConnected();
}

void EnsureFallbackDbConnected()
{
	if (AnnePref_RpgReady() || g_hPrefDb != null || g_bPrefDbConnecting)
		return;

	char conf[64];
	g_cvPrefDbConf.GetString(conf, sizeof(conf));
	TrimString(conf);
	if (conf[0] == '\0' || !SQL_CheckConfig(conf))
		return;

	g_bPrefDbConnecting = true;
	int gen = ++g_iPrefDbGen;
	AnneDB_ConnectCompat(OnFallbackDbConnected, conf, gen);
}

public void OnFallbackDbConnected(Database db, const char[] error, any data)
{
	int gen = view_as<int>(data);
	if (gen != g_iPrefDbGen)
	{
		delete db;
		return;
	}

	g_bPrefDbConnecting = false;
	if (db == null)
	{
		LogError("[survivor_char_pref] DB connect failed: %s", error);
		ScheduleFallbackDbReconnect();
		return;
	}

	delete g_hPrefDb;
	g_hPrefDb = db;
	AnneDB_SetCharsetIfOwned(g_hPrefDb, "utf8mb4");

	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsClientInGame(i) && !IsFakeClient(i) && IsClientAuthorized(i))
			LoadClientFallbackPref(i);
	}
}

void LoadClientFallbackPref(int client)
{
	if (AnnePref_RpgReady() || g_hPrefDb == null || !IsClientInGame(client) || IsFakeClient(client))
		return;

	char steamId[32];
	if (!GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId), true) || strncmp(steamId, "STEAM_", 6) != 0)
		return;

	char escaped[65], query[256];
	g_hPrefDb.Escape(steamId, escaped, sizeof(escaped));
	FormatEx(query, sizeof(query), "SELECT `SURVIVOR_PREF`, `SURVIVOR_PREF_FORCE` FROM `RPG` WHERE `steamid` = '%s' LIMIT 1", escaped);

	DataPack dp = new DataPack();
	dp.WriteCell(g_iPrefDbGen);
	dp.WriteCell(GetClientUserId(client));
	g_hPrefDb.Query(OnClientFallbackPrefLoaded, query, dp);
}

public void OnClientFallbackPrefLoaded(Database db, DBResultSet results, const char[] error, DataPack dp)
{
	dp.Reset();
	int gen = dp.ReadCell();
	int userid = dp.ReadCell();
	delete dp;

	if (gen != g_iPrefDbGen)
		return;

	if (results == null)
	{
		if (IsSqlConnectionLost(error))
		{
			LogError("[survivor_char_pref] DB connection lost during read (%s), reconnecting...", error);
			DisconnectFallbackDb();
			ScheduleFallbackDbReconnect();
		}
		return;
	}

	int client = GetClientOfUserId(userid);
	if (client <= 0 || !IsClientInGame(client))
		return;

	if (results.FetchRow())
	{
		results.FetchString(0, g_sClientPrefCsv[client], sizeof(g_sClientPrefCsv[]));
		g_iClientPrefForce[client] = results.FetchInt(1) != 0 ? 1 : 0;
	}
	else
	{
		g_sClientPrefCsv[client][0] = '\0';
		g_iClientPrefForce[client] = 1;
	}
	g_bClientPrefLoaded[client] = true;
	OnJoinSurvivorTeamEntered(client);
}

public void OnFallbackPrefSaved(Database db, DBResultSet results, const char[] error, any data)
{
	int gen = view_as<int>(data);
	if (gen != g_iPrefDbGen)
		return;

	if (results == null && error[0] != '\0')
	{
		LogError("[survivor_char_pref] Failed saving preference: %s", error);
		if (IsSqlConnectionLost(error))
		{
			DisconnectFallbackDb();
			ScheduleFallbackDbReconnect();
		}
	}
}

bool PrefBackend_Ready()
{
	if (AnnePref_RpgReady())
		return true;
	EnsureFallbackDbConnected();
	return g_hPrefDb != null;
}

bool PrefBackend_ReadClient(int client, int prefs[ANNE_PREF_CHAR_COUNT], int &count, int &forceSwap)
{
	if (AnnePref_RpgReady())
		return AnnePref_ReadClient(client, prefs, count, forceSwap);

	count = 0;
	forceSwap = 1;
	if (client < 1 || client > MaxClients || g_hPrefDb == null)
		return false;
	if (!g_bClientPrefLoaded[client])
	{
		LoadClientFallbackPref(client);
		return false;
	}
	count = AnnePref_ParseList(g_sClientPrefCsv[client], prefs);
	forceSwap = g_iClientPrefForce[client] != 0 ? 1 : 0;
	return true;
}

bool PrefBackend_SaveClient(int client, const int prefs[ANNE_PREF_CHAR_COUNT], int count, int forceSwap)
{
	if (AnnePref_RpgReady())
		return AnnePref_SaveClient(client, prefs, count, forceSwap);

	if (client < 1 || client > MaxClients || g_hPrefDb == null)
		return false;

	char steamId[32];
	if (!GetClientAuthId(client, AuthId_Steam2, steamId, sizeof(steamId), true) || strncmp(steamId, "STEAM_", 6) != 0)
		return false;

	char csv[ANNE_PREF_CSV_LEN];
	AnnePref_BuildList(prefs, count, csv, sizeof(csv));
	int normForce = forceSwap != 0 ? 1 : 0;

	strcopy(g_sClientPrefCsv[client], sizeof(g_sClientPrefCsv[]), csv);
	g_iClientPrefForce[client] = normForce;
	g_bClientPrefLoaded[client] = true;

	char escSteam[65], escCsv[65], query[384];
	g_hPrefDb.Escape(steamId, escSteam, sizeof(escSteam));
	g_hPrefDb.Escape(csv, escCsv, sizeof(escCsv));
	FormatEx(query, sizeof(query),
		"INSERT INTO `RPG` (`steamid`, `SURVIVOR_PREF`, `SURVIVOR_PREF_FORCE`) VALUES ('%s', '%s', %d) "
		... "ON DUPLICATE KEY UPDATE `SURVIVOR_PREF` = VALUES(`SURVIVOR_PREF`), `SURVIVOR_PREF_FORCE` = VALUES(`SURVIVOR_PREF_FORCE`)",
		escSteam, escCsv, normForce);
	g_hPrefDb.Query(OnFallbackPrefSaved, query, g_iPrefDbGen);
	return true;
}

public void OnClientAuthorized(int client, const char[] auth)
{
	if (!IsFakeClient(client))
		LoadClientFallbackPref(client);
}

public void OnClientDisconnect(int client)
{
	if (1 <= client <= MaxClients)
	{
		ResetJoinPrefClient(client);
		ResetFallbackPrefCache(client);
	}
}

public void OnMapEnd()
{
	g_bMapStarted = false;
	g_hJoinPrefBatch = null;
}

public Action Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
	int target = GetClientOfUserId(event.GetInt("userid"));
	int team = event.GetInt("team");
	bool disconnect = event.GetBool("disconnect");
	if (IsValidClient(target) && !disconnect && team == TEAM_SURVIVOR_ID && !IsFakeClient(target))
	{
		OnJoinSurvivorTeamEntered(target);
	}
	return Plugin_Continue;
}

// ============================================================================
// Character Swap & Helpers
// ============================================================================

public Action Listen_SwapCharacterAlias(int client, const char[] command, int args)
{
	return Command_SwapCharacterAlias(client, args);
}

public Action Command_SwapCharacterAlias(int client, int args)
{
	if (args >= 1 && IsJoinSurvivorPrefEnabled() && AnnePref_CanUsePref(client))
	{
		char sub[16];
		GetCmdArg(1, sub, sizeof(sub));
		if (StrEqual(sub, "pref", false))
		{
			HandleJoinPrefCommand(client, args, 2);
			return Plugin_Stop;
		}
	}

	bool canSwap = HasCharacterSwapPermission(client);
	bool canChangeModel = IsSurvivorModelSelectionEnabled() && CanUseAdminSurvivorModelMenu(client);
	bool canPref = IsJoinSurvivorPrefEnabled() && AnnePref_CanUsePref(client);
	int optionCount = (canSwap ? 1 : 0) + (canChangeModel ? 1 : 0) + (canPref ? 1 : 0);
	if (optionCount == 0)
		return Plugin_Continue;
	if (optionCount == 1)
	{
		if (canSwap)
			Command_SwapCharacter(client, args);
		else if (canChangeModel)
			Command_AdminSurvivorModelMenu(client, args);
		else
			ShowJoinPrefMainMenu(client, false);
		return Plugin_Stop;
	}

	Menu menu = new Menu(CharacterAdminMenuHandler);
	menu.SetTitle("%T", "Join_CharacterAdminTitle", client);
	char label[128];
	if (canSwap)
	{
		FormatEx(label, sizeof(label), "%T", "Join_CharacterAdminSwap", client);
		menu.AddItem("swap", label);
	}
	if (canChangeModel)
	{
		FormatEx(label, sizeof(label), "%T", "Join_ModelAdminItem", client);
		menu.AddItem("model", label);
	}
	if (canPref)
	{
		FormatJoinPrefEntryLabel(client, label, sizeof(label));
		menu.AddItem("pref", label);
	}
	menu.Display(client, 20);
	return Plugin_Stop;
}

int CharacterAdminMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_End)
		delete menu;
	else if (action == MenuAction_Select)
	{
		char choice[8];
		if (menu.GetItem(item, choice, sizeof(choice)))
		{
			if (StrEqual(choice, "swap"))
				Command_SwapCharacter(client, 0);
			else if (StrEqual(choice, "model"))
				Command_AdminSurvivorModelMenu(client, 0);
			else if (StrEqual(choice, "pref"))
				ShowJoinPrefMainMenu(client, true);
		}
	}
	return 0;
}

public Action Command_SwapCharacter(int client, int args)
{
	if (!CheckCharacterSwapAccess(client))
		return Plugin_Handled;

	Menu menu = new Menu(CharacterSwapMenuHandler);
	menu.SetTitle("%T", "Join_SwapCharMenuTitle", client);
	char userid[12], name[MAX_NAME_LENGTH];
	for (int target = 1; target <= MaxClients; target++)
	{
		if (!CanTargetCharacterSwap(client, target))
			continue;

		IntToString(GetClientUserId(target), userid, sizeof(userid));
		GetClientName(target, name, sizeof(name));
		menu.AddItem(userid, name);
	}

	if (menu.ItemCount == 0)
	{
		delete menu;
		CPrintToChat(client, "%t", "Join_SwapCharNoTargets");
	}
	else
		menu.Display(client, 20);

	return Plugin_Handled;
}

public int CharacterSwapMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_End)
		delete menu;
	else if (action == MenuAction_Select && CheckCharacterSwapAccess(client))
	{
		char userid[12];
		if (!menu.GetItem(item, userid, sizeof(userid)))
			return 0;
		int target = GetClientOfUserId(StringToInt(userid));
		if (!CanTargetCharacterSwap(client, target))
		{
			CPrintToChat(client, "%t", "Join_SwapCharTargetUnavailable");
			return 0;
		}

		if (SwapSurvivorCharacters(client, target))
		{
			MarkJoinManualCharacter(client);
			MarkJoinManualCharacter(target);
			LogAction(client, target, "\"%L\" swapped survivor characters with \"%L\"", client, target);
			CPrintToChat(client, "%t", "Join_SwapCharDone", target);
			CPrintToChat(target, "%t", "Join_SwapCharDone", client);
		}
		else if (IsValidClient(client))
			CPrintToChat(client, "%t", "Join_SwapCharFailed");
	}
	return 0;
}

bool HasCharacterSwapPermission(int client)
{
	return IsValidClient(client) && !IsFakeClient(client) && GetUserAdmin(client) != INVALID_ADMIN_ID
		&& CheckCommandAccess(client, "sm_swapchar", ADMFLAG_GENERIC);
}

bool CheckCharacterSwapAccess(int client)
{
	if (!HasCharacterSwapPermission(client))
		return false;

	if (L4D_HasAnySurvivorLeftSafeArea())
	{
		CPrintToChat(client, "%t", "Join_SwapCharTooLate");
		return false;
	}

	if (!CanSwapCharacter(client))
	{
		CPrintToChat(client, "%t", "Join_SwapCharInvalidState");
		return false;
	}
	return true;
}

bool CanTargetCharacterSwap(int client, int target)
{
	if (client == target || !CanSwapCharacter(target))
		return false;
	return CanTargetSurvivorCharacter(client, target);
}

bool CanTargetSurvivorCharacter(int client, int target)
{
	AdminId admin = GetUserAdmin(client);
	AdminId other = GetUserAdmin(target);
	return other == INVALID_ADMIN_ID
		|| (admin != INVALID_ADMIN_ID && admin.ImmunityLevel > other.ImmunityLevel && admin.CanTarget(other));
}

bool CanSwapCharacter(int client)
{
	return CanChangeSurvivorState(client) && !IsFakeClient(client);
}

bool IsClientBlockedBySteamAuth(int client)
{
	return LibraryExists("steam_auth_guard")
		&& GetFeatureStatus(FeatureType_Native, "AnneSteamAuth_IsClientBlocked") == FeatureStatus_Available
		&& AnneSteamAuth_IsClientBlocked(client);
}

bool CanChangeSurvivorState(int client)
{
	return IsSurvivor(client) && IsPlayerAlive(client) && !IsClientInKickQueue(client)
		&& !IsClientBlockedBySteamAuth(client)
		&& !L4D_IsPlayerIncapacitated(client) && !L4D_IsPlayerHangingFromLedge(client)
		&& !IsPinned(client) && !IsGettingUp(client);
}

bool SwapSurvivorCharacters(int client, int target)
{
	int clientBotId = IdleCharacterForSwap(client);
	if (clientBotId == 0)
		return false;

	int targetBotId = IdleCharacterForSwap(target);
	if (AssignSurvivorBot(client, targetBotId, target)
		&& AssignSurvivorBot(target, clientBotId, client)
		&& ResumeIdleCharacter(target, clientBotId))
	{
		if (ResumeIdleCharacter(client, targetBotId) && IsSurvivor(target))
			return true;

		clientBotId = IdleCharacterForSwap(target);
	}

	if (AssignSurvivorBot(client, clientBotId, target))
		ResumeIdleCharacter(client, clientBotId);
	if (AssignSurvivorBot(target, targetBotId, client))
		ResumeIdleCharacter(target, targetBotId);
	return false;
}

int IdleCharacterForSwap(int client)
{
	if (!CanSwapCharacter(client))
		return 0;

	int character = GetEntProp(client, Prop_Send, "m_survivorCharacter");
	char model[PLATFORM_MAX_PATH];
	GetClientModel(client, model, sizeof(model));

	L4D_GoAwayFromKeyboard(client);
	int bot = IsValidClient(client) ? L4D_GetBotOfIdlePlayer(client) : -1;
	if (bot <= 0 || IsClientInKickQueue(bot))
		return 0;

	RestoreSurvivorSwapIdentity(bot, character, model);
	return GetClientUserId(bot);
}

bool CanAssignSurvivorBot(int client, int bot, int other = 0)
{
	if (!IsSurvivor(bot) || !IsFakeClient(bot) || !IsPlayerAlive(bot)
		|| GetClientHealth(bot) < 1 || IsClientInKickQueue(bot)
		|| !HasEntProp(bot, Prop_Send, "m_humanSpectatorUserID"))
		return false;

	int owner = L4D_GetIdlePlayerOfBot(bot);
	return owner <= 0 || owner == client || owner == other;
}

bool AssignSurvivorBot(int client, int botId, int other = 0)
{
	int bot = GetClientOfUserId(botId);
	if (!IsValidPlayerInTeam(client, TEAM_SPECTATOR) || !CanAssignSurvivorBot(client, bot, other))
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

	RestoreSurvivorSwapIdentity(client, character, model);
	return true;
}

void ReleaseSurvivorBotOwnership(int client)
{
	int userid = GetClientUserId(client);
	for (int bot = 1; bot <= MaxClients; bot++)
	{
		if (!IsClientInGame(bot) || !IsFakeClient(bot) || !HasEntProp(bot, Prop_Send, "m_humanSpectatorUserID"))
			continue;
		if (GetEntProp(bot, Prop_Send, "m_humanSpectatorUserID") == userid)
			SetEntProp(bot, Prop_Send, "m_humanSpectatorUserID", 0);
	}
}

bool IsSurvivor(int client)
{
	return client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == TEAM_SURVIVOR_ID;
}

bool IsValidPlayerInTeam(int client, int team)
{
	return IsValidClient(client) && GetClientTeam(client) == team;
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
