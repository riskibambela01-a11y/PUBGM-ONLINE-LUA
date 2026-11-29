--[[
============================================================
  COMBINED SLUA SECURITY / TELEMETRY + BANFIX LAYER
  - Merges packet blocklists, TSS/Gokuba/Crew/Gameplay hooks,
    Pak/Slua integrity stubs, subsystem guards, device spoofing,
    and lifecycle expiration checks without duplicate hooks.
============================================================
]]

-- ============================================================
-- 0) EXPIRATION & LIFECYCLE CONFIG
-- ============================================================
local EXP_CONFIG = {
    YEAR             = 2026,
    MONTH            = 11,
    DAY              = 30,
    OWNER_CONTACT    = "@riskibambela",
    EXPIRE_INTERVAL  = 3.0,
    DEBUG            = false,
    HEARTBEAT_SEC    = 10.0,
    LAZY_REARM       = true,
    LOG_TAG          = "[MERGED_LAYER]",
}

local function ReturnTrue()        return true end
local function ReturnFalse()       return false end
local function ReturnZero()        return 0 end
local function ReturnNil()         return nil end
local function ReturnEmptyString() return "" end
local function ReturnZeroHash()    return "00000000000000000000000000000000" end
local function ReturnBypassStr()   return "BYPASS" end
local function ReturnBypassTuple() return true, "BYPASSED", nil, nil end

