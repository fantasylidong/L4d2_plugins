#ifndef _INCLUDE_ANNE_NEXTBOT_CONFIG_H_
#define _INCLUDE_ANNE_NEXTBOT_CONFIG_H_

#define SMEXT_CONF_NAME          "Anne NextBot"
#define SMEXT_CONF_DESCRIPTION   "Anne AI 3.0 PathFollower snapshot broker, native look-ahead & jump-route safety traces, and NextBot scheduler"
#define SMEXT_CONF_VERSION       "1.5.0"
#define SMEXT_CONF_AUTHOR        "AnneHappy"
#define SMEXT_CONF_URL           "https://github.com/fantasylidong/L4d2_plugins"
#define SMEXT_CONF_LOGTAG        "ANNE-NEXTBOT"
#define SMEXT_CONF_LICENSE       "GPL"
#define SMEXT_CONF_DATESTRING    __DATE__

#define SMEXT_LINK(name) SDKExtension *g_pExtensionIface = name;

#define SMEXT_CONF_METAMOD
#define SMEXT_ENABLE_FORWARDSYS
#define SMEXT_ENABLE_GAMECONF
#define SMEXT_ENABLE_GAMEHELPERS
#define SMEXT_ENABLE_PLAYERHELPERS

#endif
