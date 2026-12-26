#include "extension.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>

#include <eiface.h>
#include <icvar.h>
#include <tier1/convar.h>

namespace
{
#if !defined(_WIN32)
// Verified on Linux x86 L4D2 2.2.4.3 engine_srv.so (build 9309).
struct EngineBfWrite
{
    unsigned char *m_pData;      // +0x00
    int m_nDataBytes;            // +0x04
    int m_nDataBits;             // +0x08
    int m_iCurBit;               // +0x0c
    bool m_bOverflow;            // +0x10
    bool m_bAssertOnOverflow;    // +0x11
    std::uint8_t pad[2];         // +0x12
    const char *m_pDebugName;    // +0x14
};
static_assert(__builtin_offsetof(EngineBfWrite, m_pData) == 0x00, "Unexpected EngineBfWrite::m_pData offset");
static_assert(__builtin_offsetof(EngineBfWrite, m_nDataBytes) == 0x04, "Unexpected EngineBfWrite::m_nDataBytes offset");
static_assert(__builtin_offsetof(EngineBfWrite, m_nDataBits) == 0x08, "Unexpected EngineBfWrite::m_nDataBits offset");
static_assert(__builtin_offsetof(EngineBfWrite, m_iCurBit) == 0x0c, "Unexpected EngineBfWrite::m_iCurBit offset");
static_assert(__builtin_offsetof(EngineBfWrite, m_bOverflow) == 0x10, "Unexpected EngineBfWrite::m_bOverflow offset");
static_assert(__builtin_offsetof(EngineBfWrite, m_pDebugName) == 0x14, "Unexpected EngineBfWrite::m_pDebugName offset");

constexpr int kCBaseClientNetChannelOffset = 0xe8;
constexpr int kCNetChanReliableStreamOffset = 0x20;
constexpr int kCNetChanRemoteAddrOffset = 0x98;
constexpr int kFragNormalStream = 0;

constexpr int kSvcCreateStringTableNameOffset = 0x4c;
constexpr int kSvcCreateStringTableDataOutOffset = 0x90;

// Keep 4 KB headroom inside the 228,000-byte NET_MAX_PAYLOAD SendServerInfo buffer so trailing
// string tables and NET_SignonState (written after WriteBaselines returns) never overflow.
constexpr int kServerInfoFlushHeadroomBytes = 4096;
constexpr int kServerInfoMinBufferBytes = 65536;
constexpr int kServerInfoMaxSaneBufferBytes = 1024 * 1024;
constexpr int kSvcCreateStringTableFixedHeaderBits = 128;

using FnCreateFragmentsFromBuffer = bool (*)(void *netChan, void *bfWrite, int stream);

struct ServerInfoSplitContext
{
    void *netChan = nullptr;
    std::uint32_t flushedBytes = 0;
    bool flushedAny = false;
};

template <typename T>
inline T ReadField(const void *base, int offset)
{
    T value{};
    std::memcpy(&value, static_cast<const std::uint8_t *>(base) + offset, sizeof(value));
    return value;
}
#endif

struct ServerInfoSplitStats
{
    std::uint64_t calls = 0;
    std::uint64_t clients = 0;
    std::uint64_t flushes = 0;
    std::uint32_t maxBytes = 0;
    std::uint64_t errors = 0;
};

IGameConfig *g_GameConfig = nullptr;
bool g_Unloading = false;
bool g_CvarRegistered = false;
bool g_StatusCommandRegistered = false;

CDetour *g_SendServerInfoDetour = nullptr;
CDetour *g_WriteStringTableToBufDetour = nullptr;
#if !defined(_WIN32)
FnCreateFragmentsFromBuffer g_FnCreateFragmentsFromBuffer = nullptr;
ServerInfoSplitContext g_ServerInfoSplitCtx{};
bool g_ServerInfoLayoutWarned = false;
#endif

bool g_ServerInfoSplitCvar = true;
ServerInfoSplitStats g_Stats;
} // namespace

