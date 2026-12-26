#ifndef _INCLUDE_L4D2_SHOVE_FIXES_CONFIG_H_
#define _INCLUDE_L4D2_SHOVE_FIXES_CONFIG_H_

#define SMEXT_CONF_NAME          "L4D2 Shove Fixes"
#define SMEXT_CONF_DESCRIPTION   "Cross-platform native Jockey teammate-shove rescue forwarding and 60/100-tick M2 DoSwing lag compensation retention"
#define SMEXT_CONF_VERSION       "1.0.0"
#define SMEXT_CONF_AUTHOR        "fantasylidong"
#define SMEXT_CONF_URL           "https://github.com/fantasylidong/L4d2_plugins"
#define SMEXT_CONF_LOGTAG        "L4D2-SHOVE-FIXES"
#define SMEXT_CONF_LICENSE       "GPL"
#define SMEXT_CONF_DATESTRING    __DATE__

#define SMEXT_LINK(name) SDKExtension *g_pExtensionIface = name;

#define SMEXT_CONF_METAMOD
#define SMEXT_ENABLE_GAMECONF
#define SMEXT_ENABLE_GAMEHELPERS
#define SMEXT_ENABLE_PLAYERHELPERS

#endif
