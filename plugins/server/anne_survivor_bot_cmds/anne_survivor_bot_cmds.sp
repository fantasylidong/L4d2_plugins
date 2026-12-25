#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <colors>
#include <left4dhooks>
#undef REQUIRE_PLUGIN
#include <CreateSurvivorBot>

#define PLUGIN_VERSION "1.1.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define IsValidAliveClient(%1) (IsValidClient(%1) && IsPlayerAlive(%1))

public Plugin myinfo =
{
	name = "Anne Survivor Bot & Suicide Commands",
	author = "def075, Caibiii, 东 (Decoupled for L4d2_plugins)",
	description = "Multislot survivor bot count management (!addbot / !delbot / !setbot) and survivor suicide commands (!zs / !kill / !killall).",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

ConVar hSurvivorsManagerEnable;
ConVar hMaxSurvivors;
ConVar hAllowSuicide;
ConVar g_cvSurvivorLimit = null;

bool g_bSavedSurvivorLimitUpper = false;
bool g_bOrigSurvivorLimitHasUpper = false;
float g_fOrigSurvivorLimitUpper = 4.0;
int iEnable = 0;
int iMaxSurvivors = 4;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("CreateSurvivorBot");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("server.phrases");

	g_cvSurvivorLimit = FindConVar("survivor_limit");
	if (g_cvSurvivorLimit != null)
	{
		g_bOrigSurvivorLimitHasUpper = g_cvSurvivorLimit.GetBounds(ConVarBound_Upper, g_fOrigSurvivorLimitUpper);
		g_bSavedSurvivorLimitUpper = true;
		SetConVarBounds(g_cvSurvivorLimit, ConVarBound_Upper, true, 31.0);
	}

	hSurvivorsManagerEnable = CreateConVar("l4d_multislots_survivors_manager_enable", "0", "是否启用生还者 Bot 数量动态对齐管理 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	hMaxSurvivors = CreateConVar("l4d_multislots_max_survivors", "4", "生还者最大人数（仅自动踢多余 Bot，不踢真人，范围 4~16）", FCVAR_NONE, true, 4.0, true, 16.0);
	hAllowSuicide = CreateConVar("anne_allow_survivor_suicide", "1", "是否允许生还者使用 !zs / !kill 自杀 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);

	RegConsoleCmd("sm_setbot", Command_SetBot, "Align survivor bot count to l4d_multislots_max_survivors");
	RegAdminCmd("sm_addbot", Command_AddBot, ADMFLAG_ROOT, "Add a survivor bot and increment survivor_limit");
	RegAdminCmd("sm_delbot", Command_DelBot, ADMFLAG_ROOT, "Remove an untaken survivor bot and decrement survivor_limit");
	RegConsoleCmd("sm_zs", Command_Suicide, "Commit suicide as survivor");
	RegConsoleCmd("sm_kill", Command_Suicide, "Commit suicide as survivor");
	RegAdminCmd("sm_killall", Command_KillAllSurvivors, ADMFLAG_BAN, "Slay all alive survivors");

	hSurvivorsManagerEnable.AddChangeHook(OnBotCvarsChanged);
	hMaxSurvivors.AddChangeHook(OnBotCvarsChanged);
	OnBotCvarsChanged(null, "", "");
}

public void OnPluginEnd()
{
	if (g_bSavedSurvivorLimitUpper && g_cvSurvivorLimit != null)
	{
		SetConVarBounds(g_cvSurvivorLimit, ConVarBound_Upper, g_bOrigSurvivorLimitHasUpper, g_fOrigSurvivorLimitUpper);
		g_bSavedSurvivorLimitUpper = false;
	}
}

public void L4D_OnFirstSurvivorLeftSafeArea_Post(int client)
{
	if (iEnable)
		AlignSurvivorBots();
}

public void OnBotCvarsChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	iEnable = hSurvivorsManagerEnable.IntValue;
	iMaxSurvivors = hMaxSurvivors.IntValue;
	if (iEnable)
		AlignSurvivorBots();
}

void AlignSurvivorBots()
{
	int cur = GetSurvivorCount();
	if (cur < iMaxSurvivors)
	{
		int need = iMaxSurvivors - cur;
		for (int i = 0; i < need; i++)
			SpawnFakeClientNearRandomSurvivor();
	}
	else if (cur > iMaxSurvivors)
	{
		int over = cur - iMaxSurvivors;
		for (int i = 0; i < over; i++)
		{
			if (!KickAnySurvivorBot())
				break;
		}
	}
}

public Action Command_AddBot(int client, int args)
{
	if (client == 0 || !iEnable)
		return Plugin_Handled;

	AdminId id = GetUserAdmin(client);
	if (id == INVALID_ADMIN_ID || GetAdminImmunityLevel(id) < 90)
		return Plugin_Handled;

	if (IsAnySurvivorBotExists())
	{
		CPrintToChat(client, "%t", "Server_StillUntakenBotsTakeThem");
		return Plugin_Handled;
	}

	if (g_cvSurvivorLimit != null && g_cvSurvivorLimit.IntValue < 8)
	{
		CPrintToChat(client, "%t", "Server_Not8PlayerSportHasn");
		return Plugin_Handled;
	}

	if (SpawnFakeClientNearRandomSurvivor())
	{
		CPrintToChat(client, "%t", "Server_SurvivorBotGenerated");
		if (g_cvSurvivorLimit != null)
			g_cvSurvivorLimit.SetInt(g_cvSurvivorLimit.IntValue + 1);
	}
	else
	{
		CPrintToChat(client, "%t", "Server_SurvivorBotCannotGeneratedMoment");
	}
	return Plugin_Handled;
}

public Action Command_DelBot(int client, int args)
{
	if (client == 0 || !iEnable)
		return Plugin_Handled;

	AdminId id = GetUserAdmin(client);
	if (id == INVALID_ADMIN_ID || GetAdminImmunityLevel(id) < 90)
		return Plugin_Handled;

	if (!KickAnySurvivorBot())
	{
		CPrintToChat(client, "%t", "Server_NoBotNotTaken");
	}
	else if (g_cvSurvivorLimit != null && g_cvSurvivorLimit.IntValue > 1)
	{
		g_cvSurvivorLimit.SetInt(g_cvSurvivorLimit.IntValue - 1);
	}
	return Plugin_Handled;
}

public Action Command_SetBot(int client, int args)
{
	if (iEnable)
		AlignSurvivorBots();
	return Plugin_Handled;
}

public Action Command_Suicide(int client, int args)
{
	if (!hAllowSuicide.BoolValue)
		return Plugin_Handled;
	if (IsValidAliveClient(client) && GetClientTeam(client) == 2)
		ForcePlayerSuicide(client);
	return Plugin_Handled;
}

public Action Command_KillAllSurvivors(int client, int args)
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidAliveClient(i) && GetClientTeam(i) == 2)
			ForcePlayerSuicide(i);
	}
	return Plugin_Handled;
}

