#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <colors>
#include <left4dhooks>
#include <tankswap>

#define PLUGIN_VERSION "1.1.0"
#define TRANSLATION_FILE "l4d2_tankswap.phrases"

#define SURRENDER_BUTTON_STRING "RELOAD"
#define SURRENDER_BUTTON IN_RELOAD
#define CONTROL_DELAY_SAFETY 0.3
#define CONTROL_RETRY_DELAY 2.0
#define TEAM_INFECTED 3
#define ZOMBIECLASS_TANK 8

ConVar g_cvSurrenderTimeLimit;
ConVar g_cvSurrenderChoiceType;
ConVar g_cvLotteryTime;

Menu g_hSurrenderMenu = null;
GlobalForward g_fwdIsTankPass = null;

bool g_bWithinTimeLimit = false;
bool g_bIsFinale = false;
bool g_bHasTranslations = false;
int g_iPrimaryTankPlayer = -1;
int g_iTankAttemptsFailed = 0;

public Plugin myinfo =
{
    name = "L4D2 Tank Swap (Anne Edition)",
    author = "AtomicStryker, 东 (fantasylidong)",
    description = "支持玩家主动让克、随机甩锅、交由加强 AI 代打或管理员接管 Tank，提供 OnIsTankPass 联动接口",
    version = PLUGIN_VERSION,
    url = "https://github.com/fantasylidong/L4d2_plugins"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
    if (GetEngineVersion() != Engine_Left4Dead2)
    {
        strcopy(error, err_max, "Plugin supports Left 4 Dead 2 only.");
        return APLRes_SilentFailure;
    }
    g_fwdIsTankPass = new GlobalForward("OnIsTankPass", ET_Ignore, Param_Cell);
    RegPluginLibrary("tankswap");
    return APLRes_Success;
}

public void OnPluginStart()
{
    char sPath[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, sPath, sizeof(sPath), "translations/" ... TRANSLATION_FILE ... ".txt");
    if (FileExists(sPath))
    {
        LoadTranslations(TRANSLATION_FILE);
        g_bHasTranslations = true;
    }
    LoadTranslations("common.phrases");

    CreateConVar("l4d2_tankswap_version", PLUGIN_VERSION, "Version of L4D2 Tank Swap", FCVAR_SPONLY | FCVAR_DONTRECORD);
    g_cvSurrenderTimeLimit = CreateConVar("l4d2_tankswap_timelimit", "10", "主控 Tank 玩家可发起让克面板的限时秒数", FCVAR_NONE, true, 1.0, true, 60.0);
    g_cvSurrenderChoiceType = CreateConVar("l4d2_tankswap_choicetype", "2", "让克触发模式: 0=禁用, 1=按装弹键(R)呼出让克菜单, 2=生成 Tank 后自动弹出让克菜单", FCVAR_NONE, true, 0.0, true, 2.0);
    g_cvLotteryTime = FindConVar("director_tank_lottery_selection_time");

    RegAdminCmd("sm_taketank", Command_TakeTank, ADMFLAG_CHEATS, "管理员立即接管当前场上真人 Tank");

    HookEvent("finale_start", Event_FinaleStart, EventHookMode_PostNoCopy);
    HookEvent("round_end", Event_RoundEnd, EventHookMode_PostNoCopy);
    HookEvent("round_start", Event_RoundEnd, EventHookMode_PostNoCopy);
}

void FireTankPassForward(int target)
{
    Call_StartForward(g_fwdIsTankPass);
    Call_PushCell(target);
    Call_Finish();
}

void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    g_bIsFinale = false;
    g_bWithinTimeLimit = false;
    g_hSurrenderMenu = null;
}

void Event_FinaleStart(Event event, const char[] name, bool dontBroadcast)
{
    g_bIsFinale = true;
}

