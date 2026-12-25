#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <clientprefs>
#include <colors>

#undef REQUIRE_PLUGIN
#include <l4dstats>
#include <confogl>
#include <left4dhooks>
#include <rpg>

#define PLUGIN_VERSION "2.2.1"
#define SERVER_AUTO_STOP_MINUTES (30 * 60)
#define PERMANENT_DISABLE_MINUTES (10 * 60)
#define GUIDE_MENU_TIMEOUT 60
#define MODE_BLOCK_NOTICE_INTERVAL 3
#define MAX_CUSTOM_CATEGORIES 12
#define MAX_CUSTOM_ITEMS 32

enum GuideParent
{
	GuideParent_Home = 0,
	GuideParent_Coop,
	GuideParent_Versus
};

enum struct CustomCategory
{
	char id[32];
	char title[96];
	int itemCount;
}

public Plugin myinfo =
{
	name = "Anne Server Mode Guide (服务器模式与难度引导菜单)",
	author = "morzlee",
	description = "配置驱动的多模式服务器玩法选择与新人安全屋引导菜单（支持单人/合作多特/对抗分级切换）",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

static const char g_sSoloConfigs[][] =
{
	"hunters",
	"alone",
	"purecoop_solo",
	"purerealism_solo",
	"puremutation4_solo"
};

static const char g_sSoloPhrases[][] =
{
	"NPG_Mode_HTTraining",
	"NPG_Mode_Alone",
	"NPG_Mode_PureCoopSolo",
	"NPG_Mode_PureRealismSolo",
	"NPG_Mode_PureMutationSolo"
};

static const char g_sEasyConfigs[][] =
{
	"coop",
	"purecoop"
};

static const char g_sEasyPhrases[][] =
{
	"NPG_Mode_AnneCoop",
	"NPG_Mode_PureCoop"
};

static const char g_sNormalConfigs[][] =
{
	"annehappy",
	"mutation4",
	"puremutation4",
	"realism",
	"purerealism"
};

static const char g_sNormalPhrases[][] =
{
	"NPG_Mode_AnneHappy",
	"NPG_Mode_AnneMutation",
	"NPG_Mode_PureMutation",
	"NPG_Mode_AnneRealism",
	"NPG_Mode_PureRealism"
};

static const char g_sHardConfigs[][] =
{
	"annehappy_hardcore",
	"annehappy_shotgun",
	"purecommunity5"
};

static const char g_sHardPhrases[][] =
{
	"NPG_Mode_AnneHardcore",
	"NPG_Mode_AnneShotgun",
	"NPG_Mode_PureCommunity5"
};

static const char g_sFunConfigs[][] =
{
	"allcharger",
	"witchparty"
};

static const char g_sFunPhrases[][] =
{
	"NPG_Mode_AllCharger",
	"NPG_Mode_WitchParty"
};

static const char g_sVersus1Configs[][] =
{
	"zm1v1", "nextmod1v1", "amrv1v1", "eq1v1", "zh1v1"
};

static const char g_sVersus1Names[][] =
{
	"1v1 ZoneMod", "1v1 NextMod", "1v1 Acemod RV", "1v1 EQ", "1v1 ZoneHunters"
};

static const char g_sVersus2Configs[][] =
{
	"zm2v2", "nextmod2v2", "amrv2v2", "eq2v2", "zh2v2"
};

static const char g_sVersus2Names[][] =
{
	"2v2 ZoneMod", "2v2 NextMod", "2v2 Acemod RV", "2v2 EQ", "2v2 ZoneHunters"
};

static const char g_sVersus3Configs[][] =
{
	"zm3v3", "nextmod3v3", "amrv3v3", "eq3v3", "zh3v3"
};

static const char g_sVersus3Names[][] =
{
	"3v3 ZoneMod", "3v3 NextMod", "3v3 Acemod RV", "3v3 EQ", "3v3 ZoneHunters"
};

static const char g_sVersus4Configs[][] =
{
	"zonemod",
	"zoneretro",
	"neomod",
	"nextmod",
	"pmelite",
	"deadman",
	"acemodrv",
	"eq",
	"apex",
	"zonehunters"
};

static const char g_sVersus4Names[][] =
{
	"ZoneMod 4v4",
	"ZoneMod Retro 4v4",
	"NeoMod 4v4",
	"NextMod 4v4",
	"Promod Elite 4v4",
	"Deadman 4v4",
	"Acemod RV 4v4",
	"Equilibrium 4v4",
	"Apex 4v4",
	"ZoneHunters 4v4"
};

bool g_bUseCustomConfig = false;
int g_iCustomCatCount = 0;
CustomCategory g_CustomCats[MAX_CUSTOM_CATEGORIES];
char g_sCustomItemCfg[MAX_CUSTOM_CATEGORIES][MAX_CUSTOM_ITEMS][64];
char g_sCustomItemLabel[MAX_CUSTOM_CATEGORIES][MAX_CUSTOM_ITEMS][96];

bool g_bAutoShown[MAXPLAYERS + 1];
bool g_bL4DStatsAvailable = false;
bool g_bConfoglAvailable = false;
bool g_bLeft4DHooksAvailable = false;
bool g_bRpgAvailable = false;
int g_iRetryCount[MAXPLAYERS + 1];
bool g_bSafeReturnPositionSet[MAXPLAYERS + 1];
float g_vSafeReturnPosition[MAXPLAYERS + 1][3];
bool g_bFallbackSafeReturnPositionSet = false;
float g_vFallbackSafeReturnPosition[3];
int g_iLastModeBlockNotice[MAXPLAYERS + 1];

Handle g_hPromptCookie = null;

ConVar g_hEnabled = null;
ConVar g_hInitialDelay = null;
ConVar g_hRetryDelay = null;
ConVar g_hMaxRetries = null;
ConVar g_hServerAutoStopMinutes = null;
ConVar g_hPermanentDisableMinutes = null;
ConVar g_hSuppressWhenModeLoaded = null;
ConVar g_hConfigFile = null;
ConVar g_hMatchCmd = null;

public void OnPluginStart()
{
	LoadTranslations("new_player_guide.phrases");

	g_hEnabled = CreateConVar("sm_anne_mode_guide_enable", "1", "是否启用进服自动弹出玩法模式引导菜单 (0=关闭自动弹窗仅手动指令打开, 1=开启)", _, true, 0.0, true, 1.0);
	g_hInitialDelay = CreateConVar("sm_anne_mode_guide_initial_delay", "1.0", "玩家入服后首次检查玩法引导弹窗的延迟秒数", _, true, 1.0, true, 120.0);
	g_hRetryDelay = CreateConVar("sm_anne_mode_guide_retry_delay", "5.0", "等待时长与偏好数据就绪的重试间隔秒数", _, true, 1.0, true, 60.0);
	g_hMaxRetries = CreateConVar("sm_anne_mode_guide_max_retries", "10", "等待玩家时长/偏好数据的最大重试次数", _, true, 0.0, true, 30.0);
	g_hServerAutoStopMinutes = CreateConVar("sm_anne_mode_guide_server_stop_minutes", "1800", "玩家本服时长达到多少分钟后自动停止进服弹窗引导", _, true, 0.0, true, 100000.0);
	g_hPermanentDisableMinutes = CreateConVar("sm_anne_mode_guide_permanent_disable_minutes", "600", "玩家本服时长达到多少分钟后解锁永久关闭弹窗选项", _, true, 0.0, true, 100000.0);
	g_hSuppressWhenModeLoaded = CreateConVar("sm_anne_mode_guide_suppress_mode_loaded", "1", "当服务器已加载 Confogl 比赛模式时是否抑制自动弹窗", _, true, 0.0, true, 1.0);
	g_hConfigFile = CreateConVar("sm_anne_mode_guide_config", "configs/mode_guide_menu.cfg", "可选自定义模式菜单 KeyValues 配置文件路径（相对于 sourcemod 目录，不存在时使用内置预设）");
	g_hMatchCmd = CreateConVar("sm_anne_mode_guide_cmd", "sm_match", "点击菜单项时触发的切模式指令名称（默认 sm_match）");

	g_hPromptCookie = RegClientCookie("anne_mode_guide_prompt", "Enable or disable automatic mode guide prompt", CookieAccess_Private);

	RegConsoleCmd("sm_guide", Command_Guide, "打开服务器玩法与模式引导菜单");
	RegConsoleCmd("sm_modes", Command_Guide, "打开服务器玩法与模式引导菜单");
	RegConsoleCmd("sm_modeguide", Command_Guide, "打开服务器玩法与模式引导菜单");
	RegConsoleCmd("sm_anneguide", Command_Guide, "打开服务器玩法与模式引导菜单");
	RegAdminCmd("sm_guide_reload", Command_ReloadGuideConfig, ADMFLAG_CONFIG, "重新加载 mode_guide_menu.cfg 模式菜单配置");

	HookEvent("player_team", Event_PlayerTeam, EventHookMode_Post);
	HookEvent("player_spawn", Event_PlayerSpawn, EventHookMode_Post);
	HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy);

	AutoExecConfig(true, "anne_mode_guide");
	RefreshLibraries();
	LoadCustomModeConfig();
	ResetSafeReturnPositions();
	CreateTimer(0.5, Timer_CaptureSafeReturnPositions, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void OnConfigsExecuted()
{
	LoadCustomModeConfig();
}

public Action Command_ReloadGuideConfig(int client, int args)
{
	LoadCustomModeConfig();
	ReplyToCommand(client, "[ModeGuide] Reloaded config (custom_categories=%d, using_custom=%d).", g_iCustomCatCount, g_bUseCustomConfig ? 1 : 0);
	return Plugin_Handled;
}

void LoadCustomModeConfig()
{
	g_bUseCustomConfig = false;
	g_iCustomCatCount = 0;

	char relPath[PLATFORM_MAX_PATH];
	g_hConfigFile.GetString(relPath, sizeof(relPath));
	TrimString(relPath);
	if (relPath[0] == '\0')
	{
		return;
	}

	char fullPath[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, fullPath, sizeof(fullPath), "%s", relPath);
	if (!FileExists(fullPath))
	{
		return;
	}

	KeyValues kv = new KeyValues("ModeGuideMenu");
	if (!kv.ImportFromFile(fullPath))
	{
		LogError("[mode_guide_menu] Failed parsing %s; falling back to built-in presets.", fullPath);
		delete kv;
		return;
	}

	if (kv.GotoFirstSubKey())
	{
		do
		{
			if (g_iCustomCatCount >= MAX_CUSTOM_CATEGORIES)
			{
				break;
			}
			int catIdx = g_iCustomCatCount;
			kv.GetSectionName(g_CustomCats[catIdx].id, sizeof(CustomCategory::id));
			kv.GetString("title", g_CustomCats[catIdx].title, sizeof(CustomCategory::title), g_CustomCats[catIdx].id);
			g_CustomCats[catIdx].itemCount = 0;

			if (kv.JumpToKey("items", false))
			{
				if (kv.GotoFirstSubKey(false))
				{
					do
					{
						int itemIdx = g_CustomCats[catIdx].itemCount;
						if (itemIdx >= MAX_CUSTOM_ITEMS)
						{
							break;
						}
						kv.GetSectionName(g_sCustomItemCfg[catIdx][itemIdx], sizeof(g_sCustomItemCfg[][]));
						kv.GetString(NULL_STRING, g_sCustomItemLabel[catIdx][itemIdx], sizeof(g_sCustomItemLabel[][]), g_sCustomItemCfg[catIdx][itemIdx]);
						if (g_sCustomItemCfg[catIdx][itemIdx][0] != '\0')
						{
							g_CustomCats[catIdx].itemCount++;
						}
					} while (kv.GotoNextKey(false));
					kv.GoBack();
				}
				kv.GoBack();
			}

			if (g_CustomCats[catIdx].itemCount > 0)
			{
				g_iCustomCatCount++;
			}
		} while (kv.GotoNextKey());
	}

	delete kv;
	g_bUseCustomConfig = (g_iCustomCatCount > 0);
}

public void OnMapStart()
{
	ResetSafeReturnPositions();
	CreateTimer(1.0, Timer_CaptureSafeReturnPositions, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void OnAllPluginsLoaded()
{
	RefreshLibraries();
}

public void OnLibraryAdded(const char[] name)
{
	RefreshLibraries();
}

public void OnLibraryRemoved(const char[] name)
{
	RefreshLibraries();
}

public void OnClientPutInServer(int client)
{
	g_bAutoShown[client] = false;
	g_iRetryCount[client] = 0;
	g_bSafeReturnPositionSet[client] = false;
	g_iLastModeBlockNotice[client] = 0;

	if (IsValidHumanClient(client))
	{
		QueueAutoGuide(client, g_hInitialDelay.FloatValue);
	}
}

public void OnClientDisconnect(int client)
{
	g_bAutoShown[client] = false;
	g_iRetryCount[client] = 0;
	g_bSafeReturnPositionSet[client] = false;
	g_iLastModeBlockNotice[client] = 0;
}

public void l4dstats_SuccessGetPlayerTime(int client)
{
	QueueAutoGuide(client, 0.1);
}

public Action Event_PlayerTeam(Event event, const char[] name, bool dontBroadcast)
{
	int userid = event.GetInt("userid");
	int client = GetClientOfUserId(userid);
	int team = event.GetInt("team");

	if (team == 2)
	{
		CreateTimer(0.2, Timer_CaptureClientSafeReturnPosition, userid, TIMER_FLAG_NO_MAPCHANGE);
	}
	else if (1 <= client <= MaxClients)
	{
		g_bSafeReturnPositionSet[client] = false;
	}

	if (team == 2 || team == 3)
	{
		QueueAutoGuide(client, 1.0);
	}

	return Plugin_Continue;
}

public Action Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
	int userid = event.GetInt("userid");
	int client = GetClientOfUserId(userid);
	if (1 <= client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == 2)
	{
		CreateTimer(0.2, Timer_CaptureClientSafeReturnPosition, userid, TIMER_FLAG_NO_MAPCHANGE);
	}
	return Plugin_Continue;
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
	ResetSafeReturnPositions();
	CreateTimer(0.5, Timer_CaptureSafeReturnPositions, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action L4D_OnFirstSurvivorLeftSafeArea(int client)
{
	if (!ShouldBlockUntilModeSelected())
	{
		return Plugin_Continue;
	}

	TeleportSurvivorToSafeReturnPosition(client);
	if (IsValidHumanClient(client))
	{
		int now = GetTime();
		if (g_iLastModeBlockNotice[client] == 0 || now - g_iLastModeBlockNotice[client] >= MODE_BLOCK_NOTICE_INTERVAL)
		{
			g_iLastModeBlockNotice[client] = now;
			CPrintToChat(client, "%t", "NPG_ModeSelectionRequired");
			ShowMainGuideMenu(client, GUIDE_MENU_TIMEOUT);
		}
	}

	return Plugin_Handled;
}

public Action Command_Guide(int client, int args)
{
	if (!IsValidHumanClient(client))
	{
		return Plugin_Handled;
	}

	ShowMainGuideMenu(client, GUIDE_MENU_TIMEOUT);
	return Plugin_Handled;
}

void QueueAutoGuide(int client, float delay)
{
	if (!IsValidHumanClient(client) || g_bAutoShown[client])
	{
		return;
	}

	CreateTimer(delay, Timer_AutoGuide, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_AutoGuide(Handle timer, any userid)
{
	int client = GetClientOfUserId(userid);
	if (!IsValidHumanClient(client))
	{
		return Plugin_Stop;
	}

	TryAutoGuide(client);
	return Plugin_Stop;
}

void TryAutoGuide(int client)
{
	if (!g_hEnabled.BoolValue || g_bAutoShown[client])
	{
		return;
	}

	if (g_hSuppressWhenModeLoaded.BoolValue && IsServerModeLoaded())
	{
		return;
	}

	if (!IsFirstMapForAutoGuide())
	{
		return;
	}

	if (g_bL4DStatsAvailable)
	{
		if (!IsServerPlaytimeReady(client))
		{
			return;
		}
		int serverMinutes = GetServerMinutes(client);
		if (serverMinutes >= GetServerAutoStopMinutes())
		{
			return;
		}
	}

	bool preferenceReady;
	bool promptEnabled;
	GetGuidePromptPreference(client, preferenceReady, promptEnabled);
	if (!preferenceReady && RetryAutoGuide(client))
	{
		return;
	}

	if (preferenceReady && !promptEnabled)
	{
		return;
	}

	ShowMainGuideMenu(client, GUIDE_MENU_TIMEOUT);
	g_bAutoShown[client] = true;
}

bool RetryAutoGuide(int client)
{
	if (g_iRetryCount[client] >= g_hMaxRetries.IntValue)
	{
		return false;
	}

	g_iRetryCount[client]++;
	QueueAutoGuide(client, g_hRetryDelay.FloatValue);
	return true;
}

void ResetSafeReturnPositions()
{
	g_bFallbackSafeReturnPositionSet = false;
	for (int client = 1; client <= MaxClients; client++)
	{
		g_bSafeReturnPositionSet[client] = false;
		g_iLastModeBlockNotice[client] = 0;
	}
}

public Action Timer_CaptureSafeReturnPositions(Handle timer, any data)
{
	for (int client = 1; client <= MaxClients; client++)
	{
		CaptureSafeReturnPosition(client);
	}

	return Plugin_Stop;
}

public Action Timer_CaptureClientSafeReturnPosition(Handle timer, any userid)
{
	CaptureSafeReturnPosition(GetClientOfUserId(userid));
	return Plugin_Stop;
}

void CaptureSafeReturnPosition(int client)
{
	if (!IsValidAliveSurvivor(client))
	{
		return;
	}

	GetClientAbsOrigin(client, g_vSafeReturnPosition[client]);
	g_bSafeReturnPositionSet[client] = true;
	if (!g_bFallbackSafeReturnPositionSet)
	{
		g_vFallbackSafeReturnPosition[0] = g_vSafeReturnPosition[client][0];
		g_vFallbackSafeReturnPosition[1] = g_vSafeReturnPosition[client][1];
		g_vFallbackSafeReturnPosition[2] = g_vSafeReturnPosition[client][2];
		g_bFallbackSafeReturnPositionSet = true;
	}
}

void TeleportSurvivorToSafeReturnPosition(int client)
{
	if (!IsValidAliveSurvivor(client))
	{
		return;
	}

	float position[3];
	if (g_bSafeReturnPositionSet[client])
	{
		position[0] = g_vSafeReturnPosition[client][0];
		position[1] = g_vSafeReturnPosition[client][1];
		position[2] = g_vSafeReturnPosition[client][2];
	}
	else if (g_bFallbackSafeReturnPositionSet)
	{
		position[0] = g_vFallbackSafeReturnPosition[0];
		position[1] = g_vFallbackSafeReturnPosition[1];
		position[2] = g_vFallbackSafeReturnPosition[2];
	}
	else
	{
		return;
	}

	position[2] += 5.0;
	float velocity[3] = {0.0, 0.0, 0.0};
	TeleportEntity(client, position, NULL_VECTOR, velocity);
}

bool ShouldBlockUntilModeSelected()
{
	return g_hEnabled != null
		&& g_hEnabled.BoolValue
		&& g_bConfoglAvailable
		&& GetFeatureStatus(FeatureType_Native, "LGO_IsMatchModeLoaded") == FeatureStatus_Available
		&& !LGO_IsMatchModeLoaded();
}

bool IsValidAliveSurvivor(int client)
{
	return 1 <= client <= MaxClients
		&& IsClientInGame(client)
		&& IsPlayerAlive(client)
		&& GetClientTeam(client) == 2;
}

void ShowMainGuideMenu(int client, int timeout)
{
	char title[256];
	char serverHours[32];
	FormatServerPlaytime(client, GetServerMinutes(client), serverHours, sizeof(serverHours));
	FormatEx(title, sizeof(title), "%T", "NPG_MenuTitle", client, serverHours);

	Menu menu = new Menu(MainGuideMenuHandler);
	menu.SetTitle(title);

	if (g_bUseCustomConfig)
	{
		char idxKey[16];
		for (int i = 0; i < g_iCustomCatCount; i++)
		{
			FormatEx(idxKey, sizeof(idxKey), "cat_%d", i);
			menu.AddItem(idxKey, g_CustomCats[i].title);
		}
	}
	else
	{
		AddTranslatedMenuItem(menu, client, "solo", "NPG_CategorySolo");
		AddTranslatedMenuItem(menu, client, "coop", "NPG_CategoryCoop");
		AddTranslatedMenuItem(menu, client, "versus", "NPG_CategoryVersus");
	}

	bool preferenceReady;
	bool promptEnabled;
	GetGuidePromptPreference(client, preferenceReady, promptEnabled);
	if (preferenceReady && CanPersistGuidePreference(client))
	{
		AddTranslatedMenuItem(menu, client, "prompt_toggle", promptEnabled ? "NPG_PermanentDisable" : "NPG_PermanentEnable");
	}

	menu.ExitButton = true;
	menu.Display(client, timeout);
}

public int MainGuideMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_End)
	{
		delete menu;
	}
	else if (action == MenuAction_Select)
	{
		char info[64];
		menu.GetItem(param2, info, sizeof(info));
		if (strncmp(info, "cat_", 4) == 0)
		{
			int catIdx = StringToInt(info[4]);
			if (catIdx >= 0 && catIdx < g_iCustomCatCount)
			{
				ShowCustomCategoryMenu(param1, catIdx);
			}
		}
		else if (StrEqual(info, "solo"))
		{
			ShowSoloMenu(param1);
		}
		else if (StrEqual(info, "coop"))
		{
			ShowCoopProfileMenu(param1);
		}
		else if (StrEqual(info, "versus"))
		{
			ShowVersusSizeMenu(param1);
		}
		else if (StrEqual(info, "prompt_toggle"))
		{
			ToggleGuidePreference(param1);
		}
	}

	return 0;
}

void ShowCustomCategoryMenu(int client, int catIdx)
{
	Menu menu = new Menu(CustomCategoryMenuHandler);
	menu.SetTitle("%s", g_CustomCats[catIdx].title);
	for (int i = 0; i < g_CustomCats[catIdx].itemCount; i++)
	{
		menu.AddItem(g_sCustomItemCfg[catIdx][i], g_sCustomItemLabel[catIdx][i]);
	}
	menu.ExitBackButton = true;
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

public int CustomCategoryMenuHandler(Menu menu, MenuAction action, int client, int item)
{
	return HandleModeMenuAction(menu, action, client, item, GuideParent_Home);
}

void ShowSoloMenu(int client)
{
	Menu menu = CreateTranslatedModeMenu(client, "NPG_TitleSolo", g_sSoloConfigs, g_sSoloPhrases, sizeof(g_sSoloConfigs), SoloMenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowCoopProfileMenu(int client)
{
	Menu menu = CreateGuideMenu(client, "NPG_TitleCoopProfile", CoopProfileMenuHandler);
	AddTranslatedMenuItem(menu, client, "easy", "NPG_ProfileNew");
	AddTranslatedMenuItem(menu, client, "normal", "NPG_ProfileExperienced");
	AddTranslatedMenuItem(menu, client, "hard", "NPG_ProfileHardcore");
	AddTranslatedMenuItem(menu, client, "fun", "NPG_ProfileFun");
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

public int CoopProfileMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_End)
	{
		delete menu;
	}
	else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
	{
		ShowMainGuideMenu(param1, GUIDE_MENU_TIMEOUT);
	}
	else if (action == MenuAction_Select)
	{
		char info[32];
		menu.GetItem(param2, info, sizeof(info));
		if (StrEqual(info, "easy"))
		{
			ShowEasyMenu(param1);
		}
		else if (StrEqual(info, "normal"))
		{
			ShowNormalMenu(param1);
		}
		else if (StrEqual(info, "hard"))
		{
			ShowHardMenu(param1);
		}
		else if (StrEqual(info, "fun"))
		{
			ShowFunMenu(param1);
		}
	}

	return 0;
}

void ShowEasyMenu(int client)
{
	Menu menu = CreateTranslatedModeMenu(client, "NPG_TitleEasy", g_sEasyConfigs, g_sEasyPhrases, sizeof(g_sEasyConfigs), EasyMenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowNormalMenu(int client)
{
	Menu menu = CreateTranslatedModeMenu(client, "NPG_TitleNormal", g_sNormalConfigs, g_sNormalPhrases, sizeof(g_sNormalConfigs), NormalMenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowHardMenu(int client)
{
	Menu menu = CreateTranslatedModeMenu(client, "NPG_TitleHard", g_sHardConfigs, g_sHardPhrases, sizeof(g_sHardConfigs), HardMenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowFunMenu(int client)
{
	Menu menu = CreateTranslatedModeMenu(client, "NPG_TitleFun", g_sFunConfigs, g_sFunPhrases, sizeof(g_sFunConfigs), FunMenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowVersusSizeMenu(int client)
{
	Menu menu = CreateGuideMenu(client, "NPG_TitleVersusSize", VersusSizeMenuHandler);
	menu.AddItem("1v1", "1v1");
	menu.AddItem("2v2", "2v2");
	menu.AddItem("3v3", "3v3");
	menu.AddItem("4v4", "4v4");
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

public int VersusSizeMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	if (action == MenuAction_End)
	{
		delete menu;
	}
	else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
	{
		ShowMainGuideMenu(param1, GUIDE_MENU_TIMEOUT);
	}
	else if (action == MenuAction_Select)
	{
		char info[16];
		menu.GetItem(param2, info, sizeof(info));
		if (StrEqual(info, "1v1"))
		{
			ShowVersus1Menu(param1);
		}
		else if (StrEqual(info, "2v2"))
		{
			ShowVersus2Menu(param1);
		}
		else if (StrEqual(info, "3v3"))
		{
			ShowVersus3Menu(param1);
		}
		else if (StrEqual(info, "4v4"))
		{
			ShowVersus4Menu(param1);
		}
	}

	return 0;
}

void ShowVersus1Menu(int client)
{
	Menu menu = CreateNamedModeMenu(client, "NPG_TitleVersus1", g_sVersus1Configs, g_sVersus1Names, sizeof(g_sVersus1Configs), Versus1MenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowVersus2Menu(int client)
{
	Menu menu = CreateNamedModeMenu(client, "NPG_TitleVersus2", g_sVersus2Configs, g_sVersus2Names, sizeof(g_sVersus2Configs), Versus2MenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowVersus3Menu(int client)
{
	Menu menu = CreateNamedModeMenu(client, "NPG_TitleVersus3", g_sVersus3Configs, g_sVersus3Names, sizeof(g_sVersus3Configs), Versus3MenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

void ShowVersus4Menu(int client)
{
	Menu menu = CreateNamedModeMenu(client, "NPG_TitleVersus4", g_sVersus4Configs, g_sVersus4Names, sizeof(g_sVersus4Configs), Versus4MenuHandler);
	menu.Display(client, GUIDE_MENU_TIMEOUT);
}

public int SoloMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Home);
}

public int EasyMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Coop);
}

public int NormalMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Coop);
}

public int HardMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Coop);
}

public int FunMenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Coop);
}

public int Versus1MenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Versus);
}

public int Versus2MenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Versus);
}

public int Versus3MenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Versus);
}

public int Versus4MenuHandler(Menu menu, MenuAction action, int param1, int param2)
{
	return HandleModeMenuAction(menu, action, param1, param2, GuideParent_Versus);
}

int HandleModeMenuAction(Menu menu, MenuAction action, int client, int item, GuideParent parent)
{
	if (action == MenuAction_End)
	{
		delete menu;
	}
	else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
	{
		ShowParentMenu(client, parent);
	}
	else if (action == MenuAction_Select)
	{
		char config[64];
		char cmdName[32];
		menu.GetItem(item, config, sizeof(config));
		g_hMatchCmd.GetString(cmdName, sizeof(cmdName));
		TrimString(cmdName);
		if (cmdName[0] == '\0')
		{
			strcopy(cmdName, sizeof(cmdName), "sm_match");
		}
		FakeClientCommand(client, "%s %s", cmdName, config);
	}

	return 0;
}

void ShowParentMenu(int client, GuideParent parent)
{
	switch (parent)
	{
		case GuideParent_Coop:
		{
			ShowCoopProfileMenu(client);
		}
		case GuideParent_Versus:
		{
			ShowVersusSizeMenu(client);
		}
		default:
		{
			ShowMainGuideMenu(client, GUIDE_MENU_TIMEOUT);
		}
	}
}

Menu CreateGuideMenu(int client, const char[] titlePhrase, MenuHandler handler)
{
	char title[192];
	FormatEx(title, sizeof(title), "%T", titlePhrase, client);
	Menu menu = new Menu(handler);
	menu.SetTitle(title);
	menu.ExitBackButton = true;
	return menu;
}

Menu CreateTranslatedModeMenu(int client, const char[] titlePhrase, const char[][] configs, const char[][] phrases, int count, MenuHandler handler)
{
	Menu menu = CreateGuideMenu(client, titlePhrase, handler);
	for (int i = 0; i < count; i++)
	{
		AddTranslatedMenuItem(menu, client, configs[i], phrases[i]);
	}
	return menu;
}

Menu CreateNamedModeMenu(int client, const char[] titlePhrase, const char[][] configs, const char[][] names, int count, MenuHandler handler)
{
	Menu menu = CreateGuideMenu(client, titlePhrase, handler);
	for (int i = 0; i < count; i++)
	{
		menu.AddItem(configs[i], names[i]);
	}
	return menu;
}

void AddTranslatedMenuItem(Menu menu, int client, const char[] info, const char[] phrase, int draw = ITEMDRAW_DEFAULT)
{
	char buffer[192];
	FormatEx(buffer, sizeof(buffer), "%T", phrase, client);
	menu.AddItem(info, buffer, draw);
}

void ToggleGuidePreference(int client)
{
	bool ready;
	bool enabled;
	GetGuidePromptPreference(client, ready, enabled);
	if (!ready || !CanPersistGuidePreference(client))
	{
		CPrintToChat(client, "%t", "NPG_PreferenceUnavailable");
		return;
	}

	bool newState = !enabled;
	bool saved = false;
	if (g_bRpgAvailable && GetFeatureStatus(FeatureType_Native, "L4D_RPG_SetAnneGuidePrompt") == FeatureStatus_Available)
	{
		saved = L4D_RPG_SetAnneGuidePrompt(client, newState);
	}
	if (!saved && AreClientCookiesCached(client))
	{
		SetClientCookie(client, g_hPromptCookie, newState ? "1" : "0");
		saved = true;
	}

	if (!saved)
	{
		CPrintToChat(client, "%t", "NPG_PreferenceUnavailable");
		return;
	}

	CPrintToChat(client, "%t", enabled ? "NPG_PreferenceDisabled" : "NPG_PreferenceEnabled");
}

void GetGuidePromptPreference(int client, bool &ready, bool &enabled)
{
	ready = true;
	enabled = true;

	if (g_bRpgAvailable && GetFeatureStatus(FeatureType_Native, "L4D_RPG_GetAnneGuidePrompt") == FeatureStatus_Available)
	{
		int value = L4D_RPG_GetAnneGuidePrompt(client);
		if (value < 0)
		{
			ready = false;
			return;
		}
		enabled = (value != 0);
		return;
	}

	if (AreClientCookiesCached(client))
	{
		char val[8];
		GetClientCookie(client, g_hPromptCookie, val, sizeof(val));
		if (val[0] != '\0')
		{
			enabled = (StringToInt(val) != 0);
		}
	}
}

bool CanPersistGuidePreference(int client)
{
	if (g_bL4DStatsAvailable)
	{
		if (GetServerMinutes(client) <= GetPermanentDisableMinutes())
		{
			return false;
		}
	}
	if (g_bRpgAvailable && GetFeatureStatus(FeatureType_Native, "L4D_RPG_SetAnneGuidePrompt") == FeatureStatus_Available)
	{
		return true;
	}
	return AreClientCookiesCached(client);
}

int GetServerMinutes(int client)
{
	if (!CanReadServerPlaytime())
	{
		return -1;
	}

	return l4dstats_GetClientPlayTime(client);
}

int GetServerAutoStopMinutes()
{
	int minutes = g_hServerAutoStopMinutes.IntValue;
	return minutes > 0 ? minutes : SERVER_AUTO_STOP_MINUTES;
}

int GetPermanentDisableMinutes()
{
	int minutes = g_hPermanentDisableMinutes.IntValue;
	return minutes > 0 ? minutes : PERMANENT_DISABLE_MINUTES;
}

void FormatServerPlaytime(int client, int minutes, char[] buffer, int maxLength)
{
	if (minutes < 0)
	{
		FormatEx(buffer, maxLength, "%T", "NPG_PlaytimeUnknown", client);
		return;
	}

	FormatEx(buffer, maxLength, "%.1f h", float(minutes) / 60.0);
}

bool CanReadServerPlaytime()
{
	return g_bL4DStatsAvailable
		&& GetFeatureStatus(FeatureType_Native, "l4dstats_GetClientPlayTime") == FeatureStatus_Available;
}

bool IsServerPlaytimeReady(int client)
{
	return g_bL4DStatsAvailable
		&& GetFeatureStatus(FeatureType_Native, "l4dstats_IsClientPlaytimeReady") == FeatureStatus_Available
		&& l4dstats_IsClientPlaytimeReady(client) != 0;
}

bool IsServerModeLoaded()
{
	if (!g_bConfoglAvailable || GetFeatureStatus(FeatureType_Native, "LGO_IsMatchModeLoaded") != FeatureStatus_Available)
	{
		return false;
	}

	return LGO_IsMatchModeLoaded();
}

bool IsFirstMapForAutoGuide()
{
	if (!g_bLeft4DHooksAvailable || GetFeatureStatus(FeatureType_Native, "L4D_IsFirstMapInScenario") != FeatureStatus_Available)
	{
		return true;
	}

	return L4D_IsFirstMapInScenario();
}

bool IsValidHumanClient(int client)
{
	return 1 <= client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client);
}

void RefreshLibraries()
{
	g_bL4DStatsAvailable = LibraryExists("l4d_stats");
	g_bConfoglAvailable = LibraryExists("confogl");
	g_bLeft4DHooksAvailable = LibraryExists("left4dhooks");
	g_bRpgAvailable = LibraryExists("rpg");
}
