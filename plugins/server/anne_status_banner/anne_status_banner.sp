#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>
#include <anne_ai_version>
#undef REQUIRE_PLUGIN
#include <confogl>

#define PLUGIN_VERSION "2.0.0"
#define IsValidClient(%1) (1 <= (%1) <= MaxClients && IsClientInGame(%1))

public Plugin myinfo =
{
	name = "Anne Server Difficulty & SI Status Banner",
	author = "Caibiii, 夜羽真白, 东 (Decoupled for L4d2_plugins)",
	description = "Pure !xx / round-start / join difficulty, SI wave, AI level, and weapon tier status banner without OnGameFrame or suicide side effects.",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

ConVar g_hCvarInfectedTime;
ConVar g_hCvarInfectedLimit;
ConVar g_hCvarTankBhop;
ConVar g_hCvarWeapon;
ConVar g_hCvarWeaponGuard;
ConVar g_hCvarPluginVersion;
ConVar g_hCvarAiDynamicEnable;
ConVar g_hCvarAiCurrentLevel;
ConVar g_hCvarAiCurrentMode;
ConVar g_hCvarAiFixedLevel;

int g_iCommonLimit = 0;
int g_iCommonTime = 0;
int g_iTankBhop = 0;
int g_iWeapon = 0;
char g_sPluginVersion[64];

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	MarkNativeAsOptional("LGO_GetConfigName");
	return APLRes_Success;
}