Action Command_TakeTank(int client, int args)
{
    if (client <= 0 || !IsClientInGame(client))
        return Plugin_Handled;

    if (GetClientTeam(client) != TEAM_INFECTED)
    {
        ReplyToCommand(client, "[Tank Swap] 你必须先处于特感阵营才能接管 Tank。");
        return Plugin_Handled;
    }

    int target = FindHumanTankPlayer();
    if (!target)
    {
        ReplyToCommand(client, "[Tank Swap] 当前场上没有可接管的真人 Tank。");
        return Plugin_Handled;
    }
    if (target == client)
    {
        ReplyToCommand(client, "[Tank Swap] 你已经是当前 Tank 的控制者。");
        return Plugin_Handled;
    }

    if (CancelClientMenu(target))
    {
        g_bWithinTimeLimit = false;
        g_hSurrenderMenu = null;
    }

    FireTankPassForward(client);
    if (GetClientHealth(client) > 1 && !IsPlayerGhost(client))
    {
        L4D_ReplaceWithBot(client);
    }
    L4D_ReplaceTank(target, client);
    return Plugin_Handled;
}

public Action L4D_OnSpawnTank(const float vector[3], const float qangle[3])
{
    if (g_bIsFinale)
        return Plugin_Continue;

    float delay = (g_cvLotteryTime != null) ? g_cvLotteryTime.FloatValue : 1.0;
    g_iTankAttemptsFailed = 0;

    switch (g_cvSurrenderChoiceType.IntValue)
    {
        case 1: CreateTimer(delay + CONTROL_DELAY_SAFETY, Timer_DisplayNotificationToTank, _, TIMER_FLAG_NO_MAPCHANGE);
        case 2: CreateTimer(delay + CONTROL_DELAY_SAFETY, Timer_DisplayAutoMenuToTank, _, TIMER_FLAG_NO_MAPCHANGE);
    }
    return Plugin_Continue;
}

Action Timer_DisplayNotificationToTank(Handle timer)
{
    g_iPrimaryTankPlayer = FindHumanTankPlayer();
    if (!g_iPrimaryTankPlayer)
    {
        g_iTankAttemptsFailed++;
        if (g_iTankAttemptsFailed < 5)
        {
            CreateTimer(CONTROL_RETRY_DELAY, Timer_DisplayNotificationToTank, _, TIMER_FLAG_NO_MAPCHANGE);
        }
        return Plugin_Stop;
    }

    g_bWithinTimeLimit = true;
    float limit = g_cvSurrenderTimeLimit.FloatValue;
    CreateTimer(limit, Timer_TimeLimitOver, _, TIMER_FLAG_NO_MAPCHANGE);
    CPrintToChat(g_iPrimaryTankPlayer, "{green}[Tank Swap]{default} 你可以在接下来 {green}%d 秒{default} 内按下 {olive}%s (R键){default} 打开让克菜单。", RoundFloat(limit), SURRENDER_BUTTON_STRING);
    return Plugin_Stop;
}

Action Timer_TimeLimitOver(Handle timer)
{
    g_bWithinTimeLimit = false;
    g_hSurrenderMenu = null;
    return Plugin_Stop;
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon)
{
    if (!g_bWithinTimeLimit || client != g_iPrimaryTankPlayer)
        return Plugin_Continue;

    if (buttons & SURRENDER_BUTTON)
    {
        g_bWithinTimeLimit = false;
        ShowManualSurrenderMenu();
    }
    return Plugin_Continue;
}

void FormatSwapPhrase(int client, char[] buffer, int maxlen, const char[] key, const char[] fallback, const char[] playerArg = "")
{
    if (g_bHasTranslations)
    {
        if (playerArg[0] != '\0')
            Format(buffer, maxlen, "%T", key, client, playerArg);
        else
            Format(buffer, maxlen, "%T", key, client);
        return;
    }
    strcopy(buffer, maxlen, fallback);
    if (playerArg[0] != '\0')
        ReplaceString(buffer, maxlen, "{player}", playerArg);
}

void BroadcastSwapPhrase(const char[] key, const char[] fallback, const char[] playerArg = "")
{
    if (g_bHasTranslations)
    {
        if (playerArg[0] != '\0')
            CPrintToChatAll("%t", key, playerArg);
        else
            CPrintToChatAll("%t", key);
        return;
    }
    char msg[192];
    strcopy(msg, sizeof(msg), fallback);
    if (playerArg[0] != '\0')
        ReplaceString(msg, sizeof(msg), "{player}", playerArg);
    CPrintToChatAll("%s", msg);
}

