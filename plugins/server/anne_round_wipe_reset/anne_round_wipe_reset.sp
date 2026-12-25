#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <colors>
#include <left4dhooks>

#define PLUGIN_VERSION "1.1.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))
#define IsValidAliveClient(%1) (IsValidClient(%1) && IsPlayerAlive(%1))
#define AUTO_GIVE_ENTITY_RESERVE 64
#define L4D_SLOT_PILLS 4

public Plugin myinfo =
{
	name = "Anne Round Wipe, Transition Heal & Black-White Alert",
	author = "def075, Caibiii, 东 (Decoupled for L4d2_plugins)",
	description = "Fast team-immobilized wipe, map-transition heal-to-50/full-reset, saferoom pill handout, black-and-white 3rd-incap alert, and fireworks sound filter.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

ConVar g_cvFastWipe;
ConVar g_cvHardcoreIncapDeath;
ConVar g_cvResetOnTransition;
ConVar g_cvHeal50OnTransition;
ConVar g_cvAutoGiveOnLeaveSafe;
ConVar g_cvHealOnLeaveSafeArea;
ConVar g_cvWarpSpawnToStart;
ConVar g_cvRoundWipeCount;
ConVar g_cvBWEnable;
ConVar g_cvBWTeam;
ConVar g_cvBWSound;
ConVar g_cvBlockFireworksSound;

int g_RoundWipeCount = 0;
bool g_bFirstMapInScenario = false;
bool g_bAutoGiveHandledThisRound = false;
bool g_bwAnnounced[MAXPLAYERS + 1];
char g_bwSound[PLATFORM_MAX_PATH];

public void OnPluginStart()
{
	LoadTranslations("server.phrases");

	AddNormalSoundHook(view_as<NormalSHook>(OnNormalSound));
	AddAmbientSoundHook(view_as<AmbientSHook>(OnAmbientSound));

	g_cvFastWipe = CreateConVar("anne_fast_wipe_enable", "1", "全队生还者均倒地/失能时是否立即快速处死结算 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvHardcoreIncapDeath = CreateConVar("coopmode", "0", "硬核单人模式：生还者倒地是否直接死亡 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvResetOnTransition = CreateConVar("anne_reset_on_transition", "0", "通关/切图时是否回满实血并重置全队背包为单手枪 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvHeal50OnTransition = CreateConVar("anne_heal50_on_transition", "0", "通关/切图时是否将不足 50 实血的存活生还者补至 50 并清零倒地次数（仅在 anne_reset_on_transition=0 时生效）", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAutoGiveOnLeaveSafe = CreateConVar("anne_autogive_on_leave_safe_area", "1", "首次离开安全区时是否自动复活死亡生还、补发药丸并为 Bot 配发冲锋枪 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvHealOnLeaveSafeArea = CreateConVar("anne_heal_on_leave_safe_area", "1", "首次离开安全区补给时是否回满实血并重置倒地次数 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvWarpSpawnToStart = CreateConVar("anne_spawn_warp_to_start", "1", "非首章生还者生成后是否在出安全门前自动传送回起始安全屋 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvRoundWipeCount = CreateConVar("anne_round_wipe_count", "0", "当前地图已发生的团灭次数（只读状态）", FCVAR_NOTIFY | FCVAR_DONTRECORD, true, 0.0);

	g_cvBWEnable = CreateConVar("l4d_bw_notify_enable", "1", "是否启用生还者第三次倒地救起黑白提醒 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvBWTeam = CreateConVar("l4d_bw_notify_team", "1", "黑白提醒范围：0=仅提醒本人, 1=全队广播", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvBWSound = CreateConVar("l4d_bw_notify_sound", "ui/beep07.wav", "生还者进入黑白状态时播放的提示音效（留空不播放）", FCVAR_NONE);
	g_cvBlockFireworksSound = CreateConVar("anne_block_fireworks_sound", "1", "非战役写实模式下是否屏蔽烟花爆炸噪音防盖住特感音效 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);

	g_cvBWSound.GetString(g_bwSound, sizeof(g_bwSound));
	g_cvBWSound.AddChangeHook(CvarChanged_BWSound);
	PublishRoundWipeCount();

	HookEvent("round_start", Event_RoundStart);
	HookEvent("finale_win", Event_ResetSurvivors);
	HookEvent("map_transition", Event_ResetSurvivors);
	HookEvent("player_spawn", Event_PlayerSpawn);
	HookEvent("player_incapacitated", Event_OnPlayerIncappedOrDeath);
	HookEvent("player_death", Event_OnPlayerIncappedOrDeath);
	HookEvent("revive_success", Event_ReviveSuccess);
	HookEvent("heal_success", Event_HealSuccess);
	HookEvent("defibrillator_used", Event_DefibUsed);
}

public void OnMapStart()
{
	g_bFirstMapInScenario = L4D_IsFirstMapInScenario();
	if (g_bwSound[0] != '\0' && g_bwSound[0] != ' ')
		PrecacheSound(g_bwSound, true);
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	g_bAutoGiveHandledThisRound = false;
}

public Action L4D2_OnEndVersusModeRound(bool countSurvivors)
{
	if (!countSurvivors && L4D_HasAnySurvivorLeftSafeArea())
	{
		g_RoundWipeCount++;
		PublishRoundWipeCount();
		CPrintToChatAll("%t", "Server_PromptFirstGroupWipeoutContinue", g_RoundWipeCount);
	}
	return Plugin_Continue;
}

public void Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));
	if (IsValidClient(client) && GetClientTeam(client) == 2)
	{
		g_bwAnnounced[client] = false;
		if (ShouldAllowSpawnWarpToStart(client))
			CreateTimer(0.1, Timer_WarpSpawnToStart, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
	}
}

public Action Timer_WarpSpawnToStart(Handle timer, any userid)
{
	int client = GetClientOfUserId(userid);
	if (!ShouldAllowSpawnWarpToStart(client))
		return Plugin_Stop;

	BypassAndExecuteCommandNoArgs(client, "warp_to_start_area");
	return Plugin_Stop;
}

bool ShouldAllowSpawnWarpToStart(int client)
{
	if (!g_cvWarpSpawnToStart.BoolValue || g_bFirstMapInScenario || !IsValidAliveClient(client) || GetClientTeam(client) != 2)
		return false;
	return !L4D_HasAnySurvivorLeftSafeArea();
}

public void Event_OnPlayerIncappedOrDeath(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!IsValidClient(client) || GetClientTeam(client) != 2)
		return;

	if (StrEqual(name, "player_incapacitated") && g_cvHardcoreIncapDeath.BoolValue && IsPlayerAlive(client))
		ForcePlayerSuicide(client);

	if (g_cvFastWipe.BoolValue && IsTeamImmobilised())
		SlaySurvivors();
}

bool IsTeamImmobilised()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsSurvivor(i) && IsPlayerAlive(i) && !L4D_IsPlayerIncapacitated(i))
			return false;
	}
	return true;
}

