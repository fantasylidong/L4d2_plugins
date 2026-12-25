#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>

#define PLUGIN_VERSION "1.1.0"
#define MAX_SKIP_TAGS 32
#define MAX_TAG_TOKEN_LEN 32

ConVar g_cvSvTags;
ConVar g_cvDefaultCfg;
ConVar g_cvSkipTags;

public Plugin myinfo =
{
	name        = "Confogl Default Config Autoloader",
	author      = "东 (fantasylidong)",
	description = "Automatically loads a default Confogl match config via sm_forcematch after cold boot when no mode tag is active",
	version     = PLUGIN_VERSION,
	url         = "https://github.com/fantasylidong/L4d2_plugins"
};

public void OnPluginStart()
{
	g_cvSvTags = FindConVar("sv_tags");
	CreateConVar("confogl_loader_ver", PLUGIN_VERSION, "Version of Confogl autoloader plugin.", FCVAR_NONE | FCVAR_DONTRECORD);
	g_cvDefaultCfg = CreateConVar("sm_autoload_default_cfg", "AnneHappy", "Default Confogl match config loaded via sm_forcematch when sv_tags has no active mode tag.");
	g_cvSkipTags = CreateConVar("sm_autoload_skip_tags", "anne,1vht,allcharger,alone,coop,witchparty,realism", "Comma-separated sv_tags keywords; if any matches current sv_tags, sm_startmode skips autoloading.");

	RegAdminCmd("sm_startmode", Command_StartMode, ADMFLAG_CONFIG, "Check sv_tags and load sm_autoload_default_cfg if no match mode is active.");

	AutoExecConfig(true, "confogl_autoloader");
}

public Action Command_StartMode(int client, int args)
{
	char sTags[256];
	if (g_cvSvTags != null)
	{
		g_cvSvTags.GetString(sTags, sizeof(sTags));
	}

	if (!HasActiveModeTag(sTags))
	{
		ExecuteDefaultConfig(client);
	}
	else if (client > 0)
	{
		ReplyToCommand(client, "[Autoloader] Active mode tag already detected in sv_tags (%s); skipped autoload.", sTags);
	}

	return Plugin_Handled;
}

bool HasActiveModeTag(const char[] sTags)
{
	if (sTags[0] == '\0')
	{
		return false;
	}

	char sSkipList[256];
	g_cvSkipTags.GetString(sSkipList, sizeof(sSkipList));
	if (sSkipList[0] == '\0')
	{
		return false;
	}

	char tokens[MAX_SKIP_TAGS][MAX_TAG_TOKEN_LEN];
	int count = ExplodeString(sSkipList, ",", tokens, sizeof(tokens), sizeof(tokens[]));
	for (int i = 0; i < count; i++)
	{
		TrimString(tokens[i]);
		if (tokens[i][0] != '\0' && StrContains(sTags, tokens[i], false) != -1)
		{
			return true;
		}
	}

	return false;
}

void ExecuteDefaultConfig(int client)
{
	char sConfig[128];
	g_cvDefaultCfg.GetString(sConfig, sizeof(sConfig));
	StripQuotes(sConfig);
	TrimString(sConfig);

	for (int i = 0; sConfig[i] != '\0'; i++)
	{
		if (sConfig[i] == ';' || sConfig[i] == '\r' || sConfig[i] == '\n' || sConfig[i] == '"')
		{
			sConfig[i] = '\0';
			break;
		}
	}

	if (sConfig[0] == '\0')
	{
		ReplyToCommand(client, "[Autoloader] sm_autoload_default_cfg is empty; nothing to load.");
		return;
	}

	LogMessage("[Autoloader] Cold-boot empty mode detected; executing sm_forcematch \"%s\".", sConfig);
	ServerCommand("sm_forcematch \"%s\"", sConfig);
}