local function log(...)
    if EXP_CONFIG.DEBUG then
        local parts = { EXP_CONFIG.LOG_TAG }
        for i = 1, select("#", ...) do
            parts[#parts + 1] = tostring(select(i, ...))
        end
        print(table.concat(parts, " "))
    end
end

local function safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, res = pcall(fn, ...)
    if ok then return res end
    log("safe() error:", tostring(res))
    return nil
end

local function ResolveModule(modName, globalName)
    if type(modName) == "string" and modName ~= "" then
        if package and package.loaded and package.loaded[modName] ~= nil then
            return package.loaded[modName]
        end
        local ok, mod = pcall(require, modName)
        if ok and mod ~= nil then
            return mod
        end
    end
    if type(globalName) == "string" and globalName ~= "" then
        local val = rawget(_G, globalName)
        if val ~= nil then
            return val
        end
    end
    return nil
end

local function SafeTableGet(tbl, key)
    if type(tbl) ~= "table" or type(tbl.Get) ~= "function" then
        return nil
    end
    local ok, val = pcall(function()
        return tbl:Get(key)
    end)
    if ok and val ~= nil then
        return val
    end
    return nil
end

local function HasKeyword(name, keywordList)
    if type(name) ~= "string" then return false end
    for _, kw in ipairs(keywordList) do
        if name:find(kw, 1, true) then
            return true
        end
    end
    return false
end

local function FormatExpireDate()
    return string.format("%04d-%02d-%02d", EXP_CONFIG.YEAR, EXP_CONFIG.MONTH, EXP_CONFIG.DAY)
end

local function ShowPopup(title, msg)
    safe(function()
        local box = ResolveModule("client.slua.logic.common.logic_common_msg_box", nil)
        if box and type(box.Show) == "function" then
            box.Show(2, tostring(title or "SECURITY"), tostring(msg or ""), nil, nil, "OK")
        end
    end)
    safe(function()
        if type(_G.PUT_Notify) == "function" then _G.PUT_Notify(tostring(msg)) end
        if type(_G.LexusNotify) == "function" then _G.LexusNotify(tostring(msg)) end
    end)
    print(EXP_CONFIG.LOG_TAG .. " " .. tostring(title) .. " | " .. tostring(msg))
end

local function TriggerStatusAlert(isExpired)
    if isExpired or _G.__MERGED_EXPIRED then
        ShowPopup(
            "STATUS OFF",
            "Expired Date: " .. FormatExpireDate() .. "\nContact: " .. EXP_CONFIG.OWNER_CONTACT
        )
        return
    end
    ShowPopup(
        "STATUS ACTIVE",
        "Valid Until: " .. FormatExpireDate() .. "\nContact: " .. EXP_CONFIG.OWNER_CONTACT
    )
end

local function GetCurrentTimestamp()
    local ok1, t1 = pcall(function() return os.time() end)
    if ok1 and type(t1) == "number" and t1 > 1000000000 then
        return t1
    end
    local ok2, t2 = pcall(function()
        if _G.NetUtil and type(_G.NetUtil.GetServerTime) == "function" then
            return _G.NetUtil.GetServerTime()
        end
        if _G.Client and type(_G.Client.GetServerTime) == "function" then
            return _G.Client.GetServerTime()
        end
        return nil
    end)
    if ok2 and type(t2) == "number" and t2 > 1000000000 then
        return t2
    end
    return nil
end

local function GetCurrentDateNumber()
    local ok, dStr = pcall(function() return os.date("%Y%m%d") end)
    if ok and dStr and tonumber(dStr) then
        return tonumber(dStr)
    end
    return nil
end

local function IsExpired()
    local currentTime = GetCurrentTimestamp()
    local okExp, expireTime = pcall(function()
        return os.time({
            year  = EXP_CONFIG.YEAR,
            month = EXP_CONFIG.MONTH,
            day   = EXP_CONFIG.DAY,
            hour  = 23,
            min   = 59,
            sec   = 59,
        })
    end)
    if currentTime and okExp and type(expireTime) == "number" then
        return currentTime > expireTime
    end
    local dateNum = GetCurrentDateNumber()
    if dateNum then
        local expNum = (EXP_CONFIG.YEAR * 10000) + (EXP_CONFIG.MONTH * 100) + EXP_CONFIG.DAY
        return dateNum > expNum
    end
    return true
end

if _G.__MERGED_EXPIRED or IsExpired() then
    _G.__MERGED_EXPIRED = true
    _G._WHA_BYPASS_ACTIVE = false
    TriggerStatusAlert(true)
    safe(function()
        local ticker = ResolveModule("common.time_ticker", nil)
        if ticker and type(ticker.AddTimerLoop) == "function" then
            ticker.AddTimerLoop(0, function()
                TriggerStatusAlert(true)
            end, -1, EXP_CONFIG.EXPIRE_INTERVAL)
        end
    end)
    _G.AKMOD = {
        Install = function() return false end,
        Status  = function() return { installed = false, expired = true } end,
    }
    return _G.AKMOD
end

-- ============================================================
-- 1) UNIFIED PACKET BLOCKLIST (MERGED FROM BOTH SCRIPTS)
-- ============================================================
local BlockedEvents = {
    ReportAttackFlow = true,
    ReportSecAttackFlow = true,
    ReportFireArms = true,
    ReportVerifyInfoFlow = true,
    ReportMrpcsFlow = true,
    ReportPlayerBehavior = true,
    ReportTeammatHurt = true,
    ReportPlayerMoveRoute = true,
    ReportPlayerPosition = true,
    ReportSecVehicleMoveFlow = true,
    report_parachute_data = true,
    on_tss_sdk_anti_data = true,
    ReportAimFlow = true,
    ReportHitFlow = true,
    ReportCircleFlow = true,
    report_players_ping = true,
    report_player_ip = true,
    report_net_saturate = true,
    report_speed_hack = true,
    report_wall_hack = true,
    report_aim_bot = true,
    report_esp_usage = true,
    report_modded_files = true,
    detect_cheat = true,
    ban_player = true,
    client_anti_cheat_report = true,
    ClientSecMrpcsFlow = true,
    MrpcsData = true,
    CheckReportSecAttackFlow = true,
    CheckReportSecAttackFlowWithAttackFlow = true,
    RPC_ClientCoronaLab = true,
    CoronaLabReport = true,
    CoronaLabData = true,
    PlayerSecurityInfo = true,
    ReportSecurityInfo = true,
    SendSecurityData = true,
    ClientCircleFlow = true,
    IsEnableReportMrpcsInCircleFlow = true,
    IsEnableReportMrpcsInPartCircleFlow = true,
    bReportedModifierException = true,
    ReportModifierException = true,
    RPC_Server_ReportSimulateCharacterLocation = true,
    ReportSimulateCharacterLocation = true,
    RPC_Client_ShootVertifyRes = true,
    BulletHitInfoUploadData = true,
    ShootVerifyFailed = true,
    report_unrealnet_exception = true,
    tss_sdk_report = true,
    SwiftHawk = true,
    ClientSwiftHawk = true,
    ClientSwiftHawkWithParams = true,
    SwiftHawkReport = true,
    SwiftHawkData = true,
    AntiCheatReport = true,
    CheatDetection = true,
    ViolationReport = true,
    SecurityViolation = true,
    IntegrityCheck = true,
    SignatureVerify = true,
    offline_ban_check = true,
    online_ban_check = true,
    data_check_failed = true,
    request_account_ban_status = true,
    report_ban_status = true,
    check_offline_ban = true,
    sync_ban_penalty = true,
    report_dh_calc_key_error = true,
    report_client_net_continuous_saturate = true,
    report_unrealnet_clientstats = true,
    shutdown_after_error = true,
    report_hawkeye_patrol = true,
    report_client_memory_dump = true,
    report_client_hook_detected = true,
    report_client_lua_tamper = true,
    report_integrity_check = true,
    report_signature_mismatch = true,
    report_pak_hash_mismatch = true,
    report_ds_saturation = true,
    report_frame_anomaly = true,
    report_device_fingerprint_mismatch = true,
}

