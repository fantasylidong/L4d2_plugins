#ifndef _INCLUDE_L4D2_RELIABLE_SOUND_EXTENSION_H_
#define _INCLUDE_L4D2_RELIABLE_SOUND_EXTENSION_H_

#if defined(_WIN32) && !defined(NOMINMAX)
#define NOMINMAX
#endif

#include "smsdk_ext.h"

class L4D2ReliableSoundExtension final : public SDKExtension
{
public:
    bool SDK_OnLoad(char *error, size_t maxlength, bool late) override;
    void SDK_OnUnload() override;
    bool SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlength, bool late) override;
};

extern L4D2ReliableSoundExtension g_L4D2ReliableSound;
extern CGlobalVars *gpGlobals;

#endif