void ShowManualSurrenderMenu()
{
    if (!IsValidHumanInfected(g_iPrimaryTankPlayer) || !IsPlayerTank(g_iPrimaryTankPlayer))
        return;

    Menu menu = new Menu(MenuHandler_ManualSurrender);
    char title[128], itemText[128];
    FormatSwapPhrase(g_iPrimaryTankPlayer, title, sizeof(title), "SurrenderPanelName", "谁应该操控这只 Tank？");
    menu.SetTitle("%s", title);

    FormatSwapPhrase(g_iPrimaryTankPlayer, itemText, sizeof(itemText), "SurrenderAnyoneTankButme", "随机让克（不想背锅！）");
    menu.AddItem("0", itemText);

    int electables = AddEligibleTeammatesToMenu(menu, g_iPrimaryTankPlayer);
    if (electables > 0)
    {
        menu.ExitButton = false;
        g_hSurrenderMenu = menu;
        menu.Display(g_iPrimaryTankPlayer, g_cvSurrenderTimeLimit.IntValue);
    }
    else
    {
        delete menu;
    }
}

int MenuHandler_ManualSurrender(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_End)
    {
        if (g_hSurrenderMenu == menu)
            g_hSurrenderMenu = null;
        delete menu;
        return 0;
    }
    if (action != MenuAction_Select)
        return 0;

    if (!IsValidHumanInfected(g_iPrimaryTankPlayer) || !IsPlayerTank(g_iPrimaryTankPlayer))
        return 0;

    char number[8], targetName[MAX_NAME_LENGTH];
    menu.GetItem(param2, number, sizeof(number));
    int choice = StringToInt(number);

    if (choice == 0)
    {
        choice = GetRandomEligibleTank();
        if (!IsValidHumanInfected(choice))
            return 0;
        TransferTankControl(g_iPrimaryTankPlayer, choice);
        GetClientName(choice, targetName, sizeof(targetName));
        BroadcastSwapPhrase("SystemChangeToAPlayer", "{green}[坦克交换]{default} Tank 的控制权被系统随机交给了：{olive}{player}", targetName);
    }
    else if (IsValidHumanInfected(choice))
    {
        TransferTankControl(g_iPrimaryTankPlayer, choice);
        GetClientName(choice, targetName, sizeof(targetName));
        BroadcastSwapPhrase("PlayerChangeToPlayer", "{green}[坦克交换]{default} Tank 的控制权被玩家指定交给了：{olive}{player}", targetName);
    }
    return 0;
}

Action Timer_DisplayAutoMenuToTank(Handle timer)
{
    g_iPrimaryTankPlayer = FindHumanTankPlayer();
    if (!g_iPrimaryTankPlayer)
    {
        g_iTankAttemptsFailed++;
        if (HasTeamHumanPlayers(TEAM_INFECTED) && g_iTankAttemptsFailed < 5)
        {
            CreateTimer(CONTROL_RETRY_DELAY, Timer_DisplayAutoMenuToTank, _, TIMER_FLAG_NO_MAPCHANGE);
        }
        return Plugin_Stop;
    }

    Menu menu = new Menu(MenuHandler_AutoSurrender);
    char title[128], itemText[128];
    FormatSwapPhrase(g_iPrimaryTankPlayer, title, sizeof(title), "PanalName", "Tank 让克选择面板");
    menu.SetTitle("%s", title);

    FormatSwapPhrase(g_iPrimaryTankPlayer, itemText, sizeof(itemText), "MyselfBeTank", "不让！我要自己操刀！");
    menu.AddItem("0", itemText);

    FormatSwapPhrase(g_iPrimaryTankPlayer, itemText, sizeof(itemText), "GiveToAITank", "交给加强 AI Tank 代打！");
    menu.AddItem("98", itemText);

    int electables = 0;
    if (CountEligibleTeammates(g_iPrimaryTankPlayer) > 0)
    {
        FormatSwapPhrase(g_iPrimaryTankPlayer, itemText, sizeof(itemText), "AnyoneTankButMe", "随机让给其他特感队友！");
        menu.AddItem("99", itemText);
        electables = AddEligibleTeammatesToMenu(menu, g_iPrimaryTankPlayer);
    }

    // 即使只有单人特感也可选择 0 (自己打) 或 98 (AI 代打)；若仅想在有队友时弹出同样兼顾
    if (electables > 0)
    {
        menu.ExitButton = false;
        g_hSurrenderMenu = menu;
        menu.Display(g_iPrimaryTankPlayer, 2 * g_cvSurrenderTimeLimit.IntValue);
    }
    else
    {
        delete menu;
    }
    return Plugin_Stop;
}