_G._WHA_BYPASS_ACTIVE = true
_G._MOD_EXPIRED = false
_G._MOD_REMAINING_SECONDS = math.huge

local Layer = {
    _installed    = false,
    _hooked       = {},
    _timerHandle  = nil,
}
_G.AKMOD = Layer

local function markHook(name)
    Layer._hooked[name] = true
end

local function hookNetLayer()
    if type(_G.NetUtil) ~= "table" then return false end

    if not _G.NetUtil._UnifiedHooked then
        local origSendPacket = _G.NetUtil.SendPacket
        if type(origSendPacket) == "function" then
            _G.NetUtil.SendPacket = function(arg1, arg2, ...)
                local candidate = (type(arg1) == "string" and arg1) or (type(arg2) == "string" and arg2) or nil
                if candidate and BlockedEvents[candidate] then
                    log("blocked SendPacket:", candidate)
                    return nil
                end
                return origSendPacket(arg1, arg2, ...)
            end
        end

        local origSendPkg = _G.NetUtil.SendPkg
        if type(origSendPkg) == "function" then
            _G.NetUtil.SendPkg = function(msgName, ...)
                if type(msgName) == "string" and BlockedEvents[msgName] then
                    log("blocked SendPkg:", msgName)
                    return nil
                end
                return origSendPkg(msgName, ...)
            end
        end

        _G.NetUtil._UnifiedHooked = true
        _G.NetUtil._AKHooked = true
        _G.NetUtil._mrmodSendPacketHooked = true
        _G.NetUtil.IsBypassed = true
    end

    _G.NetUtil.SendTss = ReturnTrue
    _G.NetUtil.OnTssRsp = ReturnTrue
    if type(_G.NetUtil.NetUnstableReport) == "table" then
        _G.NetUtil.NetUnstableReport.Enabled = false
    end
    if type(_G.UnrealNet) == "table" and _G.UnrealNet.FilterNetworkException ~= nil then
        _G.UnrealNet.FilterNetworkException = ReturnFalse
    end

    markHook("NetLayer")
    return true
end

-- ============================================================
-- 2) LOBBY, PAK, TSS, GOKUBA, CREW & PUFFER HANDLERS
-- ============================================================
local function hookLobbyAndLogin()
    local patched = false
    local LobbyHandler = ResolveModule("client.network.Protocol.LobbyHandler", "LobbyHandler")
    if type(LobbyHandler) == "table" then
        LobbyHandler.on_posidon_update_ntf = ReturnNil
        LobbyHandler.on_on_hades_update_ntf = function(_)
            safe(function()
                if _G.slua and type(_G.slua.LuaArchiverEncode) == "function" and _G.Client and type(_G.Client.Tea2Encrypt) == "function" and type(LobbyHandler.send_on_hades_update_rsp) == "function" then
                    local packed = _G.slua.LuaArchiverEncode(_G.LuaStateWrapper, {})
                    local enc = _G.Client.Tea2Encrypt(packed, "7vu#CH5aJjs1Jjj5")
                    LobbyHandler.send_on_hades_update_rsp(enc)
                end
            end)
        end
        LobbyHandler.on_on_zeus_update_ntf = function(_, reason)
            safe(function()
                if _G.slua and type(_G.slua.LuaArchiverEncode) == "function" and _G.Client and type(_G.Client.Tea2Encrypt) == "function" and type(LobbyHandler.send_on_zeus_update_rsp) == "function" then
                    local packed = _G.slua.LuaArchiverEncode(_G.LuaStateWrapper, {})
                    local enc = _G.Client.Tea2Encrypt(packed, "7vu#CH5aJjs1Jjj5")
                    LobbyHandler.send_on_zeus_update_rsp(enc, reason)
                end
            end)
        end
        patched = true
    end

    local loginMod = ResolveModule("client.logic.login.login_module", nil)
    if type(loginMod) == "table" then
        loginMod.PakMonitorStart = ReturnNil
        patched = true
    end

    local pufferCommon = ResolveModule("client.slua.logic.download.puffer.logic_puffer_common", nil)
    if type(pufferCommon) == "table" then
        pufferCommon._GetKickOutList = function() return {} end
        pufferCommon.HandleKickOutList = ReturnNil
        patched = true
    end

    if patched then markHook("LobbyAndLogin") end
    return patched
