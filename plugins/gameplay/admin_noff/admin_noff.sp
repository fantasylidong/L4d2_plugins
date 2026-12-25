#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdkhooks>
#include <colors>

#define PLUGIN_VERSION "1.1.0"

ConVar g_cvEnable;
ConVar g_cvAllowPvP;

int g_iSelfNoFFCount = 0;
bool g_bLateLoad = false;
bool g_bVersusCoopMode = false;
bool g_bInfectedControl = false;
bool g_bSelfNoFF[MAXPLAYERS + 1];
bool g_bDamageHooked[MAXPLAYERS + 1];

public Plugin myinfo =
{
    name = "[L4D2] Admin Self Friendly-Fire Toggle (!noff)",
    author = "morzlee (Decoupled from Anne RYGive)",
    description = "独立零依赖的管理员会话级自身对队友友伤开关 (!noff)，零 RPG/数据库/GameData 依赖，无开启者时零伤害钩子开销",
    version = PLUGIN_VERSION,
    url = "https://github.com/fantasylidong/L4d2_plugins"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
    if (GetEngineVersion() != Engine_Left4Dead2)
    {
        strcopy(error, err_max, "This plugin only supports Left 4 Dead 2.");
        return APLRes_SilentFailure;
    }
    CreateNative("AdminNoFF_IsEnabled", Native_IsEnabled);
    RegPluginLibrary("admin_noff");
    g_bLateLoad = late;
    return APLRes_Success;
}

int Native_IsEnabled(Handle plugin, int numParams)
{
    int client = GetNativeCell(1);
    if (client < 1 || client > MaxClients)
        return false;
    return g_bSelfNoFF[client];
}

public void OnPluginStart()
{
    CreateConVar("sm_noff_version", PLUGIN_VERSION, "Admin Self No-FF plugin version.", FCVAR_SPONLY | FCVAR_DONTRECORD);
    g_cvEnable = CreateConVar("sm_noff_enable", "1", "是否启用管理员自身友伤开关 (!noff) 功能 (1=启用, 0=禁用)", FCVAR_NONE, true, 0.0, true, 1.0);
    g_cvAllowPvP = CreateConVar("sm_noff_allow_pvp", "0", "是否允许在对抗/清道夫等 PVP 模式中使用 !noff (0=仅限合作/PVE/Anne药役模式, 1=所有模式允许)", FCVAR_NONE, true, 0.0, true, 1.0);

    g_cvEnable.AddChangeHook(OnConVarChanged);
    g_cvAllowPvP.AddChangeHook(OnConVarChanged);

    HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy);
    RegAdminCmd("sm_noff", Command_ToggleSelfNoFF, ADMFLAG_GENERIC, "开关管理员自身对队友造成的友伤（自伤保留，当前会话有效）");

    if (g_bLateLoad)
    {
        for (int i = 1; i <= MaxClients; i++)
        {
            if (IsClientInGame(i))
                OnClientPutInServer(i);
        }
    }
}

public void OnAllPluginsLoaded()
{
    g_bVersusCoopMode = LibraryExists("versus_coop_mode");
    g_bInfectedControl = LibraryExists("infected_control");
    if (!IsSelfNoFFAllowedMode())
        ClearAllSelfNoFF();
}

public void OnLibraryAdded(const char[] name)
{
    if (StrEqual(name, "versus_coop_mode"))
        g_bVersusCoopMode = true;
    else if (StrEqual(name, "infected_control"))
        g_bInfectedControl = true;
}

public void OnLibraryRemoved(const char[] name)
{
    if (StrEqual(name, "versus_coop_mode"))
    {
        g_bVersusCoopMode = false;
        if (!IsSelfNoFFAllowedMode())
            ClearAllSelfNoFF();
    }
    else if (StrEqual(name, "infected_control"))
    {
        g_bInfectedControl = false;
        if (!IsSelfNoFFAllowedMode())
            ClearAllSelfNoFF();
    }
}

void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (!g_cvEnable.BoolValue || !IsSelfNoFFAllowedMode())
        ClearAllSelfNoFF();
}

public void OnPluginEnd()
{
    ClearAllSelfNoFF();
    for (int i = 1; i <= MaxClients; i++)
        SetClientDamageHooks(i, false);
}

public void OnMapStart()
{
    if (!IsSelfNoFFAllowedMode())
        ClearAllSelfNoFF();
}

public void OnMapEnd()
{
    for (int i = 1; i <= MaxClients; i++)
        SetClientDamageHooks(i, false);
}

public void OnConfigsExecuted()
{
    if (!g_cvEnable.BoolValue || !IsSelfNoFFAllowedMode())
        ClearAllSelfNoFF();
}

void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_cvEnable.BoolValue || !IsSelfNoFFAllowedMode())
        ClearAllSelfNoFF();
}

public void OnClientConnected(int client)
{
    SetClientSelfNoFF(client, false);
}

public void OnClientPutInServer(int client)
{
    SyncClientDamageHooks(client);
}

