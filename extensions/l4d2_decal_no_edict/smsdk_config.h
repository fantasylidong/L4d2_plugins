#ifndef _INCLUDE_L4D2_DECAL_NO_EDICT_CONFIG_H_
#define _INCLUDE_L4D2_DECAL_NO_EDICT_CONFIG_H_

#define SMEXT_CONF_NAME          "L4D2 Decal Edict-Free"
#define SMEXT_CONF_DESCRIPTION   "Marks infodecal and info_projecteddecal EFL_SERVER_ONLY so map decals consume zero networked edicts during LevelInit"
#define SMEXT_CONF_VERSION       "1.0.0"
#define SMEXT_CONF_AUTHOR        "fantasylidong"
#define SMEXT_CONF_URL           "https://github.com/fantasylidong/L4d2_plugins"
#define SMEXT_CONF_LOGTAG        "L4D2-DECAL-NO-EDICT"
#define SMEXT_CONF_LICENSE       "GPL"
#define SMEXT_CONF_DATESTRING    __DATE__

#define SMEXT_LINK(name) SDKExtension *g_pExtensionIface = name;

#define SMEXT_CONF_METAMOD
#define SMEXT_ENABLE_GAMECONF

#endif