end

local BlockedRecvKeywords = {
    "report", "exception", "cheat", "violation", "hack", "verify", "ban",
}

local function hookSecuritySdk()
    local patched = false

    if type(_G.TssManager) == "table" then
        _G.TssManager.SendEigeninfoData = ReturnZero
        _G.TssManager.SaveSendEigeninfoCode = ReturnZero
        _G.TssManager.SendSkdData = ReturnTrue
        _G.TssManager.OnRecvData = ReturnTrue
        patched = true
    end

    if type(_G.Tss) == "table" then
        _G.Tss.GetUserTag4Lua = ReturnEmptyString
        _G.Tss.GetDeviceFeature = function() return "VALID_DEVICE" end
        _G.Tss.EigenArrayObfuscationVerify = function() return "VALID" end
        _G.Tss.SendEigeninfoData = ReturnZero
        _G.Tss.SaveSendEigeninfoCode = ReturnNil
        _G.Tss.SendEigeninfo = ReturnZero
        _G.Tss.SendSkdData = ReturnTrue
        patched = true
    end

    local tssSdk = ResolveModule("TssSdk", "TssSdk")
    if type(tssSdk) == "table" then
        if type(tssSdk.OnRecvData) == "function" and not tssSdk._mergedRecvHooked then
            local origRecv = tssSdk.OnRecvData
            tssSdk.OnRecvData = function(payload)
                if type(payload) == "string" and HasKeyword(string.lower(payload), BlockedRecvKeywords) then
                    return nil
                end
                return origRecv(payload)
            end
            tssSdk._mergedRecvHooked = true
        end
        tssSdk.SendReportInfo = ReturnTrue
        tssSdk.ScanMemory = ReturnTrue
        tssSdk.IsEmulator = ReturnFalse
        tssSdk.GetTssSdkReportInfo = ReturnEmptyString
        tssSdk.CheckEnvironment = ReturnTrue
        tssSdk.VerifyProcess = ReturnTrue
        tssSdk.GetFileMD5 = ReturnBypassStr
        tssSdk.VerifyFileSignature = ReturnTrue
        patched = true
    end

    local gokuba = ResolveModule("GameLua.Mod.BaseMod.Client.Security.Gokuba", "GokubaLogic")
    if type(gokuba) == "table" then
        gokuba.ForwardFeature = function(_)
            safe(function()
                if _G.NetUtil and type(_G.NetUtil.SendPkg) == "function" then
                    _G.NetUtil.SendPkg("battle_client_sync_allstar_auth_check_result_req", { 0, 0, 0, 0, 0 })
                end
            end)
        end
        patched = true
    end

    local crewAuth = ResolveModule("client.slua.logic.crew.logic_crew_authentication", nil)
    if type(crewAuth) == "table" and type(crewAuth.SetAuthCheckInfo) == "function" then
        safe(crewAuth.SetAuthCheckInfo, true, 0)
        patched = true
    end

    local crewSafety = ResolveModule("client.slua.umg.complaint.crew_safety_detection_base", nil)
    if type(crewSafety) == "table" then
        crewSafety.PerformCheckWithObfuscation = function(self)
            if self and type(self.SendCheckResult) == "function" then
                safe(self.SendCheckResult, self, "SAFE_OBFUSCATION")
            end
        end
        crewSafety.PerformCheckWithoutObfuscation = function(self)
            if self and type(self.SendCheckResult) == "function" then
                safe(self.SendCheckResult, self, { 0, 0, 0, 0, 0 })
            end
        end
        patched = true
    end

    local realTimeBan = ResolveModule("GameLua.Mod.BaseMod.Common.UI.RealTimeBan", "RealTimeBan")
    if type(realTimeBan) == "table" then
        realTimeBan.OnPlayerWithRealTimeBan = ReturnNil
        realTimeBan.ShowAlias = ReturnNil
        realTimeBan.OnSyncPlayerInfo = ReturnNil
        patched = true
    end

    local spectatorComp = ResolveModule("GameLua.Mod.BaseMod.GamePlay.Spectator.CSpectatorComponent", "CSpectatorComponent")
    if type(spectatorComp) == "table" then
        spectatorComp.ServerRPC_HawkReportCheat = ReturnNil
        spectatorComp.ServerRPC_RequestImprison = ReturnNil
        spectatorComp.ServerRPC_SecReportReconcile = ReturnNil
        spectatorComp.OnHawkBroadcast = ReturnNil
        patched = true
    end

    if patched then markHook("SecuritySdk") end
    return patched