int GetSurvivorCount()
{
	int count = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidClient(i) && GetClientTeam(i) == 2)
			count++;
	}
	return count;
}

bool IsAnySurvivorBotExists()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidClient(i) && GetClientTeam(i) == 2 && IsFakeClient(i))
			return true;
	}
	return false;
}

bool KickAnySurvivorBot()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidClient(i) && GetClientTeam(i) == 2 && IsFakeClient(i))
		{
			KickClient(i, "AnneServer: remove surplus survivor bot.");
			return true;
		}
	}
	return false;
}

bool SpawnFakeClientNearRandomSurvivor()
{
	int anchor = PickRandomAliveSurvivor();
	if (anchor == 0)
		return false;

	if (GetFeatureStatus(FeatureType_Native, "CreateSurvivorBot") == FeatureStatus_Available)
	{
		int fakeclient = CreateSurvivorBot();
		if (fakeclient > 0 && IsClientInGame(fakeclient))
		{
			float pos[3];
			GetClientAbsOrigin(anchor, pos);
			TeleportEntity(fakeclient, pos, NULL_VECTOR, NULL_VECTOR);
			return true;
		}
		return false;
	}

	ServerCommand("sb_add");
	return true;
}

int PickRandomAliveSurvivor()
{
	int list[MAXPLAYERS + 1];
	int n = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidAliveClient(i) && GetClientTeam(i) == 2)
			list[n++] = i;
	}
	return n > 0 ? list[GetRandomInt(0, n - 1)] : 0;
}
