#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#include <left4dhooks>
#undef REQUIRE_PLUGIN
#include <witch_and_tankifier>

#define PLUGIN_VERSION "1.1.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define ZC_TANK 8

static const char g_sOfficialFinalMaps[14][] =
{
	"c1m4_atrium",
	"c2m5_concert",
	"c3m4_plantation",
	"c4m5_milltown_escape",
	"c5m5_bridge",
	"c6m3_port",
	"c7m3_port",
	"c8m5_rooftop",
	"c9m2_lots",
	"c10m5_houseboat",
	"c11m5_runway",
	"c12m5_cornfield",
	"c13m4_cutthroatcreek",
	"c14m2_lighthouse"
};

public Plugin myinfo =
{
	name = "Anne Excess AI Tank Guard & Finale Rule",
	author = "def075, Caibiii, 东 (Decoupled for L4d2_plugins)",
	description = "Automatically or manually kicks surplus AI Tanks beyond configured cap and applies single-event Tank rule on custom finales.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

ConVar g_cvAutoKickTank;
ConVar g_cvMaxAiTanks;
ConVar g_cvCustomFinaleTankRule;
bool g_bWitchAndTankAvailable = false;

public void OnPluginStart()
{
	LoadTranslations("server.phrases");

	g_cvAutoKickTank = CreateConVar("l4d_multislots_autokicktank", "0", "当同屏 AI Tank 数量超过上限时是否自动踢出多余 AI Tank (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvMaxAiTanks = CreateConVar("anne_tank_cap_max", "1", "允许同时存在的最大 AI Tank 数量", FCVAR_NONE, true, 1.0, true, 8.0);
	g_cvCustomFinaleTankRule = CreateConVar("anne_custom_finale_tank_rule", "1", "三方图终章是否自动向 witch_and_tankifier 注入单事件克规则 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);

	RegAdminCmd("sm_kicktank", Command_KickSurplusTanks, ADMFLAG_GENERIC, "Kick excess AI Tanks above anne_tank_cap_max");

	HookEvent("player_spawn", Event_PlayerSpawn);
	HookEvent("round_start", Event_RoundStart);
}

public void OnAllPluginsLoaded()
{
	g_bWitchAndTankAvailable = LibraryExists("witch_and_tankifier");
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "witch_and_tankifier"))
		g_bWitchAndTankAvailable = true;
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, "witch_and_tankifier"))
		g_bWitchAndTankAvailable = false;
}

public void Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));
	if (IsValidClient(client) && IsAiTank(client) && g_cvAutoKickTank.BoolValue)
	{
		KickSurplusTanks(true);
	}
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	if (g_cvCustomFinaleTankRule.BoolValue)
		CreateTimer(1.0, Timer_SetFinaleTankRule, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_SetFinaleTankRule(Handle timer)
{
	if (!g_bWitchAndTankAvailable || !g_cvCustomFinaleTankRule.BoolValue || !L4D_IsMissionFinalMap())
		return Plugin_Stop;

	char mapname[64];
	GetCurrentMap(mapname, sizeof(mapname));
	if (!IsOfficialFinal(mapname))
	{
		ServerCommand("static_tank_map %s", mapname);
		ServerCommand("tank_map_only_first_event %s", mapname);
	}
	return Plugin_Stop;
}

public Action Command_KickSurplusTanks(int client, int args)
{
	if (client == 0)
		return Plugin_Continue;
	KickSurplusTanks(false);
	return Plugin_Handled;
}

void KickSurplusTanks(bool autoKick)
{
	int tanks[MAXPLAYERS + 1];
	int tn = 0;
	int cap = g_cvMaxAiTanks.IntValue;

	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsValidClient(i) && IsAiTank(i))
			tanks[tn++] = i;
	}

	if (tn <= cap)
	{
		if (!autoKick)
			CPrintToChatAll("%t", "Server_EverythingNormalStillWantSkip");
		return;
	}

	while (tn > cap)
	{
		int dropIdx = GetRandomInt(0, tn - 1);
		int victim = tanks[dropIdx];
		KickClient(victim, "Excess AI Tank removed (%N)", victim);
		tanks[dropIdx] = tanks[tn - 1];
		tn--;
	}
	CPrintToChatAll("%t", "Server_ExcessGramsKicked");
}

bool IsAiTank(int client)
{
	return IsFakeClient(client) && GetClientTeam(client) == 3 && GetEntProp(client, Prop_Send, "m_zombieClass") == ZC_TANK;
}

bool IsOfficialFinal(const char[] mapname)
{
	for (int i = 0; i < sizeof(g_sOfficialFinalMaps); i++)
	{
		if (StrEqual(g_sOfficialFinalMaps[i], mapname, false))
			return true;
	}
	return false;
}