public void OnPluginStart()
{
	LoadTranslations("text.phrases");

	g_hCvarInfectedTime = FindConVar("versus_special_respawn_interval");
	g_hCvarInfectedLimit = FindConVar("l4d_infected_limit");
	g_hCvarTankBhop = FindConVar("ai_Tank_Bhop");
	RefreshDynamicAiCvars();

	g_hCvarWeapon = CreateConVar("ZonemodWeapon", "0", "当前武器平衡档位标识 (0=Anne, 1=ZoneMod, 2=Anne+)", FCVAR_NONE);
	g_hCvarWeaponGuard = CreateConVar("anne_weapon_tier_exec_enable", "1", "ZonemodWeapon 变化时是否自动执行 vote/weapon/*.cfg 并拦截低特 Anne+ 档位 (0/1)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_hCvarPluginVersion = CreateConVar("AnnePluginVersion", "Latest", "显示的 Anne 插件包版本标识");

	if (g_hCvarInfectedTime != null)
	{
		HookConVarChange(g_hCvarInfectedTime, Cvar_InfectedTime);
		g_iCommonTime = g_hCvarInfectedTime.IntValue;
	}
	if (g_hCvarInfectedLimit != null)
	{
		HookConVarChange(g_hCvarInfectedLimit, Cvar_InfectedLimit);
		g_iCommonLimit = g_hCvarInfectedLimit.IntValue;
	}
	if (g_hCvarTankBhop != null)
	{
		HookConVarChange(g_hCvarTankBhop, CvarTankBhop);
		g_iTankBhop = g_hCvarTankBhop.IntValue;
	}

	HookConVarChange(g_hCvarWeapon, CvarWeapon);
	HookConVarChange(g_hCvarPluginVersion, CvarPluginVersion);
	g_iWeapon = g_hCvarWeapon.IntValue;
	g_hCvarPluginVersion.GetString(g_sPluginVersion, sizeof(g_sPluginVersion));

	RegConsoleCmd("sm_xx", Command_InfectedStatus, "Show current server SI, AI difficulty, and weapon status");
	HookEvent("round_start", Event_RoundStart);
}

public void OnAllPluginsLoaded()
{
	RefreshDynamicAiCvars();
	if (g_hCvarInfectedTime == null)
	{
		g_hCvarInfectedTime = FindConVar("versus_special_respawn_interval");
		if (g_hCvarInfectedTime != null)
		{
			HookConVarChange(g_hCvarInfectedTime, Cvar_InfectedTime);
			g_iCommonTime = g_hCvarInfectedTime.IntValue;
		}
	}
	if (g_hCvarInfectedLimit == null)
	{
		g_hCvarInfectedLimit = FindConVar("l4d_infected_limit");
		if (g_hCvarInfectedLimit != null)
		{
			HookConVarChange(g_hCvarInfectedLimit, Cvar_InfectedLimit);
			g_iCommonLimit = g_hCvarInfectedLimit.IntValue;
		}
	}
	if (g_hCvarTankBhop == null)
	{
		g_hCvarTankBhop = FindConVar("ai_Tank_Bhop");
		if (g_hCvarTankBhop != null)
		{
			HookConVarChange(g_hCvarTankBhop, CvarTankBhop);
			g_iTankBhop = g_hCvarTankBhop.IntValue;
		}
	}
}

public void OnPluginEnd()
{
	g_hCvarWeapon.RestoreDefault();
}

public void OnConfigsExecuted()
{
	if (g_hCvarWeaponGuard.BoolValue)
		EnforceAnneWeapon();
}

public void Cvar_InfectedTime(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_iCommonTime = convar.IntValue;
}

public void Cvar_InfectedLimit(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_iCommonLimit = convar.IntValue;
	if (!g_hCvarWeaponGuard.BoolValue)
		return;

	char tags[64];
	tags[0] = '\0';
	ConVar readyCfgName = FindConVar("l4d_ready_cfg_name");
	if (readyCfgName != null)
		readyCfgName.GetString(tags, sizeof(tags));

	if (g_iWeapon == 2 && g_iCommonLimit < 10
		&& (StrContains(tags, "WitchParty", false) != -1
			|| StrContains(tags, "AllCharger", false) != -1
			|| StrContains(tags, "AnneHappy", false) != -1))
	{
		ServerCommand("sm_cvar ZonemodWeapon 0");
		CPrintToChatAll("%t", "Text_NotExceed10SpecialAnne");
	}
}

public void CvarTankBhop(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_iTankBhop = convar.IntValue;
}

public void CvarPluginVersion(ConVar convar, const char[] oldValue, const char[] newValue)
{
	strcopy(g_sPluginVersion, sizeof(g_sPluginVersion), newValue);
	if (g_hCvarWeaponGuard.BoolValue)
		EnforceAnneWeapon();
}

bool EnforceAnneWeapon()
{
	if (g_iWeapon == 0 || AnneAI_UsesLegacyWeaponRules())
		return false;

	char mode[64];
	mode[0] = '\0';
	if (GetFeatureStatus(FeatureType_Native, "LGO_GetConfigName") == FeatureStatus_Available)
		LGO_GetConfigName(mode, sizeof(mode));

	if (mode[0] == '\0')
	{
		ConVar ready = FindConVar("l4d_ready_cfg_name");
		if (ready == null)
			return false;
		ready.GetString(mode, sizeof(mode));
		if (StrContains(mode, "AnneHappy", false) != 0 || StrContains(mode, "HardCore", false) != -1)
			return false;
	}
	else if (!StrEqual(mode, "annehappy", false))
	{
		return false;
	}

	g_hCvarWeapon.IntValue = 0;
	return true;
}

public void CvarWeapon(ConVar convar, const char[] oldValue, const char[] newValue)
{
	g_iWeapon = convar.IntValue;
	if (!g_hCvarWeaponGuard.BoolValue)
		return;
	if (EnforceAnneWeapon())
		return;

	char tags[64];
	tags[0] = '\0';
	ConVar readyCfgName = FindConVar("l4d_ready_cfg_name");
	if (readyCfgName != null)
		readyCfgName.GetString(tags, sizeof(tags));

	if (g_iWeapon == 1)
	{
		ServerCommand("exec vote/weapon/zonemod.cfg");
	}
	else if (g_iWeapon == 0)
	{
		ServerCommand("exec vote/weapon/AnneHappy.cfg");
	}
	else if (g_iWeapon == 2)
	{
		if (g_iCommonLimit >= 10 || StrContains(tags, "Alone", false) != -1 || StrContains(tags, "1vHunters", false) != -1)
		{
			ServerCommand("exec vote/weapon/AnneHappyPlus.cfg");
		}
		else
		{
			CPrintToChatAll("%t", "Text_CannotUseAnneHappyPlus");
			ServerCommand("sm_cvar ZonemodWeapon 0");
		}
	}
}

void PrintBannerInfo(int client = 0, bool broadcastAll = true)
{
	if (broadcastAll)
	{
		for (int i = 1; i <= MaxClients; i++)
		{
			if (IsClientInGame(i) && (!IsFakeClient(i) || IsClientSourceTV(i)))
				PrintInfoToClient(i);
		}
		PrintTraitorStatus();
		return;
	}

	PrintInfoToClient(client);
	PrintTraitorStatus(client, false);
}

void AppendChatPart(char[] buffer, int maxlen, const char[] part)
{
	if (part[0] == '\0')
		return;
	if (buffer[0] == '\0')
		strcopy(buffer, maxlen, part);
	else
		Format(buffer, maxlen, "%s %s", buffer, part);
}

void PrintInfoToClient(int client)
{
	if (!IsValidClient(client))
		return;

	SetGlobalTransTarget(client);

	char line1[384], line2[256], line3[384], part[192], weaponName[16], spawnMode[32];
	line1[0] = '\0';
	line3[0] = '\0';

	bool archivedAi = AnneAI_IsArchivedVersion();
	if (archivedAi)
		FormatEx(line1, sizeof(line1), "%t", "Text_ArchivedAiPreset");
	else if (g_hCvarTankBhop != null)
		FormatEx(line1, sizeof(line1), "%t", g_iTankBhop > 0 ? "Text_TankBhopOn" : "Text_TankBhopOff");

	strcopy(weaponName, sizeof(weaponName), g_iWeapon > 1 ? "Anne+" : (g_iWeapon > 0 ? "Zone" : "Anne"));
	FormatEx(part, sizeof(part), "%t", "Text_Weapon", weaponName);
	AppendChatPart(line1, sizeof(line1), part);

	if (BuildAiDifficultyText(client, part, sizeof(part)))
		AppendChatPart(line1, sizeof(line1), part);

	if (g_sPluginVersion[0] == '\0')
		g_hCvarPluginVersion.GetString(g_sPluginVersion, sizeof(g_sPluginVersion));

	ConVar autoSpawnTimeControl = FindConVar("inf_EnableAutoSpawnTime");
	FormatEx(spawnMode, sizeof(spawnMode), "%T",
		(autoSpawnTimeControl != null && autoSpawnTimeControl.BoolValue) ? "Text_SpawnAuto" : "Text_SpawnFixed",
		client);
	FormatEx(line2, sizeof(line2), "%t", "Text_SpecialInfected", spawnMode, g_iCommonLimit, g_iCommonTime, g_sPluginVersion);

	ConVar spawnDistanceMin = FindConVar("inf_SpawnDistanceMin");
	if (spawnDistanceMin != null)
	{
		FormatEx(part, sizeof(part), "%t", "Text_SpawnDistanceMin", spawnDistanceMin.IntValue);
		AppendChatPart(line3, sizeof(line3), part);
	}

	ConVar teleportCheckTime = FindConVar("inf_TeleportCheckTime");
	if (teleportCheckTime != null)
	{
		FormatEx(part, sizeof(part), "%t", "Text_TeleportUnseen", teleportCheckTime.IntValue);
		AppendChatPart(line3, sizeof(line3), part);
	}

	ConVar returnBlood = FindConVar("ReturnBlood");
	if (returnBlood != null && returnBlood.IntValue > 0)
	{
		FormatEx(part, sizeof(part), "%t", "Text_ReturnBloodOn");
		AppendChatPart(line3, sizeof(line3), part);
	}

	if (!archivedAi)
	{
		ConVar tankConsume = FindConVar("ai_TankConsume");
		if (tankConsume != null && tankConsume.IntValue > 0)
		{
			FormatEx(part, sizeof(part), "%t", "Text_TankConsumeOn");
			AppendChatPart(line3, sizeof(line3), part);
		}
	}

	CPrintToChat(client, "%s", line1);
	CPrintToChat(client, "%s", line2);
	if (line3[0] != '\0')
		CPrintToChat(client, "%s", line3);
}

void PrintTraitorStatus(int client = 0, bool all = true)
{
	if (AnneAI_GetVersionMonth() < 202607)
		return;

	ConVar traitorEnable = FindConVar("inf_traitor_enable");
	ConVar traitorMaxSlots = FindConVar("inf_traitor_max_slots");
	if (traitorEnable == null || traitorMaxSlots == null)
		return;

	char phrase[64];
	strcopy(phrase, sizeof(phrase), traitorEnable.BoolValue ? "Text_TraitorStatusEnabled" : "Text_TraitorStatusDisabled");
	if (!TranslationPhraseExists(phrase))
		return;

	int slots = traitorMaxSlots.IntValue;
	if (all)
		CPrintToChatAll("%t", phrase, slots);
	else if (IsValidClient(client))
		CPrintToChat(client, "%t", phrase, slots);
}

void RefreshDynamicAiCvars()
{
	if (g_hCvarAiDynamicEnable == null)
		g_hCvarAiDynamicEnable = FindConVar("ah_ai_dynamic_enable");
	if (g_hCvarAiCurrentLevel == null)
		g_hCvarAiCurrentLevel = FindConVar("ah_ai_dynamic_current_level");
	if (g_hCvarAiCurrentMode == null)
		g_hCvarAiCurrentMode = FindConVar("ah_ai_dynamic_current_mode");
	if (g_hCvarAiFixedLevel == null)
		g_hCvarAiFixedLevel = FindConVar("ah_ai_dynamic_fixed_level");
}

bool BuildAiDifficultyText(int langClient, char[] buffer, int maxlen)
{
	if (!AnneAI_IsDynamicDifficultyAvailable())
		return false;

	RefreshDynamicAiCvars();
	if (g_hCvarAiCurrentLevel == null)
		return false;
	if (g_hCvarAiDynamicEnable != null && !g_hCvarAiDynamicEnable.BoolValue)
		return false;

	int level = g_hCvarAiCurrentLevel.IntValue;
	int mode = g_hCvarAiCurrentMode != null ? g_hCvarAiCurrentMode.IntValue : 0;
	int fixedLevel = g_hCvarAiFixedLevel != null ? g_hCvarAiFixedLevel.IntValue : 0;

	if (level <= 0 && fixedLevel > 0)
	{
		level = fixedLevel;
		mode = 1;
	}

	char modeName[16], levelName[16], levelPhrase[32];
	FormatEx(modeName, sizeof(modeName), "%T", mode > 0 ? "Text_AiModeFixed" : "Text_AiModeAuto", langClient);
	GetAiLevelPhrase(level, levelPhrase, sizeof(levelPhrase));
	FormatEx(levelName, sizeof(levelName), "%T", levelPhrase, langClient);
	FormatEx(buffer, maxlen, "%T", "Text_AiDifficulty", langClient, modeName, levelName);
	return true;
}

void GetAiLevelPhrase(int level, char[] buffer, int maxlen)
{
	switch (level)
	{
		case 1: strcopy(buffer, maxlen, "Text_AiLevelEasy");
		case 2: strcopy(buffer, maxlen, "Text_AiLevelNormal");
		case 3: strcopy(buffer, maxlen, "Text_AiLevelHard");
		case 4: strcopy(buffer, maxlen, "Text_AiLevelExpert");
		case 5: strcopy(buffer, maxlen, "Text_AiLevelExtreme");
		case 6: strcopy(buffer, maxlen, "Text_AiLevelNeri");
		default: strcopy(buffer, maxlen, "Text_AiLevelPending");
	}
}

public Action Command_InfectedStatus(int client, int args)
{
	if (client > 0)
		PrintBannerInfo(client, false);
	else
		PrintBannerInfo(0, true);
	return Plugin_Handled;
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	PrintBannerInfo(0, true);
}

public void OnClientPutInServer(int client)
{
	if (IsValidClient(client) && !IsFakeClient(client))
	{
		PrintBannerInfo(client, false);
	}
}
