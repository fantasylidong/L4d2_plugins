#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#undef REQUIRE_PLUGIN
#include <updater>

#define PLUGIN_VERSION "1.1.0"
#define MAX_MANIFEST_URL_LEN 256

ConVar g_cvEnable;
ConVar g_cvPrimaryUrl;
ConVar g_cvUrlListFile;
ConVar g_cvForceCheckOnStart;

bool g_bConfigsReady;
bool g_bInitialCheckDone;

public Plugin myinfo =
{
	name        = "Anne Unified AutoUpdate Loader",
	author      = "东 (fantasylidong)",
	description = "ConVar and config-file driven multi-manifest subscriber for Updater (opt-in, zero hardcoded URLs)",
	version     = PLUGIN_VERSION,
	url         = "https://github.com/fantasylidong/L4d2_plugins"
};

public void OnPluginStart()
{
	CreateConVar("sm_autoupdate_version", PLUGIN_VERSION, "Anne Unified AutoUpdate Loader version.", FCVAR_NONE | FCVAR_DONTRECORD);
	g_cvEnable = CreateConVar("sm_autoupdate_enable", "0", "Enable automatic registration of manifest URLs with Updater (0 = Disabled, 1 = Enabled).", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvPrimaryUrl = CreateConVar("sm_autoupdate_url", "", "Primary Updater manifest URL. Leave empty when unused or using configs/autoupdate_urls.txt.");
	g_cvUrlListFile = CreateConVar("sm_autoupdate_file", "configs/autoupdate_urls.txt", "Path relative to addons/sourcemod/ containing one Updater manifest URL per line.");
	g_cvForceCheckOnStart = CreateConVar("sm_autoupdate_forcecheck_on_start", "1", "Trigger an immediate update check once after initial URL registration on startup (0/1).", FCVAR_NONE, true, 0.0, true, 1.0);

	g_cvEnable.AddChangeHook(OnAutoUpdateConVarChanged);
	g_cvPrimaryUrl.AddChangeHook(OnAutoUpdateConVarChanged);
	g_cvUrlListFile.AddChangeHook(OnAutoUpdateConVarChanged);

	RegAdminCmd("sm_autoupdate_reload", Command_ReloadAutoUpdate, ADMFLAG_RCON, "Reload autoupdate URLs from ConVar and config file and re-register with Updater.");

	AutoExecConfig(true, "autoupdate");
}

public void OnConfigsExecuted()
{
	g_bConfigsReady = true;
	SyncUpdaterRegistrations(false);
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, "updater") && g_bConfigsReady)
	{
		SyncUpdaterRegistrations(false);
	}
}

public void Updater_OnLoaded()
{
	if (g_bConfigsReady)
	{
		SyncUpdaterRegistrations(false);
	}
}

void OnAutoUpdateConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (g_bConfigsReady)
	{
		SyncUpdaterRegistrations(false);
	}
}

Action Command_ReloadAutoUpdate(int client, int args)
{
	if (!LibraryExists("updater"))
	{
		ReplyToCommand(client, "[AutoUpdate] Updater core plugin (updater.smx) is not currently loaded.");
		return Plugin_Handled;
	}

	int count = SyncUpdaterRegistrations(true);
	if (!g_cvEnable.BoolValue)
	{
		ReplyToCommand(client, "[AutoUpdate] AutoUpdate is disabled (sm_autoupdate_enable = 0). Unregistered previous URLs.");
	}
	else
	{
		ReplyToCommand(client, "[AutoUpdate] Registered %d manifest URL(s) with Updater and triggered update check.", count);
	}
	return Plugin_Handled;
}

int SyncUpdaterRegistrations(bool forceImmediateCheck)
{
	if (!LibraryExists("updater"))
	{
		return 0;
	}

	Updater_RemovePlugin();

	if (!g_cvEnable.BoolValue)
	{
		return 0;
	}

	int registeredCount = 0;
	char primaryUrl[MAX_MANIFEST_URL_LEN];
	g_cvPrimaryUrl.GetString(primaryUrl, sizeof(primaryUrl));
	NormalizeUrlLine(primaryUrl);
	if (primaryUrl[0] != '\0')
	{
		Updater_AddPlugin(primaryUrl);
		registeredCount++;
	}

	char relPath[PLATFORM_MAX_PATH];
	g_cvUrlListFile.GetString(relPath, sizeof(relPath));
	TrimString(relPath);
	if (relPath[0] != '\0')
	{
		char fullPath[PLATFORM_MAX_PATH];
		BuildPath(Path_SM, fullPath, sizeof(fullPath), "%s", relPath);
		if (FileExists(fullPath))
		{
			registeredCount += LoadManifestListFromFile(fullPath);
		}
	}

	if (registeredCount > 0)
	{
		if (forceImmediateCheck)
		{
			g_bInitialCheckDone = true;
			Updater_ForceUpdate();
		}
		else if (!g_bInitialCheckDone && g_cvForceCheckOnStart.BoolValue)
		{
			g_bInitialCheckDone = true;
			ServerCommand("sm_updater_forcecheck");
		}
	}

	return registeredCount;
}

int LoadManifestListFromFile(const char[] fullPath)
{
	File file = OpenFile(fullPath, "r");
	if (file == null)
	{
		LogError("[AutoUpdate] Failed to open manifest URL list file: %s", fullPath);
		return 0;
	}

	int count = 0;
	char line[MAX_MANIFEST_URL_LEN];
	while (!file.EndOfFile() && file.ReadLine(line, sizeof(line)))
	{
		NormalizeUrlLine(line);
		if (line[0] == '\0')
		{
			continue;
		}

		Updater_AddPlugin(line);
		count++;
	}

	delete file;
	return count;
}

void NormalizeUrlLine(char[] line)
{
	int len = strlen(line);
	while (len > 0 && (line[len - 1] == '\r' || line[len - 1] == '\n'))
	{
		line[--len] = '\0';
	}

	TrimString(line);
	if (line[0] == '\0' || line[0] == '#' || line[0] == ';')
	{
		line[0] = '\0';
		return;
	}
	if (line[0] == '/' && line[1] == '/')
	{
		line[0] = '\0';
		return;
	}

	StripQuotes(line);
	TrimString(line);
}