#if !defined(_WIN32)
namespace
{
bool IsValidEngineBfWrite(const EngineBfWrite *bw, int minBytes)
{
    if (!bw || !bw->m_pData)
        return false;
    if (bw->m_nDataBytes < minBytes || bw->m_nDataBytes > kServerInfoMaxSaneBufferBytes)
        return false;
    if (bw->m_nDataBits != bw->m_nDataBytes * 8)
        return false;
    if (bw->m_iCurBit < 0 || bw->m_iCurBit > bw->m_nDataBits)
        return false;
    return true;
}

void ResetEngineBfWrite(EngineBfWrite *bw)
{
    if (!bw || !bw->m_pData)
        return;
    int bytesWritten = (bw->m_iCurBit + 7) / 8;
    int bytesToClear = std::min(bw->m_nDataBytes, bytesWritten + 4);
    if (bytesToClear > 0)
        std::memset(bw->m_pData, 0, static_cast<std::size_t>(bytesToClear));
    bw->m_iCurBit = 0;
    bw->m_bOverflow = false;
}

bool FlushNetChanReliableStream(void *netChan)
{
    if (!netChan || !g_FnCreateFragmentsFromBuffer)
        return false;
    auto *reliable = reinterpret_cast<EngineBfWrite *>(
        static_cast<std::uint8_t *>(netChan) + kCNetChanReliableStreamOffset);
    if (!IsValidEngineBfWrite(reliable, kServerInfoMinBufferBytes) || reliable->m_bOverflow)
        return false;
    if (reliable->m_iCurBit <= 0)
        return true;
    if (!g_FnCreateFragmentsFromBuffer(netChan, reliable, kFragNormalStream))
        return false;
    ResetEngineBfWrite(reliable);
    return true;
}
} // namespace

// Engine fix: CBaseClient::SendServerInfo packs SVC_Print + SVC_ServerInfo + NET_Tick +
// NET_SetConVar + all stringtable baselines + NET_SignonState into one 228,000-byte bf_write.
// Custom maps lacking stringtable_dictionary.dct or oversized maps exceed 228,000 bytes when
// writing the "Scenes" table, triggering Host_Error("Overflow error writing string table baseline Scenes").
// Flushing completed chunks into CNetChan's ordered FRAG_NORMAL_STREAM waiting list before the
// buffer fills keeps every chunk within NET_MAX_PAYLOAD while remaining 100% stock-client safe.
DETOUR_DECL_MEMBER0(L4D2_CBaseClient_SendServerInfo, bool)
{
    if (!g_ServerInfoSplitCvar || !g_FnCreateFragmentsFromBuffer)
        return DETOUR_MEMBER_CALL(L4D2_CBaseClient_SendServerInfo)();

    void *netChan = ReadField<void *>(this, kCBaseClientNetChannelOffset);
    bool track = false;
    if (netChan)
    {
        int remoteAddrType = ReadField<int>(netChan, kCNetChanRemoteAddrOffset);
        auto *reliable = reinterpret_cast<EngineBfWrite *>(
            static_cast<std::uint8_t *>(netChan) + kCNetChanReliableStreamOffset);
        if (remoteAddrType != 0 && IsValidEngineBfWrite(reliable, kServerInfoMinBufferBytes))
        {
            if (reliable->m_iCurBit <= 0 || FlushNetChanReliableStream(netChan))
                track = true;
            else
                ++g_Stats.errors;
        }
        else if (remoteAddrType != 0 && !g_ServerInfoLayoutWarned)
        {
            g_ServerInfoLayoutWarned = true;
            ++g_Stats.errors;
            smutils->LogError(myself, "Unexpected CNetChan layout in SendServerInfo; baseline split skipped");
        }
    }

    if (!track)
        return DETOUR_MEMBER_CALL(L4D2_CBaseClient_SendServerInfo)();

    ++g_Stats.calls;
    struct ScopeGuard
    {
        ServerInfoSplitContext prev;
        explicit ScopeGuard(void *chan) : prev(g_ServerInfoSplitCtx)
        {
            g_ServerInfoSplitCtx = ServerInfoSplitContext{chan, 0, false};
        }
        ~ScopeGuard()
        {
            g_ServerInfoSplitCtx = prev;
        }
    } guard(netChan);

    return DETOUR_MEMBER_CALL(L4D2_CBaseClient_SendServerInfo)();
}

