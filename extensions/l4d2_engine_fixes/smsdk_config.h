#ifndef _INCLUDE_L4D2_ENGINE_FIXES_CONFIG_H_
#define _INCLUDE_L4D2_ENGINE_FIXES_CONFIG_H_

#define SMEXT_CONF_NAME          "L4D2 Engine Fixes"
#define SMEXT_CONF_DESCRIPTION   "Standalone native engine crash and parser fixes (CFG UTF-8, Picker NULL, Chainsaw Drop UAF, TraceList UAF)"
#define SMEXT_CONF_VERSION       "1.0.0"
#define SMEXT_CONF_AUTHOR        "fantasylidong"
#define SMEXT_CONF_URL           "https://github.com/fantasylidong/L4d2_plugins"
#define SMEXT_CONF_LOGTAG        "L4D2-ENGINE-FIXES"
#define SMEXT_CONF_LICENSE       "GPL"
#define SMEXT_CONF_DATESTRING    __DATE__

#define SMEXT_LINK(name) SDKExtension *g_pExtensionIface = name;

#define SMEXT_CONF_METAMOD
#define SMEXT_ENABLE_GAMECONF

#endif