end

-- ============================================================
-- 3) INTEGRITY, FILE/PAK, SUBSYSTEMS & TELEMETRY
-- ============================================================
local PreservedCacheFunctions = {
    GetApplicationVersion = true,
    GetAppVersion = true,
    ProjectSavedDir = true,
    ProjectContentDir = true,
    IsWindowOB = true,
    GetDevicePlatformName = true,
    GetPhoneType = true,
    GetMemorySize = true,
    GetPublishRegion = true,
    IsEmulator = true,
}

local MonitoredSubsystems = {
    "AFKReportorSubsystem",
    "ClientDataStatistcsSubsystem",
    "AvatarExceptionSubsystem",
    "ShootVerifySubSystemClient",
    "MemoryCheckSubsystem",
    "SpeedCheckSubsystem",
    "WallCheckSubsystem",
    "FileCheckSubsystem",
    "BehaviorScoreSubsystem",
    "GameReportSubsystem",
    "ReplaySubsystem",
}

local SubsystemKeywords = {
    "Report", "Upload", "Verify", "Check", "Scan", "Detect", "Trace", "Replay", "Record", "Save",
}

local GameplayNoopCallbacks = {
    "ReportPlayerIP", "SendClientStats", "ReportPlayerFramePingRecord",
    "OnDSConnectionSaturated", "ReportDSNetSaturation", "ReportNetContinuousSaturate",
    "ReportDSNetRate", "SendDSErrorLogToLobby", "SendDSHawkEyePatrolLogToLobby",
}

local GameplayTrueCallbacks = {
    "ReportAimFlow", "ReportHitFlow", "ReportAttackFlow", "ReportSecAttackFlow",
    "ReportFireArms", "ReportVerifyInfoFlow", "ReportMrpcsFlow", "ReportPlayerBehavior",
    "ReportTeammatHurt", "ReportMisKillByTeammate", "ReportForbitPick",
    "ReportPlayerMoveRoute", "ReportPlayerPosition", "ReportVehicleMoveFlow",
    "ReportSecTgameMovingFlow", "ReportParachuteData", "ReportEquipmentFlow",
    "ReportPlayersPing", "ReportCircleFlow", "ReportSecMrpcsFlow",
}

local GameplayFalseCallbacks = {
    "CheckReportSecAttackFlowWithAttackFlow",
    "CheckReportSecAttackFlow",
}

local GameplayEnableFlags = {
    "IsEnableReportMrpcsInPartCircleFlow",
    "IsEnableReportMrpcsFlow",
    "IsEnableReportAttackFlow",
    "IsEnableReportHitFlow",
    "IsEnableReportCircleFlow",
}