DETOUR_DECL_MEMBER1(L4D2_SVC_CreateStringTable_WriteToBuffer, bool, void *, rawBuf)
{
    void *netChan = g_ServerInfoSplitCtx.netChan;
    if (!netChan || !g_ServerInfoSplitCvar || !g_FnCreateFragmentsFromBuffer || !rawBuf)
        return DETOUR_MEMBER_CALL(L4D2_SVC_CreateStringTable_WriteToBuffer)(rawBuf);

    auto *buf = static_cast<EngineBfWrite *>(rawBuf);
    if (!IsValidEngineBfWrite(buf, kServerInfoMinBufferBytes) || buf->m_bOverflow ||
        !buf->m_pDebugName || std::strcmp(buf->m_pDebugName, "SV_SendServerinfo->msg") != 0)
    {
        return DETOUR_MEMBER_CALL(L4D2_SVC_CreateStringTable_WriteToBuffer)(rawBuf);
    }

    const char *tableName = ReadField<const char *>(this, kSvcCreateStringTableNameOffset);
    const auto *dataOut = reinterpret_cast<const EngineBfWrite *>(
        reinterpret_cast<const std::uint8_t *>(this) + kSvcCreateStringTableDataOutOffset);
    if (!tableName || !IsValidEngineBfWrite(dataOut, 1))
    {
        if (!g_ServerInfoLayoutWarned)
        {
            g_ServerInfoLayoutWarned = true;
            ++g_Stats.errors;
            smutils->LogError(myself, "Unexpected SVC_CreateStringTable layout in WriteToBuffer; baseline split skipped");
        }
        return DETOUR_MEMBER_CALL(L4D2_SVC_CreateStringTable_WriteToBuffer)(rawBuf);
    }

    int nameLen = 0;
    while (nameLen < 255 && tableName[nameLen] != '\0')
        ++nameLen;

    const std::int64_t tableBits =
        static_cast<std::int64_t>(kSvcCreateStringTableFixedHeaderBits) +
        static_cast<std::int64_t>(nameLen + 1) * 8 +
        static_cast<std::int64_t>(dataOut->m_iCurBit);
    const std::int64_t headroomBits = static_cast<std::int64_t>(kServerInfoFlushHeadroomBytes) * 8;
    const std::int64_t remainingBits =
        static_cast<std::int64_t>(buf->m_nDataBits) - static_cast<std::int64_t>(buf->m_iCurBit);

    if (buf->m_iCurBit > 0 && remainingBits < tableBits + headroomBits)
    {
        const std::uint32_t flushedBytes = static_cast<std::uint32_t>((buf->m_iCurBit + 7) / 8);
        const std::uint32_t tableBytes = static_cast<std::uint32_t>((tableBits + 7) / 8);
        if (FlushNetChanReliableStream(netChan) &&
            g_FnCreateFragmentsFromBuffer(netChan, buf, kFragNormalStream))
        {
            ResetEngineBfWrite(buf);
            g_ServerInfoSplitCtx.flushedBytes += flushedBytes;
            ++g_Stats.flushes;
            if (!g_ServerInfoSplitCtx.flushedAny)
            {
                g_ServerInfoSplitCtx.flushedAny = true;
                ++g_Stats.clients;
            }
            if (g_Stats.flushes <= 32)
            {
                smutils->LogMessage(
                    myself,
                    "Split SendServerInfo before string table '%s' (flushed=%uB, nextTable=%uB, bufMax=%dB)",
                    tableName,
                    flushedBytes,
                    tableBytes,
                    buf->m_nDataBytes);
            }
        }
        else
        {
            ++g_Stats.errors;
            smutils->LogError(
                myself,
                "Failed to flush SendServerInfo fragment before string table '%s'",
                tableName);
        }
    }

    bool ok = DETOUR_MEMBER_CALL(L4D2_SVC_CreateStringTable_WriteToBuffer)(rawBuf);
    if (ok && buf->m_iCurBit >= 0)
    {
        const std::uint32_t totalBytes =
            g_ServerInfoSplitCtx.flushedBytes + static_cast<std::uint32_t>((buf->m_iCurBit + 7) / 8);
        if (totalBytes > g_Stats.maxBytes)
            g_Stats.maxBytes = totalBytes;
    }
    return ok;
}
#endif