public void OnClientDisconnect(int client)
{
    SetClientDamageHooks(client, false);
    SetClientSelfNoFF(client, false);
}

void SyncClientDamageHooks(int client)
{
    if (client < 1 || client > MaxClients)
        return;
    SetClientDamageHooks(client, g_iSelfNoFFCount > 0);
}

void SyncAllClientDamageHooks()
{
    bool shouldHook = (g_iSelfNoFFCount > 0);
    for (int i = 1; i <= MaxClients; i++)
        SetClientDamageHooks(i, shouldHook);
}

void SetClientDamageHooks(int client, bool shouldHook)
{
    if (client < 1 || client > MaxClients)
        return;

    if (shouldHook)
    {
        if (g_bDamageHooked[client] || !IsClientInGame(client))
            return;

        g_bDamageHooked[client] = true;
        SDKHook(client, SDKHook_TraceAttack, OnTraceAttack);
        SDKHook(client, SDKHook_OnTakeDamage, OnTakeDamage);
    }
    else
    {
        if (!g_bDamageHooked[client])
            return;

        g_bDamageHooked[client] = false;
        if (IsClientInGame(client))
        {
            SDKUnhook(client, SDKHook_TraceAttack, OnTraceAttack);
            SDKUnhook(client, SDKHook_OnTakeDamage, OnTakeDamage);
        }
    }
}

void SetClientSelfNoFF(int client, bool enabled)
{
    if (client < 1 || client > MaxClients || g_bSelfNoFF[client] == enabled)
        return;

    int prevCount = g_iSelfNoFFCount;
    g_bSelfNoFF[client] = enabled;
    g_iSelfNoFFCount += enabled ? 1 : -1;
    if (g_iSelfNoFFCount < 0)
        g_iSelfNoFFCount = 0;

    if ((prevCount == 0 && g_iSelfNoFFCount > 0) || (prevCount > 0 && g_iSelfNoFFCount == 0))
        SyncAllClientDamageHooks();
}

void ClearAllSelfNoFF()
{
    bool hadActive = (g_iSelfNoFFCount > 0);
    for (int i = 1; i <= MaxClients; i++)
        g_bSelfNoFF[i] = false;
    g_iSelfNoFFCount = 0;
    if (hadActive)
        SyncAllClientDamageHooks();
}

bool IsRealAdminForNoFF(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client))
        return false;

    AdminId adm = GetUserAdmin(client);
    // 仅拥有 c (ADMFLAG_KICK / ServerGuest) 不算正式管理员
    if (adm == INVALID_ADMIN_ID || (GetAdminFlags(adm, Access_Effective) & ~ADMFLAG_KICK) == 0)
        return false;

    return CheckCommandAccess(client, "sm_noff", ADMFLAG_GENERIC);
}