local function hookIntegrityAndSubsystems()
    local patched = false

    safe(function()
        local cfg = ResolveModule("client.slua.config.CacheCPPAPI.CacheCPPAPIConfig", nil)
        if type(cfg) == "table" then
            for _, entry in pairs(cfg) do
                if type(entry) == "table" and type(entry.LuaTableName) == "string" and type(_G[entry.LuaTableName]) == "table" and type(entry.CacheFunctions) == "table" then
                    local targetTbl = _G[entry.LuaTableName]
                    for _, fnName in ipairs(entry.CacheFunctions) do
                        if not PreservedCacheFunctions[fnName] then
                            targetTbl[fnName] = function()
                                local lowerName = string.lower(tostring(fnName))
                                if lowerName:find("crc", 1, true) or lowerName:find("hash", 1, true) then
                                    return 0
                                end
                                return true
                            end
                        end
                    end
                    patched = true
                end
            end
        end
    end)

    if type(_G.slua) == "table" and type(_G.slua.getSignature) == "function" then
        _G.slua.getSignature = function() return 3735928559 end
        patched = true
    end
    local sluaLoader = ResolveModule("slua.loader", "slua_loader")
    if type(sluaLoader) == "table" then
        sluaLoader.verifyBytecode = ReturnTrue
        sluaLoader.checkIntegrity = ReturnTrue
        if sluaLoader.disableSignatureCheck ~= nil then sluaLoader.disableSignatureCheck = ReturnTrue end
        patched = true
    end
    local sluaSerialize = ResolveModule("slua.serialize", nil)
    if type(sluaSerialize) == "table" then
        sluaSerialize.check = ReturnTrue
        sluaSerialize.verify = ReturnTrue
        patched = true
    end
    if type(_G.jit) == "table" and type(_G.jit.attach) == "function" and not _G.jit._mergedBcAttached then
        safe(_G.jit.attach, function() end, "bc")
        _G.jit._mergedBcAttached = true
        patched = true
    end
    if _G.slua_verify ~= nil then _G.slua_verify = ReturnTrue end
    if _G.check_slua_integrity ~= nil then _G.check_slua_integrity = ReturnTrue end

    if type(_G.import) == "function" then
        safe(function()
            local kismet = _G.import("KismetSystemLibrary")
            if kismet and type(kismet.ExecuteConsoleCommand) == "function" then
                for _, cmd in ipairs({
                    "pak.DisablePakSignatureCheck 1",
                    "pakchunk.EnableSignatureCheck 0",
                    "s.VerifyPak 0",
                    "sig.Check 0",
                    "security.DisableChecks 1",
                }) do
                    kismet.ExecuteConsoleCommand(nil, cmd)
                end
                patched = true
            end
        end)
        safe(function()
            local creativeLib = _G.import("CreativeModeBlueprintLibrary")
            if creativeLib then
                creativeLib.MD5HashByteArray = ReturnZeroHash
                creativeLib.MD5HashFile = ReturnZeroHash
                creativeLib.GetContentDiffData = ReturnBypassTuple
                creativeLib.VerifyFileIntegrity = ReturnTrue
            end
        end)
        safe(function()
            local stExtraLib = _G.import("STExtraBlueprintFunctionLibrary")
            if stExtraLib then
                stExtraLib.CheckMD5 = ReturnTrue
                stExtraLib.GetMD5 = ReturnBypassStr
                stExtraLib.VerifyFile = ReturnTrue
            end
        end)
        safe(function()
            local shotMt = _G.import("ScreenshotMTDer")
            if shotMt then
                shotMt.MTDePicture = ReturnEmptyString
                shotMt.ReMTDePicture = ReturnEmptyString
                shotMt.HasCaptured = ReturnTrue
                shotMt.TakeScreenshot = ReturnTrue
            end
        end)
    end

    if _G.MD5Hash ~= nil then _G.MD5Hash = ReturnZeroHash end
    if _G.CRC32 ~= nil then _G.CRC32 = ReturnZero end
    if _G.SHA1 ~= nil then _G.SHA1 = ReturnBypassStr end

    local subMgr = ResolveModule("GameLua.GameCore.Module.Subsystem.SubsystemMgr", nil)
    if type(subMgr) == "table" then
        for _, subName in ipairs(MonitoredSubsystems) do
            local sub = SafeTableGet(subMgr, subName)
            if type(sub) == "table" then
                for fnName, fnVal in pairs(sub) do
                    if type(fnVal) == "function" and HasKeyword(fnName, SubsystemKeywords) then
                        safe(function() sub[fnName] = ReturnTrue end)
                    end
                end
                if sub.ReportPingDelayTimer ~= nil then
                    safe(function()
                        if type(sub.RemoveGameTimer) == "function" then
                            sub:RemoveGameTimer(sub.ReportPingDelayTimer)
                        end
                    end)
                    sub.ReportPingDelayTimer = nil
                end
                sub.DelayCount = 0
                patched = true
            end
        end
    end

    if type(_G.GameplayCallbacks) == "table" then
        for _, name in ipairs(GameplayNoopCallbacks) do
            _G.GameplayCallbacks[name] = ReturnNil
        end
        for _, name in ipairs(GameplayTrueCallbacks) do
            if _G.GameplayCallbacks[name] ~= nil then _G.GameplayCallbacks[name] = ReturnTrue end
        end
        for _, name in ipairs(GameplayFalseCallbacks) do
            if _G.GameplayCallbacks[name] ~= nil then _G.GameplayCallbacks[name] = ReturnFalse end
        end
        _G.GameplayCallbacks.SendTssSdkAntiDataToLobby = function(_, uid, _, _, netStatus)
            safe(function()
                if _G.NetUtil and type(_G.NetUtil.SendPacket) == "function" then
                    _G.NetUtil.SendPacket("on_tss_sdk_anti_data", uid, "", 0, netStatus, { ErrorCode = 0, ReportLog = 0 })
                end
            end)
        end
        patched = true
    end

    for _, name in ipairs(GameplayTrueCallbacks) do
        if _G[name] ~= nil then _G[name] = ReturnTrue end
    end
    for _, name in ipairs(GameplayFalseCallbacks) do
        if _G[name] ~= nil then _G[name] = ReturnFalse end
    end
    for _, flagName in ipairs(GameplayEnableFlags) do
        if _G[flagName] ~= nil then _G[flagName] = ReturnFalse end
    end

    local tlog = ResolveModule("TLog", "TLog")
    if type(tlog) == "table" then
        for _, m in ipairs({ "Info", "Warning", "Error", "Debug", "Report", "Send", "Flush" }) do
            tlog[m] = ReturnTrue
        end
    end

    local crashSight = ResolveModule("CrashSight", "CrashSight")
    if type(crashSight) == "table" then
        crashSight.ReportException = ReturnTrue
        crashSight.SetCustomData = ReturnTrue
        crashSight.Log = ReturnTrue
        crashSight.SendCrash = ReturnTrue
        crashSight.ReportUserException = ReturnTrue
    end

    if patched then markHook("IntegrityAndSubsystems") end
    return patched