namespace
{
void DestroyDetour(CDetour *&detour)
{
    if (!detour)
        return;
    detour->Destroy();
    detour = nullptr;
}

void OnServerInfoSplitCvarChanged(IConVar *var, const char *, float)
{
    if (g_Unloading)
        return;
    ConVarRef ref(var);
    g_ServerInfoSplitCvar = ref.GetInt() != 0;
}

ConVar g_CvServerInfoSplit(
    "l4d2_serverinfo_split", "1", FCVAR_NONE,
    "Flush CBaseClient::SendServerInfo stringtable baselines across reliable fragments before the 228KB NET_MAX_PAYLOAD limit overflows.",
    true, 0.0f, true, 1.0f, OnServerInfoSplitCvarChanged);

void Command_ServerInfoSplitStatus(const CCommand &)
{
    g_SMAPI->ConPrintf(
        "[L4D2 ServerInfo Split] version=%s cvar=%d ready=%d detours=%d/%d calls=%llu clients=%llu flushes=%llu maxBytes=%u errors=%llu\n",
        SMEXT_CONF_VERSION,
        g_ServerInfoSplitCvar ? 1 : 0,
#if !defined(_WIN32)
        (g_FnCreateFragmentsFromBuffer && g_SendServerInfoDetour && g_WriteStringTableToBufDetour) ? 1 : 0,
#else
        0,
#endif
        g_SendServerInfoDetour ? 1 : 0,
        g_WriteStringTableToBufDetour ? 1 : 0,
        static_cast<unsigned long long>(g_Stats.calls),
        static_cast<unsigned long long>(g_Stats.clients),
        static_cast<unsigned long long>(g_Stats.flushes),
        static_cast<unsigned int>(g_Stats.maxBytes),
        static_cast<unsigned long long>(g_Stats.errors));
}

ConCommand g_StatusCommand(
    "sm_l4d2_serverinfo_split_status",
    Command_ServerInfoSplitStatus,
    "Show L4D2 ServerInfo Split detour status and chunk flush diagnostics.",
    FCVAR_NONE);

void CreateDetours()
{
#if !defined(_WIN32)
    void *sendServerInfoAddr = nullptr;
    void *writeStringTableAddr = nullptr;
    void *createFragmentsAddr = nullptr;
    if (g_GameConfig->GetMemSig("CBaseClient::SendServerInfo", &sendServerInfoAddr) && sendServerInfoAddr &&
        g_GameConfig->GetMemSig("SVC_CreateStringTable::WriteToBuffer", &writeStringTableAddr) && writeStringTableAddr &&
        g_GameConfig->GetMemSig("CNetChan::CreateFragmentsFromBuffer", &createFragmentsAddr) && createFragmentsAddr)
    {
        g_FnCreateFragmentsFromBuffer = reinterpret_cast<FnCreateFragmentsFromBuffer>(createFragmentsAddr);
        g_SendServerInfoDetour = DETOUR_CREATE_MEMBER(L4D2_CBaseClient_SendServerInfo, sendServerInfoAddr);
        g_WriteStringTableToBufDetour = DETOUR_CREATE_MEMBER(L4D2_SVC_CreateStringTable_WriteToBuffer, writeStringTableAddr);
        if (g_SendServerInfoDetour && g_WriteStringTableToBufDetour)
        {
            g_SendServerInfoDetour->EnableDetour();
            g_WriteStringTableToBufDetour->EnableDetour();
        }
        else
        {
            DestroyDetour(g_WriteStringTableToBufDetour);
            DestroyDetour(g_SendServerInfoDetour);
            g_FnCreateFragmentsFromBuffer = nullptr;
            ++g_Stats.errors;
            smutils->LogError(myself, "Failed to create SendServerInfo baseline split detours; fix disabled");
        }
    }
    else
    {
        ++g_Stats.errors;
        smutils->LogError(myself, "Failed to resolve SendServerInfo/CreateStringTable/CreateFragmentsFromBuffer signatures; baseline split disabled");
    }
#endif
}
} // namespace