void SlaySurvivors()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (IsSurvivor(i) && IsPlayerAlive(i))
			ForcePlayerSuicide(i);
	}
}

public Action Event_ResetSurvivors(Event event, const char[] name, bool dontBroadcast)
{
	g_RoundWipeCount = 0;
	PublishRoundWipeCount();

	if (g_cvResetOnTransition.BoolValue)
	{
		RestoreHealth();
		ResetInventory();
	}
	else if (g_cvHeal50OnTransition.BoolValue)
	{
		ApplyHealFloorTo50();
	}

	for (int i = 1; i <= MaxClients; i++)
		g_bwAnnounced[i] = false;

	return Plugin_Continue;
}

void PublishRoundWipeCount()
{
	if (g_cvRoundWipeCount != null)
		g_cvRoundWipeCount.SetInt(g_RoundWipeCount, false, false);
}

public void L4D_OnFirstSurvivorLeftSafeArea_Post(int client)
{
	if (g_bAutoGiveHandledThisRound)
		return;

	g_bAutoGiveHandledThisRound = true;
	if (g_cvAutoGiveOnLeaveSafe.BoolValue && !IsRealismORCoop())
		CreateTimer(0.5, Timer_AutoGive, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_AutoGive(Handle timer)
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsSurvivor(i))
			continue;

		if (!IsPlayerAlive(i))
		{
			if (!HasEntityBudgetForAutoGive(i, "respawn"))
				continue;
			L4D_RespawnPlayer(i);
		}

		GivePainPillsIfNeeded(i);
		if (g_cvHealOnLeaveSafeArea.BoolValue)
		{
			BypassAndExecuteCommand(i, "give", "health");
			SetEntPropFloat(i, Prop_Send, "m_healthBuffer", 0.0);
			SetEntProp(i, Prop_Send, "m_currentReviveCount", 0);
			SetEntProp(i, Prop_Send, "m_bIsOnThirdStrike", false);
		}

		if (IsFakeClient(i))
		{
			for (int s = 0; s < 2; s++)
				DeleteInventoryItem(i, s);

			GiveItemIfEntityBudgetAllows(i, "smg_silenced");
			GiveItemIfEntityBudgetAllows(i, "pistol");
		}
	}
	return Plugin_Stop;
}