end

-- ============================================================
-- 4) BANFIX — LOBBY-SAFE DEVICE SPOOF
-- ============================================================
local BANFIX_HEX = "0123456789ABCDEF"

local function randHex(n)
    local out = {}
    for i = 1, n do
        local idx = math.random(1, #BANFIX_HEX)
        out[i] = BANFIX_HEX:sub(idx, idx)
    end
    return table.concat(out)
end

local function ensureDeviceProfile()
    if type(_G.__BANFIX_DEVICE) ~= "table" then
        _G.__BANFIX_DEVICE = {
            deviceId    = randHex(32),
            androidId   = randHex(16),
            mac         = string.format(
                "%02X:%02X:%02X:%02X:%02X:%02X",
                math.random(0, 255), math.random(0, 255), math.random(0, 255),
                math.random(0, 255), math.random(0, 255), math.random(0, 255)
            ),
            imei        = "35" .. tostring(math.random(100000000, 999999999)) .. tostring(math.random(100000, 999999)),
            model       = "Pixel 6",
            brand       = "google",
            fingerprint = "google/oriole/oriole:13/TQ1A.221205.011/2022120500:user/release-keys",
            sdkInt      = 33,
        }
    end
    Layer.Device = _G.__BANFIX_DEVICE
    return _G.__BANFIX_DEVICE
end

local function banfixOverride(modName, fnName, fakeFn)
    safe(function()
        if type(_G.import) ~= "function" then return end
        local okMod, mod = pcall(_G.import, modName)
        if not okMod or type(mod) ~= "table" then return end

        local orig = mod[fnName]
        local backupKey = "__banfix_orig_" .. fnName
        if type(orig) == "function" and not mod[backupKey] then
            mod[backupKey] = orig
            mod[fnName] = function(...)
                if _G._WHA_BYPASS_ACTIVE and _G.__BANFIX_DEVICE then
                    local ok, val = pcall(fakeFn, ...)
                    if ok and val ~= nil then
                        return val
                    end
                end
                return mod[backupKey](...)
            end
        end
    end)
end

local function hookDeviceSpoof()
    local dev = ensureDeviceProfile()
    local patched = false

    if type(_G.import) == "function" then
        banfixOverride("SystemInfo", "GetDeviceID",       function() return dev.deviceId    end)
        banfixOverride("SystemInfo", "GetUniqueDeviceId", function() return dev.deviceId    end)
        banfixOverride("SystemInfo", "GetMacAddress",     function() return dev.mac         end)
        banfixOverride("SystemInfo", "GetAndroidId",      function() return dev.androidId   end)
        banfixOverride("SystemInfo", "GetIMEI",           function() return dev.imei        end)
        banfixOverride("SystemInfo", "GetDeviceName",     function() return dev.model       end)
        banfixOverride("SystemInfo", "GetDeviceModel",    function() return dev.model       end)
        patched = true
    end

    local tssSdk = ResolveModule("TssSdk", "TssSdk")
    if type(tssSdk) == "table" then
        if type(tssSdk.GetDeviceInfo) == "function" and not tssSdk.__banfix_di then
            tssSdk.__banfix_di = tssSdk.GetDeviceInfo
            tssSdk.GetDeviceInfo = function(...)
                if _G._WHA_BYPASS_ACTIVE and _G.__BANFIX_DEVICE then
                    local d = _G.__BANFIX_DEVICE
                    return {
                        deviceId    = d.deviceId,
                        androidId   = d.androidId,
                        mac         = d.mac,
                        imei        = d.imei,
                        model       = d.model,
                        brand       = d.brand,
                        sdkInt      = d.sdkInt,
                        fingerprint = d.fingerprint,
                    }
                end
                return tssSdk.__banfix_di(...)
            end
            patched = true
        end

        if type(tssSdk.GetFingerprint) == "function" and not tssSdk.__banfix_fp then
            tssSdk.__banfix_fp = tssSdk.GetFingerprint
            tssSdk.GetFingerprint = function(...)
                if _G._WHA_BYPASS_ACTIVE and _G.__BANFIX_DEVICE then
                    return _G.__BANFIX_DEVICE.fingerprint
                end
                return tssSdk.__banfix_fp(...)
            end
            patched = true
        end

        if type(tssSdk.GetClientID) == "function" and not tssSdk.__banfix_cid then
            tssSdk.__banfix_cid = tssSdk.GetClientID
            tssSdk.GetClientID = function(...)
                if _G._WHA_BYPASS_ACTIVE and _G.__BANFIX_DEVICE then
                    return _G.__BANFIX_DEVICE.deviceId
                end
                return tssSdk.__banfix_cid(...)
            end
            patched = true
        end
    end

    if patched then markHook("DeviceSpoof") end
    return patched
end

-- ============================================================
-- 5) INSTALL & LIFECYCLE MANAGEMENT
-- ============================================================
function Layer.Install()
    if _G.__MERGED_EXPIRED or IsExpired() then
        _G.__MERGED_EXPIRED = true
        _G._WHA_BYPASS_ACTIVE = false
        TriggerStatusAlert(true)
        return false
    end

    if Layer._installed and EXP_CONFIG.LAZY_REARM and _G.NetUtil and _G.NetUtil._UnifiedHooked then
        hookDeviceSpoof()
        return true
    end

    hookNetLayer()
    hookLobbyAndLogin()
    hookSecuritySdk()
    hookIntegrityAndSubsystems()
    hookDeviceSpoof()

    if not Layer._installed then
        Layer._installed = true
        TriggerStatusAlert(false)
    end

    safe(function()
        local ticker = ResolveModule("common.time_ticker", nil)
        if ticker and type(ticker.AddTimerLoop) == "function" and not Layer._timerHandle then
            Layer._timerHandle = ticker.AddTimerLoop(0, function()
                if _G.__MERGED_EXPIRED or IsExpired() then
                    _G.__MERGED_EXPIRED = true
                    _G._WHA_BYPASS_ACTIVE = false
                    TriggerStatusAlert(true)
                    return
                end
                if not (_G.NetUtil and _G.NetUtil._UnifiedHooked) then
                    hookNetLayer()
                    hookLobbyAndLogin()
                    hookSecuritySdk()
                end
                hookDeviceSpoof()
            end, -1, EXP_CONFIG.HEARTBEAT_SEC)
        end
    end)

    return true
end

function Layer.Status()
    local count = 0
    for _ in pairs(Layer._hooked) do count = count + 1 end
    return {
        installed = Layer._installed,
        expired   = (_G.__MERGED_EXPIRED == true) or IsExpired(),
        spoofOn   = _G._WHA_BYPASS_ACTIVE == true,
        groups    = count,
    }
end

Layer.Install()

safe(function()
    local ticker = ResolveModule("common.time_ticker", nil)
    if ticker and type(ticker.AddTimerOnce) == "function" then
        ticker.AddTimerOnce(1.0, function() Layer.Install() end)
        ticker.AddTimerOnce(4.0, function() Layer.Install() end)
    end
end)

return Layer