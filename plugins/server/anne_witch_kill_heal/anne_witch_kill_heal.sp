#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>

#define PLUGIN_VERSION "1.1.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))

public Plugin myinfo =
{
	name = "Anne Witch Kill Heal Reward",
	author = "Caibiii, 夜羽真白, 东 (Decoupled for L4d2_plugins)",
	description = "Grants configurable permanent HP reward to upright alive survivors upon killing a Witch.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

ConVar g_cvHealAmount;

public void OnPluginStart()
{
	g_cvHealAmount = CreateConVar("anne_witch_kill_heal_hp", "15", "生还者击杀 Witch 时回复的永久实血量（0 = 关闭奖励）", FCVAR_NONE, true, 0.0, true, 200.0);
	HookEvent("witch_killed", Event_WitchKilled);
}

public void Event_WitchKilled(Event event, const char[] name, bool dontBroadcast)
{
	int bonus = g_cvHealAmount.IntValue;
	if (bonus <= 0)
		return;

	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!IsValidClient(client) || GetClientTeam(client) != 2 || !IsPlayerAlive(client))
		return;
	if (GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0)
		return;

	int maxHp = GetEntProp(client, Prop_Data, "m_iMaxHealth");
	if (maxHp <= 0)
		maxHp = 100;

	int targetHp = GetEntProp(client, Prop_Send, "m_iHealth") + bonus;
	if (targetHp > maxHp)
		targetHp = maxHp;

	SetEntProp(client, Prop_Send, "m_iHealth", targetHp);
}