bool IsAnnePveMode()
{
    if (g_bVersusCoopMode || g_bInfectedControl)
        return true;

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

bool IsSelfNoFFAllowedMode()
{
    if (g_cvAllowPvP != null && g_cvAllowPvP.BoolValue)
        return true;

    if (IsAnnePveMode())
        return true;

    ConVar cvarMode = FindConVar("mp_gamemode");
    if (cvarMode == null)
        return true;

    char mode[32];
    cvarMode.GetString(mode, sizeof(mode));
    if (StrContains(mode, "versus", false) != -1
        || StrContains(mode, "scavenge", false) != -1
        || StrEqual(mode, "mutation11", false)
        || StrEqual(mode, "mutation12", false)
        || StrEqual(mode, "mutation13", false)
        || StrEqual(mode, "mutation15", false)
        || StrEqual(mode, "mutation18", false)
        || StrEqual(mode, "mutation19", false)
        || StrEqual(mode, "community3", false)
        || StrEqual(mode, "community6", false))
    {
        return false;
    }

    return true;
}

int ResolveSurvivorAttacker(int attacker, int inflictor)
{
    if (attacker >= 1 && attacker <= MaxClients)
        return attacker;

    if (inflictor > MaxClients && IsValidEntity(inflictor))
    {
        if (HasEntProp(inflictor, Prop_Send, "m_hOwnerEntity"))
        {
            int owner = GetEntPropEnt(inflictor, Prop_Send, "m_hOwnerEntity");
            if (owner >= 1 && owner <= MaxClients)
                return owner;
        }
        if (HasEntProp(inflictor, Prop_Send, "m_hThrower"))
        {
            int thrower = GetEntPropEnt(inflictor, Prop_Send, "m_hThrower");
            if (thrower >= 1 && thrower <= MaxClients)
                return thrower;
        }
    }

    if (attacker > MaxClients && IsValidEntity(attacker))
    {
        if (HasEntProp(attacker, Prop_Send, "m_hOwnerEntity"))
        {
            int owner = GetEntPropEnt(attacker, Prop_Send, "m_hOwnerEntity");
            if (owner >= 1 && owner <= MaxClients)
                return owner;
        }
        if (HasEntProp(attacker, Prop_Send, "m_hThrower"))
        {
            int thrower = GetEntPropEnt(attacker, Prop_Send, "m_hThrower");
            if (thrower >= 1 && thrower <= MaxClients)
                return thrower;
        }
    }

    return 0;
}

bool ShouldBlockSelfFriendlyFire(int victim, int attacker, int inflictor)
{
    if (g_iSelfNoFFCount <= 0 || !g_cvEnable.BoolValue)
        return false;

    if (victim < 1 || victim > MaxClients || !IsClientInGame(victim) || GetClientTeam(victim) != 2)
        return false;

    int realAttacker = ResolveSurvivorAttacker(attacker, inflictor);
    if (realAttacker < 1 || realAttacker > MaxClients || realAttacker == victim)
        return false;

    if (!g_bSelfNoFF[realAttacker])
        return false;

    if (!IsClientInGame(realAttacker) || IsFakeClient(realAttacker) || GetClientTeam(realAttacker) != 2)
        return false;

    if (!IsSelfNoFFAllowedMode())
    {
        ClearAllSelfNoFF();
        return false;
    }

    if (!IsRealAdminForNoFF(realAttacker))
    {
        SetClientSelfNoFF(realAttacker, false);
        return false;
    }

    return true;
}

bool IsChineseClient(int client)
{
    int lang = GetClientLanguage(client);
    char code[8];
    GetLanguageInfo(lang, code, sizeof(code));
    return StrEqual(code, "chi", false) || StrEqual(code, "zho", false);
}

void ApplySelfNoFFToggle(int client, bool useExplicit, bool explicitState)
{
    bool zh = IsChineseClient(client);
    if (!g_cvEnable.BoolValue)
    {
        CPrintToChat(client, zh
            ? "{default}[{green}NoFF{default}] 服务器当前已禁用管理员自身友伤开关。"
            : "{default}[{green}NoFF{default}] Admin self friendly-fire toggle is currently disabled.");
        return;
    }

    if (!IsRealAdminForNoFF(client))
    {
        SetClientSelfNoFF(client, false);
        CPrintToChat(client, zh
            ? "{default}[{green}NoFF{default}] 你没有权限开关自身友伤。"
            : "{default}[{green}NoFF{default}] You do not have permission to toggle self friendly fire.");
        return;
    }

    if (!IsSelfNoFFAllowedMode())
    {
        ClearAllSelfNoFF();
        CPrintToChat(client, zh
            ? "{default}[{green}NoFF{default}] 仅 PVE/合作/Anne 模式支持关闭自身友伤（对抗/清道夫模式已禁用）。"
            : "{default}[{green}NoFF{default}] Disabling self friendly fire is only available in PVE/Coop/Anne modes.");
        return;
    }

    bool nextState = useExplicit ? explicitState : !g_bSelfNoFF[client];
    SetClientSelfNoFF(client, nextState);
    if (nextState)
    {
        SyncAllClientDamageHooks();
        CPrintToChat(client, zh
            ? "{default}[{green}NoFF{default}] 已{green}关闭{default}你对队友的友伤（自伤保留，仅当前会话有效）。"
            : "{default}[{green}NoFF{default}] Friendly fire dealt by you is now {green}disabled{default} (self-damage still applies).");
    }
    else
    {
        CPrintToChat(client, zh
            ? "{default}[{green}NoFF{default}] 已{olive}恢复{default}你对队友的友伤。"
            : "{default}[{green}NoFF{default}] Friendly fire dealt by you is now {olive}restored{default}.");
    }
}

Action Command_ToggleSelfNoFF(int client, int args)
{
    if (client < 1 || !IsClientInGame(client) || IsFakeClient(client))
        return Plugin_Handled;

    if (args < 1)
    {
        ApplySelfNoFFToggle(client, false, false);
        return Plugin_Handled;
    }

    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    TrimString(arg);
    if (StrEqual(arg, "1", false) || StrEqual(arg, "on", false) || StrEqual(arg, "true", false) || StrEqual(arg, "enable", false))
        ApplySelfNoFFToggle(client, true, true);
    else if (StrEqual(arg, "0", false) || StrEqual(arg, "off", false) || StrEqual(arg, "false", false) || StrEqual(arg, "disable", false))
        ApplySelfNoFFToggle(client, true, false);
    else
        CPrintToChat(client, IsChineseClient(client)
            ? "{default}[{green}NoFF{default}] 用法：{olive}!noff [on|off]{default}"
            : "{default}[{green}NoFF{default}] Usage: {olive}!noff [on|off]{default}");

    return Plugin_Handled;
}

Action OnTraceAttack(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &ammotype, int hitbox, int hitgroup)
{
    if (ShouldBlockSelfFriendlyFire(victim, attacker, inflictor))
        return Plugin_Handled;
    return Plugin_Continue;
}

Action OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
    if (ShouldBlockSelfFriendlyFire(victim, attacker, inflictor))
        return Plugin_Handled;
    return Plugin_Continue;
}
