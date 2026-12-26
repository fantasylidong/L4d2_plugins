#ifndef _INCLUDE_L4D2_SERVERINFO_SPLIT_EXTENSION_H_
#define _INCLUDE_L4D2_SERVERINFO_SPLIT_EXTENSION_H_

#if defined(_WIN32) && !defined(NOMINMAX)
#define NOMINMAX
#endif

#include "smsdk_ext.h"
#include <CDetour/detours.h>

class L4D2ServerInfoSplitExtension final : public SDKExtension
{
public:
    bool SDK_OnLoad(char *error, size_t maxlength, bool late) override;
    void SDK_OnUnload() override;
    bool SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlength, bool late) override;
};

extern L4D2ServerInfoSplitExtension g_L4D2ServerInfoSplit;
extern CGlobalVars *gpGlobals;

#endif
