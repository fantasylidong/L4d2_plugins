#ifndef _INCLUDE_L4D2_BOT_PERF_GUARD_EXTENSION_H_
#define _INCLUDE_L4D2_BOT_PERF_GUARD_EXTENSION_H_

#if defined(_WIN32) && !defined(NOMINMAX)
#define NOMINMAX
#endif

#include "smsdk_ext.h"
#include <CDetour/detours.h>
#include <icvar.h>
#include <tier1/convar.h>

class L4D2BotPerfGuardExtension final : public SDKExtension
{
public:
    bool SDK_OnLoad(char *error, size_t maxlength, bool late) override;
    void SDK_OnUnload() override;
    bool SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool late) override;
};

extern L4D2BotPerfGuardExtension g_L4D2BotPerfGuard;
extern CGlobalVars *gpGlobals;

#endif