void ResetInventory()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsSurvivor(i))
			continue;
		for (int s = 0; s <= 4; s++)
			DeleteInventoryItem(i, s);
		GiveItemIfEntityBudgetAllows(i, "pistol");
	}
}

void DeleteInventoryItem(int client, int slot)
{
	int item = GetPlayerWeaponSlot(client, slot);
	if (item <= MaxClients || !IsValidEntity(item))
		return;
	if (RemovePlayerItem(client, item) && IsValidEntity(item))
		AcceptEntityInput(item, "Kill");
}

void GivePainPillsIfNeeded(int client)
{
	int item = GetPlayerWeaponSlot(client, L4D_SLOT_PILLS);
	if (item > MaxClients && IsValidEntity(item))
		return;
	GiveItemIfEntityBudgetAllows(client, "pain_pills");
}

bool GiveItemIfEntityBudgetAllows(int client, const char[] item)
{
	if (!HasEntityBudgetForAutoGive(client, item))
		return false;
	BypassAndExecuteCommand(client, "give", item);
	return true;
}

bool HasEntityBudgetForAutoGive(int client, const char[] context)
{
	int entityCount = GetEntityCount();
	int maxEntities = GetMaxEntities();
	if (entityCount + AUTO_GIVE_ENTITY_RESERVE < maxEntities)
		return true;

	LogError("[AutoGive] skipped %s for %N: entity count too high (%d/%d)", context, client, entityCount, maxEntities);
	return false;
}

void RestoreHealth()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsSurvivor(i))
			continue;
		BypassAndExecuteCommand(i, "give", "health");
		SetEntPropFloat(i, Prop_Send, "m_healthBuffer", 0.0);
		SetEntProp(i, Prop_Send, "m_currentReviveCount", 0);
		SetEntProp(i, Prop_Send, "m_bIsOnThirdStrike", false);
	}
}

void ApplyHealFloorTo50()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsSurvivor(i) || !IsPlayerAlive(i))
			continue;
		int hp = GetEntProp(i, Prop_Send, "m_iHealth");
		if (hp < 50)
			SetEntProp(i, Prop_Send, "m_iHealth", 50);

		SetEntProp(i, Prop_Send, "m_currentReviveCount", 0);
		SetEntProp(i, Prop_Send, "m_bIsOnThirdStrike", false);
		SetEntProp(i, Prop_Send, "m_isGoingToDie", false);
	}
}

void BypassAndExecuteCommand(int client, const char[] cmd, const char[] arg1)
{
	int flags = GetCommandFlags(cmd);
	SetCommandFlags(cmd, flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, "%s %s", cmd, arg1);
	SetCommandFlags(cmd, flags);
}

void BypassAndExecuteCommandNoArgs(int client, const char[] cmd)
{
	int flags = GetCommandFlags(cmd);
	SetCommandFlags(cmd, flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, "%s", cmd);
	SetCommandFlags(cmd, flags);
}