L4D2ServerInfoSplitExtension g_L4D2ServerInfoSplit;
CGlobalVars *gpGlobals = nullptr;
SMEXT_LINK(&g_L4D2ServerInfoSplit);

bool L4D2ServerInfoSplitExtension::SDK_OnMetamodLoad(ISmmAPI *ismm, char *error, size_t maxlen, bool)
{
    gpGlobals = ismm->GetCGlobals();
    if (!gpGlobals)
    {
        std::snprintf(error, maxlen, "Could not obtain CGlobalVars");
        return false;
    }

    ICvar *icvar = nullptr;
    GET_V_IFACE_CURRENT(GetEngineFactory, icvar, ICvar, CVAR_INTERFACE_VERSION);
    g_pCVar = icvar;
    return true;
}

bool L4D2ServerInfoSplitExtension::SDK_OnLoad(char *error, size_t maxlength, bool late)
{
    g_Unloading = false;

    if (late)
    {
        std::snprintf(error, maxlength, "L4D2 ServerInfo Split must be loaded during server startup; restart the server after installing it");
        return false;
    }

    if (std::strcmp(g_pSM->GetGameFolderName(), "left4dead2") != 0)
    {
        std::snprintf(error, maxlength, "L4D2 ServerInfo Split only supports Left 4 Dead 2");
        return false;
    }

    char configError[256] = "";
    if (!gameconfs->LoadGameConfigFile("l4d2_serverinfo_split.games", &g_GameConfig, configError, sizeof(configError)))
    {
        std::snprintf(error, maxlength, "Could not load l4d2_serverinfo_split.games: %s", configError);
        return false;
    }

    CDetourManager::Init(g_pSM->GetScriptingEngine(), g_GameConfig);
    CreateDetours();

    sharesys->RegisterLibrary(myself, "l4d2_serverinfo_split");

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_CvServerInfoSplit))
    {
        std::snprintf(error, maxlength, "Could not register ConVar l4d2_serverinfo_split");
        SDK_OnUnload();
        return false;
    }
    g_CvarRegistered = true;
    g_ServerInfoSplitCvar = g_CvServerInfoSplit.GetInt() != 0;

    if (!g_SMAPI->RegisterConCommandBase(g_PLAPI, &g_StatusCommand))
    {
        std::snprintf(error, maxlength, "Could not register sm_l4d2_serverinfo_split_status");
        SDK_OnUnload();
        return false;
    }
    g_StatusCommandRegistered = true;

    return true;
}

void L4D2ServerInfoSplitExtension::SDK_OnUnload()
{
    g_Unloading = true;

    if (g_StatusCommandRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_StatusCommand);
        g_StatusCommandRegistered = false;
    }
    if (g_CvarRegistered)
    {
        g_SMAPI->UnregisterConCommandBase(g_PLAPI, &g_CvServerInfoSplit);
        g_CvarRegistered = false;
    }

    DestroyDetour(g_WriteStringTableToBufDetour);
    DestroyDetour(g_SendServerInfoDetour);
#if !defined(_WIN32)
    g_FnCreateFragmentsFromBuffer = nullptr;
    g_ServerInfoSplitCtx = {};
    g_ServerInfoLayoutWarned = false;
#endif

    if (g_GameConfig)
    {
        gameconfs->CloseGameConfigFile(g_GameConfig);
        g_GameConfig = nullptr;
    }
}
