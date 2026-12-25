#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <SteamWorks>

#define PLUGIN_VERSION "2022.06.04-anne"

char g_sHostName[256];
ConVar g_hSpawnLimit;
ConVar g_hSpawnInterval;
ConVar g_hGameDesc;
bool g_bHookedLimit;
bool g_bHookedInterval;

public Plugin myinfo =
{
    name = "AngelName",
    author = "我是派蒙啊, 东",
    description = "AngelServer 端口主机名与特感参数动态标题管理",
    version = PLUGIN_VERSION,
    url = "https://github.com/PaimonQwQ"
};

public void OnPluginStart()
{
    g_hGameDesc = CreateConVar("angel_game_description", "[Angel Beats!]", "SteamWorks 服务器列表游戏描述文本（留空则不覆盖）", FCVAR_NONE);
    g_hGameDesc.AddChangeHook(CVarEvent_OnGameDescChanged);
    TryBindDirectorConVars();
    ChangeHostName();
}

public void OnAllPluginsLoaded()
{
    TryBindDirectorConVars();
    ChangeHostName();
    ApplyGameDescription();
}

public void OnConfigsExecuted()
{
    TryBindDirectorConVars();
    ChangeHostName();
    ApplyGameDescription();
}

public void SteamWorks_SteamServersConnected()
{
    ApplyGameDescription();
}

void TryBindDirectorConVars()
{
    if (g_hSpawnLimit == null)
    {
        g_hSpawnLimit = FindConVar("angel_infected_limit");
        if (g_hSpawnLimit == null)
        {
            g_hSpawnLimit = FindConVar("l4d_infected_limit");
        }
    }
    if (g_hSpawnLimit != null && !g_bHookedLimit)
    {
        g_hSpawnLimit.AddChangeHook(CVarEvent_OnDirectorChanged);
        g_bHookedLimit = true;
    }

    if (g_hSpawnInterval == null)
    {
        g_hSpawnInterval = FindConVar("angel_special_respawn_interval");
        if (g_hSpawnInterval == null)
        {
            g_hSpawnInterval = FindConVar("versus_special_respawn_interval");
        }
    }
    if (g_hSpawnInterval != null && !g_bHookedInterval)
    {
        g_hSpawnInterval.AddChangeHook(CVarEvent_OnDirectorChanged);
        g_bHookedInterval = true;
    }
}

public void CVarEvent_OnDirectorChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    ChangeHostName();
}

public void CVarEvent_OnGameDescChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    ApplyGameDescription();
}

void ApplyGameDescription()
{
    char desc[64];
    g_hGameDesc.GetString(desc, sizeof(desc));
    TrimString(desc);
    if (desc[0] != '\0')
    {
        SteamWorks_SetGameDescription(desc);
    }
}

void ChangeHostName()
{
    GetHostName();
    int limit = (g_hSpawnLimit != null) ? g_hSpawnLimit.IntValue : 4;
    int interval = (g_hSpawnInterval != null) ? g_hSpawnInterval.IntValue : 20;

    char name[256];
    FormatEx(name, sizeof(name), "%s[%d特/%d秒]", g_sHostName, limit, interval);
    ConVar cvHostname = FindConVar("hostname");
    if (cvHostname != null)
    {
        cvHostname.SetString(name);
    }
}

void GetHostName()
{
    strcopy(g_sHostName, sizeof(g_sHostName), "AngelBeats Server");
    ConVar cvHostport = FindConVar("hostport");
    char hostFile[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, hostFile, sizeof(hostFile), "configs/hostname/l4d2_hostname.txt");
    if (!FileExists(hostFile))
    {
        return;
    }

    KeyValues kv = new KeyValues("Angelbeats");
    if (kv.ImportFromFile(hostFile) && cvHostport != null)
    {
        char port[20];
        FormatEx(port, sizeof(port), "%d", cvHostport.IntValue);
        if (kv.JumpToKey(port))
        {
            kv.GetString("servername", g_sHostName, sizeof(g_sHostName), "AngelBeats Server");
        }
    }
    delete kv;
}