void AnnounceBW(int client)
{
	if (!IsValidClient(client) || GetClientTeam(client) != 2)
		return;

	if (g_cvBWTeam.BoolValue)
	{
		CPrintToChatAll("%t", "Server_PromptsAlreadyBlackWhiteGive", client);
		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsValidClient(i) && GetClientTeam(i) == 2)
			{
				SetGlobalTransTarget(i);
				PrintHintText(i, "%t", "Server_PromptBlackWhiteHintOther", client);
			}
		}
	}
	else
	{
		CPrintToChat(client, "%t", "Server_PromptBlackWhiteTreatSoon");
		SetGlobalTransTarget(client);
		PrintHintText(client, "%t", "Server_PromptBlackWhiteHintSelf");
	}

	if (g_bwSound[0] != '\0' && g_bwSound[0] != ' ')
	{
		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsValidClient(i) && GetClientTeam(i) == 2)
				EmitSoundToClient(i, g_bwSound);
		}
	}
}

public Action Timer_CheckBW(Handle timer, any userid)
{
	int client = GetClientOfUserId(userid);
	if (!IsValidClient(client) || GetClientTeam(client) != 2)
		return Plugin_Stop;

	if (g_cvBWEnable.BoolValue && view_as<bool>(GetEntProp(client, Prop_Send, "m_bIsOnThirdStrike")) && !g_bwAnnounced[client])
	{
		AnnounceBW(client);
		g_bwAnnounced[client] = true;
	}
	return Plugin_Stop;
}

public void CvarChanged_BWSound(ConVar convar, const char[] oldValue, const char[] newValue)
{
	convar.GetString(g_bwSound, sizeof(g_bwSound));
	if (g_bwSound[0] != '\0' && g_bwSound[0] != ' ')
		PrecacheSound(g_bwSound, true);
}

public void Event_ReviveSuccess(Event event, const char[] name, bool dontBroadcast)
{
	int subject = GetClientOfUserId(event.GetInt("subject"));
	if (IsValidClient(subject) && GetClientTeam(subject) == 2)
		CreateTimer(0.1, Timer_CheckBW, GetClientUserId(subject), TIMER_FLAG_NO_MAPCHANGE);
}

public void Event_HealSuccess(Event event, const char[] name, bool dontBroadcast)
{
	int subject = GetClientOfUserId(event.GetInt("subject"));
	if (IsValidClient(subject) && GetClientTeam(subject) == 2)
		g_bwAnnounced[subject] = false;
}

public void Event_DefibUsed(Event event, const char[] name, bool dontBroadcast)
{
	int subject = GetClientOfUserId(event.GetInt("subject"));
	if (IsValidClient(subject) && GetClientTeam(subject) == 2)
		g_bwAnnounced[subject] = false;
}

public Action OnNormalSound(int clients[64], int &numClients, char sample[PLATFORM_MAX_PATH],
                            int &entity, int &channel, float &volume, int &level, int &pitch, int &flags)
{
	if (!g_cvBlockFireworksSound.BoolValue)
		return Plugin_Continue;
	return (StrContains(sample, "firewerks", true) > -1 && !IsRealismORCoop()) ? Plugin_Stop : Plugin_Continue;
}

public Action OnAmbientSound(char sample[PLATFORM_MAX_PATH], int &entity, float &volume,
                             int &level, int &pitch, float pos[3], int &flags, float &delay)
{
	if (!g_cvBlockFireworksSound.BoolValue)
		return Plugin_Continue;
	return (StrContains(sample, "firewerks", true) > -1 && !IsRealismORCoop()) ? Plugin_Stop : Plugin_Continue;
}

bool IsSurvivor(int client)
{
	return IsValidClient(client) && GetClientTeam(client) == 2;
}

bool IsRealismORCoop()
{
	ConVar h = FindConVar("l4d_ready_cfg_name");
	if (h == null)
		return false;

	char cfg[120];
	h.GetString(cfg, sizeof(cfg));
	return StrContains(cfg, "AnneCoop", false) != -1 || StrContains(cfg, "AnneRealism", false) != -1;
}