int MenuHandler_AutoSurrender(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_End)
    {
        if (g_hSurrenderMenu == menu)
            g_hSurrenderMenu = null;
        delete menu;
        return 0;
    }
    if (action != MenuAction_Select)
        return 0;

    if (!IsValidHumanInfected(g_iPrimaryTankPlayer) || !IsPlayerTank(g_iPrimaryTankPlayer))
        return 0;

    char number[8], targetName[MAX_NAME_LENGTH];
    menu.GetItem(param2, number, sizeof(number));
    int choice = StringToInt(number);

    if (choice == 0)
    {
        return 0;
    }
    else if (choice == 98)
    {
        FireTankPassForward(0);
        L4D_ReplaceWithBot(g_iPrimaryTankPlayer);
        ForcePlayerSuicide(g_iPrimaryTankPlayer);
        BroadcastSwapPhrase("ChangeToAI", "{green}[坦克交换]{default} Tank 的控制权已移交给 {olive}加强 AI Tank{default}！");
    }
    else if (choice == 99)
    {
        choice = GetRandomEligibleTank();
        if (!IsValidHumanInfected(choice))
            return 0;
        TransferTankControl(g_iPrimaryTankPlayer, choice);
        GetClientName(choice, targetName, sizeof(targetName));
        BroadcastSwapPhrase("ChangeToRandom", "{green}[坦克交换]{default} 系统随机挑选了 {olive}{player}{default} 接管 Tank！", targetName);
    }
    else if (IsValidHumanInfected(choice))
    {
        TransferTankControl(g_iPrimaryTankPlayer, choice);
        GetClientName(choice, targetName, sizeof(targetName));
        BroadcastSwapPhrase("ChangeToPlayer", "{green}[坦克交换]{default} Tank 控制权已让给 {olive}{player}{default}！", targetName);
    }
    return 0;
}

void TransferTankControl(int oldTank, int newTank)
{
    FireTankPassForward(newTank);
    if (GetClientHealth(newTank) > 1 && !IsPlayerGhost(newTank))
    {
        L4D_ReplaceWithBot(newTank);
    }
    L4D_ReplaceTank(oldTank, newTank);
}

int CountEligibleTeammates(int excludeClient)
{
    int count = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (i != excludeClient && IsValidHumanInfected(i))
            count++;
    }
    return count;
}

int AddEligibleTeammatesToMenu(Menu menu, int excludeClient)
{
    char name[MAX_NAME_LENGTH], idBuf[12];
    int count = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (i == excludeClient || !IsValidHumanInfected(i))
            continue;
        GetClientName(i, name, sizeof(name));
        IntToString(i, idBuf, sizeof(idBuf));
        menu.AddItem(idBuf, name);
        count++;
    }
    return count;
}

int GetRandomEligibleTank()
{
    int pool[MAXPLAYERS + 1];
    int count = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (i != g_iPrimaryTankPlayer && IsValidHumanInfected(i))
            pool[count++] = i;
    }
    if (count == 0)
        return 0;
    return pool[GetRandomInt(0, count - 1)];
}

int FindHumanTankPlayer()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsValidHumanInfected(i) && IsPlayerTank(i) && IsPlayerAlive(i) && GetClientHealth(i) >= 1)
            return i;
    }
    return 0;
}

bool HasTeamHumanPlayers(int team)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && !IsFakeClient(i) && GetClientTeam(i) == team)
            return true;
    }
    return false;
}

bool IsValidHumanInfected(int client)
{
    return (client > 0 && client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client) && GetClientTeam(client) == TEAM_INFECTED);
}

bool IsPlayerTank(int client)
{
    return (GetEntProp(client, Prop_Send, "m_zombieClass") == ZOMBIECLASS_TANK);
}

bool IsPlayerGhost(int client)
{
    return (GetEntProp(client, Prop_Send, "m_isGhost", 1) == 1);
}
