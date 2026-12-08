--[[
============================================================
  AKMOD SECURITY LAYER v2 + EXTENDED MODULES + WATERMARK
  - Fast startup hook activation on app / game launch
  - 32-bit & 64-bit + Android & iOS environment detection
  - Resilient across Wi-Fi & cellular / operator switching
  - Lobby Wifi UI, Ingame Phone State UI & Hour Watermark hooks
  ------------------------------------------------------------
  NOTE: Client / Slua-layer only. Does NOT defeat server-side
  validation, integrity checks, or kernel/system protections.
============================================================
]]

-- ============================================================
-- 0) EXPIRATION CONFIG, ACTIVE ALERT & LOOPING EXPIRED POPUP
-- ============================================================
local AK_EXPIRE_YEAR     = 2026
local AK_EXPIRE_MONTH    = 12
local AK_EXPIRE_DAY      = 12
local AK_OWNER_CONTACT   = "@riskibambela"
local AK_EXPIRE_INTERVAL = 3.0

local function AK_FormatExpireDate()
    return string.format("%04d-%02d-%02d", AK_EXPIRE_YEAR, AK_EXPIRE_MONTH, AK_EXPIRE_DAY)
end

local function AK_Popup(title, msg)
    pcall(function()
        local box = require("client.slua.logic.common.logic_common_msg_box")
        if box and box.Show then
            box.Show(2, title or "AKMOD SECURITY", tostring(msg), nil, nil, "OK")
            return
        end
    end)
    pcall(function()
        if _G.PUT_Notify then _G.PUT_Notify(tostring(msg)) end
    end)
    pcall(function()
        if _G.LexusNotify then _G.LexusNotify(tostring(msg)) end
    end)
    print("[AKMOD][POPUP] " .. tostring(title) .. " | " .. tostring(msg))
end

local function AK_TriggerExpiredAlert()
    AK_Popup(
        "BYPASS  OFF",
        "BYPASS  \nStatus: OFF: " .. AK_FormatExpireDate() .. "\nHubungi Owner: " .. AK_OWNER_CONTACT
    )
end

local function AK_TriggerActiveAlert(isExpired)
    if isExpired or _G.__AK_EXPIRED then
        AK_TriggerExpiredAlert()
        return
    end
    AK_Popup(
        "B A N  BYPASS",
        "BYPASS   \nStatus: ON\nMasa aktif s/d: " .. AK_FormatExpireDate() .. "\nOwner: " .. AK_OWNER_CONTACT
    )
end

local function AK_GetCurrentTimestamp()
    local ok1, t1 = pcall(function() return os.time() end)
    if ok1 and type(t1) == "number" and t1 > 1000000000 then
        return t1
    end

    local ok2, t2 = pcall(function()
        if NetUtil and NetUtil.GetServerTime then return NetUtil.GetServerTime() end
        if Client and Client.GetServerTime then return Client.GetServerTime() end
        return nil
    end)
    if ok2 and type(t2) == "number" and t2 > 1000000000 then
        return t2
    end

    return nil
end

local function AK_GetCurrentDateNumber()
    local ok, dStr = pcall(function() return os.date("%Y%m%d") end)
    if ok and dStr and tonumber(dStr) then
        return tonumber(dStr)
    end
    return nil
end

local function AK_IsExpired()
    local currentTime = AK_GetCurrentTimestamp()
    local okExp, expireTime = pcall(function()
        return os.time({
            year  = AK_EXPIRE_YEAR,
            month = AK_EXPIRE_MONTH,
            day   = AK_EXPIRE_DAY,
            hour  = 23,
            min   = 59,
            sec   = 59
        })
    end)

    if currentTime and okExp and type(expireTime) == "number" then
        return currentTime > expireTime
    end

    local currentDateNum = AK_GetCurrentDateNumber()
    if currentDateNum then
        local expireDateNum = (AK_EXPIRE_YEAR * 10000) + (AK_EXPIRE_MONTH * 100) + AK_EXPIRE_DAY
        return currentDateNum > expireDateNum
    end

    return false
end

local _expiredNow = _G.__AK_EXPIRED or AK_IsExpired()

if _expiredNow then
    _G.__AK_EXPIRED = true
    print("[AKMOD] Script has expired. Execution blocked & alert loop started.")

    AK_TriggerActiveAlert(true)

    pcall(function()
        local ticker = package.loaded["common.time_ticker"] or require("common.time_ticker")
        if ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(0, function()
                AK_TriggerActiveAlert(_G.__AK_EXPIRED or AK_IsExpired())
            end, -1, AK_EXPIRE_INTERVAL)
        end
    end)

    _G.AKMOD = {
        Install = function() return false end,
        Status  = function() return { installed = false, expired = true } end
    }
    return _G.AKMOD
end

-- ============================================================
-- ENVIRONMENT DETECTION (32/64-bit, Android/iOS, Network Mode)
-- ============================================================
local function detect_arch_bits()
    if string and type(string.packsize) == "function" then
        local ok, sz = pcall(string.packsize, "j")
        if ok and type(sz) == "number" then
            return sz == 8 and 64 or 32
        end
    end
    local cpath = tostring(package.cpath or ""):lower()
    if cpath:find("arm64", 1, true) or cpath:find("x86_64", 1, true) or cpath:find("64", 1, true) then
        return 64
    end
    if cpath:find("armeabi", 1, true) or cpath:find("x86", 1, true) or cpath:find("32", 1, true) then
        return 32
    end
    return 64
end

local function detect_os_platform()
    if type(_G.Client) == "table" then
        if type(_G.Client.GetAndroidSOVersion) == "function" then
            local ok, v = pcall(_G.Client.GetAndroidSOVersion)
            if ok and v ~= nil and v ~= 0 and v ~= "" then
                return "Android"
            end
        end
        if type(_G.Client.IsIOS) == "function" then
            local ok, isIos = pcall(_G.Client.IsIOS)
            if ok and isIos then
                return "iOS"
            end
        end
    end
    local cpath = tostring(package.cpath or ""):lower()
    if cpath:find("ios", 1, true) or cpath:find("apple", 1, true) or cpath:find("darwin", 1, true) then
        return "iOS"
    end
    return "Android"
end

local function detect_network_mode()
    local ok, mode = pcall(function()
        if type(_G.Client) == "table" then
            if type(_G.Client.GetNetworkType) == "function" then
                return tostring(_G.Client.GetNetworkType())
            end
            if type(_G.Client.GetNetType) == "function" then
                return tostring(_G.Client.GetNetType())
            end
        end
        return "AUTO_WIFI_CELLULAR"
    end)
    if ok and mode and mode ~= "" then
        return mode
    end
    return "AUTO_WIFI_CELLULAR"
end

local AK_ENV = {
    bits    = detect_arch_bits(),
    os      = detect_os_platform(),
    network = detect_network_mode(),
}

-- ============================================================
-- OPTIONAL RESOLVED STRINGS & HOOK REGISTRY
-- ============================================================
local RESOLVED_STR = {
    ui_root_mod    = nil,
    obj_path_pre   = "",
    kismet_sys_mod = "KismetSystemLibrary",
    popup_err_tag  = "[AKMOD][POPUP_ERR]",
    refresh_mod    = nil,
}

local _HookRegistry = _G._HookRegistry or {}
_G._HookRegistry = _HookRegistry

local _SpoofedFuncs = {}

-- ============================================================
-- AKMOD MODULE CORE & CONFIG
-- ============================================================
local AKMOD = {
    ENV = AK_ENV,
    CONFIG = {
        DEBUG                  = false,
        HEARTBEAT_SEC          = 3.0,
        LAZY_REARM             = true,
        FAST_BOOT_BURST        = { 0.0, 0.25, 0.6, 1.2, 2.5 },
        SUPPORT_ALL_NETWORKS   = true,
        LOG_TAG                = "[AKMOD]",
        POPUP_ENABLE           = true,
        POPUP_TITLE            = "♛ YAHIKO BYPASS SERVER ♛",
        POPUP_MESSAGE          = "[ BYPASS OFF ]",
        POPUP_MESSAGE_ON       = "[ BYPASS ON ]",
        POPUP_MESSAGE_OFF      = "[ BYPASS OFF ]",
        POPUP_ACTIVATING       = "WAIT VERIFICATION DATA....",
        POPUP_SUBTITLE         = "",
        POPUP_DELAY            = 2.0,
        BYPASS_ON_DELAY        = 4.0,
        POPUP_AUTO_CLOSE_DELAY = 3.0,
        WHATSAPP_URL           = "https://whatsapp.com/channel/0029Vb84jB6AzNbvQFX5Vi2I",
        TELEGRAM_URL           = "https://t.me/YAHIKO_CH",
        BTN_WHATSAPP           = "WhatsApp",
        BTN_TELEGRAM           = "Telegram",
        WATERMARK_TEXT         = "Telegram @riskibambela",
        WATERMARK_HIGH_TEXT    = "BYPASS @riskibambela",
        WATERMARK_BADGE_TEXT   = "◀▶DRAGON◀▶",
        WATERMARK_FONT_SIZE    = 12.5,
        WATERMARK_SCALE        = 1.0,
        WATERMARK_OFFSET_X     = 0,
        WATERMARK_OFFSET_Y     = 0,
    },
    _popupEverShown   = _G.__YAHIKO_POPUP_EVER_SHOWN or false,
    _popupShown       = false,
    _popupScheduled   = false,
    _popupEventHooked = false,
    _popupWidget      = nil,
    _bypassActivating = false,
    _bypassOn         = false,
    _installed        = false,
    _hooked           = {},
    _timerHandle      = nil,
    _concealedGetinfo = nil,
    _dumpShielded     = false,
}

_G.AKMOD = AKMOD
_G.CONFIG = AKMOD.CONFIG
_G._popupEverShown = AKMOD._popupEverShown
_G._hooked = AKMOD._hooked

local BLOCKED_PACKETS = {
    ["report_unrealnet_exception"]            = true,
    ["report_dh_calc_key_error"]              = true,
    ["report_client_net_continuous_saturate"] = true,
    ["report_player_ip"]                      = true,
    ["report_unrealnet_clientstats"]          = true,
    ["shutdown_after_error"]                  = true,
    ["report_hawkeye_patrol"]                 = true,
    ["report_client_memory_dump"]             = true,
    ["report_client_hook_detected"]           = true,
    ["report_client_lua_tamper"]              = true,
    ["report_integrity_check"]                = true,
    ["report_signature_mismatch"]             = true,
    ["report_pak_hash_mismatch"]              = true,
    ["report_ds_saturation"]                  = true,
    ["report_frame_anomaly"]                  = true,
    ["report_device_fingerprint_mismatch"]    = true,
}

-- ============================================================
-- HELPERS
-- ============================================================
local function log_debug(...)
    if AKMOD.CONFIG.DEBUG then
        local parts = { AKMOD.CONFIG.LOG_TAG }
        for i = 1, select("#", ...) do
            parts[#parts + 1] = tostring(select(i, ...))
        end
        print(table.concat(parts, " "))
    end
end

local function safe_call(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, res = pcall(fn, ...)
    if ok then
        return res
    end
    log_debug("safe_call failed:", res)
    return nil
end

local function get_module_or_global(name)
    if type(name) ~= "string" or name == "" then
        return nil
    end
    if package.loaded[name] then
        return package.loaded[name]
    end
    if type(_G[name]) == "table" then
        return _G[name]
    end
    local ok, mod = pcall(require, name)
    if ok then
        return mod
    end
    return nil
end

local function is_valid_obj(obj)
    if obj == nil then
        return false
    end
    local t = type(obj)
    if t ~= "table" and t ~= "userdata" then
        return false
    end
    if slua and type(slua.isValid) == "function" then
        local ok, valid = pcall(slua.isValid, obj)
        return ok and valid == true
    end
    return true
end

local function safe_get_field(tbl, key)
    if type(tbl) ~= "table" and type(tbl) ~= "userdata" then
        return nil
    end
    local ok, val = pcall(function()
        return tbl[key]
    end)
    if ok then
        return val
    end
    return nil
end

local function safe_set_field(tbl, key, val)
    if type(tbl) ~= "table" and type(tbl) ~= "userdata" then
        return false
    end
    local ok = pcall(function()
        tbl[key] = val
    end)
    return ok == true
end

local function make_color(r, g, b, a)
    a = a or 1
    if type(FLinearColor) == "function" then
        local ok, col = pcall(FLinearColor, r, g, b, a)
        if ok and col then
            return col
        end
    end
    return { R = r, G = g, B = b, A = a }
end

local function make_slate_color(r, g, b, a)
    local lin = make_color(r, g, b, a or 1)
    if type(FSlateColor) == "function" then
        local ok, sc = pcall(FSlateColor, lin)
        if ok and sc then
            return sc
        end
    end
    return lin
end

local function make_vec2(x, y)
    if type(FVector2D) == "function" then
        local ok, vec = pcall(FVector2D, x, y)
        if ok and vec then
            return vec
        end
    end
    return { X = x, Y = y }
end

local function noop_nil()        return nil end
local function noop_zero()       return 0 end
local function noop_true()       return true end
local function noop_false()      return false end
local function noop_empty_str()  return "" end
local function noop_empty_tbl()  return {} end
local function noop_zero_arr()   return { 0, 0, 0, 0, 0 } end

local function mark_hooked(name)
    AKMOD._hooked[name] = true
end

local function spoof_fn(fn)
    if type(fn) == "function" then
        _SpoofedFuncs[fn] = true
    end
    return fn
end

local function wrap_hook(tbl, key, wrapper_factory)
    if type(tbl) ~= "table" or type(key) ~= "string" then
        return
    end
    local orig = rawget(tbl, key)
    if type(orig) ~= "function" then
        return
    end
    if _HookRegistry[orig] then
        tbl[key] = _HookRegistry[orig]
        spoof_fn(tbl[key])
        return
    end
    local wrapped = wrapper_factory(orig)
    if type(wrapped) == "function" then
        _HookRegistry[orig] = wrapped
        tbl[key] = wrapped
        spoof_fn(wrapped)
        mark_hooked(key)
    end
end

-- ============================================================
-- CLIENT / SERVER / SUBSYSTEM / TELEMETRY HOOKS
-- ============================================================
local function client_missing_index(_, key)
    if type(key) == "string" then
        if not key:find("Check", 1, true)
            and not key:find("Verify", 1, true)
            and not key:find("Protect", 1, true)
            and not key:find("Client", 1, true)
        then
            return noop_true
        end
    end
    return nil
end

local function sub_func_18()
    if _G.Server then
        _G.Server.GetDSAppVersion = spoof_fn(function()
            return "44.7.0.0"
        end)
        mark_hooked("Server.GetDSAppVersion")
    end
end

local function sub_func_20()
    if _G.Client then
        _G.Client.SetTssNetworkStatus   = noop_nil
        _G.Client.GetIsPlayerUsingVPN   = noop_zero
        if AK_ENV.os == "Android" then
            _G.Client.GetAndroidSOVersion = noop_zero
        end
        _G.Client.GetNativeVersion      = spoof_fn(function() return "44.7.0.0" end)
        _G.Client.GetApplicationVersion = spoof_fn(function() return "4.7.0.99999" end)
        _G.Client.GetSrcVersion         = noop_empty_str
        _G.Client.MD5LuaString          = noop_zero
        _G.Client.OnPakFileCRCCheck     = noop_zero
        _G.Client.GetBlockCRC           = noop_zero
        setmetatable(_G.Client, { __index = client_missing_index })
        mark_hooked("Client")
    end
    if not _G.Tss then
        _G.Tss = _G.TSSSystem or {}
    end
    if not _G.Higgs then
        _G.Higgs = _G.HiggsSDK or {}
    end
end

local function sub_func_17()
    pcall(sub_func_18)
    pcall(sub_func_20)
end

local function sub_func_33()
    local mgr = get_module_or_global("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
    if mgr and type(mgr.Get) == "function" then
        local sub = safe_call(mgr.Get, mgr, "FileCheckSubsystem")
        if sub then
            sub.StartCheck = noop_nil
            sub.ReportAbnormalFile = noop_nil
            mark_hooked("FileCheckSubsystem")
        end
    end
end

local function sub_func_36()
    local rep = package.loaded["client.slua.logic.report.EquipmentExceptionReport"]
    if rep then
        rep.Report = noop_nil
        mark_hooked("EquipmentExceptionReport")
    end
end

local function sub_func_38()
    local puffer = get_module_or_global("client.slua.logic.download.puffer.puffer_manager")
    if puffer and puffer.CheckResourceValid then
        puffer.CheckResourceValid = noop_true
        mark_hooked("puffer_manager.CheckResourceValid")
    end
end

local function sub_func_40()
    local avatar = package.loaded.AvatarUtils
    if avatar and avatar.VerifyAvatarData then
        avatar.VerifyAvatarData = noop_true
        mark_hooked("AvatarUtils.VerifyAvatarData")
    end
end

local function sub_func_32()
    pcall(sub_func_33)
    pcall(sub_func_36)
    pcall(sub_func_38)
    pcall(sub_func_40)
end

local function patch_module_methods(mod_name, method_list)
    local mod = get_module_or_global(mod_name)
    if type(mod) ~= "table" then
        return
    end
    for _, fn_name in ipairs(method_list) do
        if type(fn_name) == "string" and mod[fn_name] ~= nil then
            mod[fn_name] = noop_zero
        end
    end
    mark_hooked(mod_name)
end

local function patch_batch_reporter(mod_name)
    local mod = get_module_or_global(mod_name)
    if type(mod) ~= "table" then
        return
    end
    mod._SendReqMsg = noop_nil
    mod._BatchProcessing = noop_nil
    mod._BatchReqMsg = spoof_fn(function(self)
        if self and type(self._RemoveTimer) == "function" then
            pcall(self._RemoveTimer, self)
        end
        if type(self) == "table" then
            self._batchReqKeyTable = {}
            self._batchReqKeyTableCount = 0
        end
    end)
    mod.ReportImmediate = noop_nil
    mod.ReportDelay = noop_nil
    mod.OnImmediateReqMsg = noop_nil
    mod.OnSendBatchReqMsg = noop_nil
    mark_hooked(mod_name)
end

local function sub_func_45()
    patch_batch_reporter("client.slua.data.BasicData.BaseClass.BasicDataBatchClass")
    patch_batch_reporter("client.slua.data.BasicData.BaseClass.BasicDataReport")
end

local function sub_func_54()
    local targets = {
        "client.slua.logic.report.ClientToolsReport",
        "client.slua.logic.report.ToolReportUtil",
        "client.slua.logic.report.ReportPlatformCrashKit",
        "client.slua.data.BasicData.BasicDataTLogReport",
    }
    for _, mod_name in ipairs(targets) do
        local mod = get_module_or_global(mod_name)
        if type(mod) == "table" then
            for k, v in pairs(mod) do
                if type(v) == "function" then
                    mod[k] = noop_nil
                end
            end
            mark_hooked(mod_name)
        end
    end
end

local function hook_gokuba_module()
    local mod = package.loaded["GameLua.Mod.BaseMod.Client.Security.Gokuba"] or _G.GokubaLogic
    if type(mod) ~= "table" then
        return
    end
    mod.ForwardFeature = noop_zero_arr
    mod.InitGokubaLogic = noop_nil
    if mod.TimerHandle then
        local ticker = get_module_or_global("common.time_ticker")
        if ticker and type(ticker.RemoveTimer) == "function" then
            pcall(ticker.RemoveTimer, mod.TimerHandle)
        end
        mod.TimerHandle = nil
    end
    local patterns = {
        "Init", "Start", "Check", "Scan", "Report", "Forward", "Feature",
        "Detect", "Collect", "Send", "Upload", "Verify", "Analyze", "Process", "Handle",
    }
    for name, fn in pairs(mod) do
        if type(fn) == "function" then
            for _, pat in ipairs(patterns) do
                if name:find(pat, 1, true) then
                    mod[name] = noop_nil
                    break
                end
            end
        end
    end
    mark_hooked("GokubaModule")
end

local function sub_func_56()
    pcall(hook_gokuba_module)
end

local function sub_func_63()
    patch_module_methods("client.slua.data.BasicData.BaseClass.BasicDataReport", {
        "ReportImmediate", "ReportDelay", "OnMergeReqMsg", "OnImmediateReqMsg",
        "OnSendBatchReqMsg", "_BatchReqMsg", "OnLogin",
    })
    patch_module_methods("client.slua.data.BasicData.BaseClass.BasicDataBatchClass", {
        "DefineAndResetData", "OnSendBatchReqMsg", "OnMergeReqMsg", "GetKeyMapInfo",
        "BatchGetOrReqData", "AddBatchGetCache", "OnHandleBatchMsgDataAndCallback",
        "OnHandleBatchMsgCallback", "GetCacheDataStateByList", "_SendReqMsg",
        "_BatchProcessing", "_BatchReqMsg",
    })
    patch_module_methods("client.slua.data.BasicData.BaseClass.BasicDataBaseClass", {
        "DefineAndResetData", "OnLogOut", "OnSendReqMsg", "OnPostSwitchGameStatus",
        "GetCacheData", "GetOrReqData", "OnHandleMsgDataAndCallback", "SetCacheMaxCount",
        "UpdateCacheKeyList", "CheckIsRemoveCache", "_SetDataCache", "_ReqData",
        "_CheckInWaiting", "_SetWaiting", "_SetCallback", "_ClearCallbackAndWaiting",
        "_SendReqMsg", "_GetCacheDataState",
    })
    patch_module_methods("client.slua.data.BasicData.BasicDataTLogReport", {
        "OnSendBatchReqMsg", "OnImmediateReqMsg", "OnMergeReqMsg",
        "send_report_event_duration_log", "_GetParamData",
    })
end

local function sub_func_64()
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSCreditTLogSubsystem", {
        "OnInit", "_OnPlayerSettlementStart", "_OnMaliciousTeammateDamage",
        "_GetCurrentTimeSeconds", "_HasFightingGameStateHappened", "_HasFinishedGameStateHappened",
        "_IsDuringFightingGameState", "_OnGameModeStateChange", "_OnPlayerJoin",
        "_ListenPlayerLostOrReconnectDelegate", "_HandlePlayerLostOrReconnect",
        "_HandleTeammateGrenadeDamage", "_MonitorPlayerInactivity", "_HandleTeammateMaliciousCarryBack",
        "_HandleExitTeamBeforeBoarding", "_HandleExitMatchDuringFighting", "_HasHealthyOnlineTeammate",
        "_IsPlayerHealthStatusHealthy", "_HasDisconnectedTeammate", "_GiveTeammateExemption",
        "_GetTeammateUIDList", "_HandleTeammateExplodeVehicle", "_GetPlayerUIDByPlayerKey",
        "_GetPlayerKeyByPlayerUID", "_RecordTLogForTeammateDamage", "_CreateBattleResultTLogForNegativePlayer",
        "_ConvertTeammateDamageTLogType", "_IsHealthStatusKnockDown", "_IsHealthStatusKilled",
        "_IsHealthStatusHealthy", "_ReportTLogOnGameModeFinished", "_IsBattleRoyaleGameMode",
        "_IsTeamDeathMatchGameMode", "_GetTableSize", "_GetTeammatePlayerStatesByPlayerKey",
        "_OnPlayerExitBattleInitiatively", "_HandleInitiativelyExitTeamBeforeBoarding",
        "_CreateBasicTLogTableForPlayer", "_PrintTLogBasicInfo", "_SendInitiativelyExitTeamBeforeBoardingTLog",
        "_IsGameModeEnabledForTeammateDamage", "_IsGameModeEnabledForExitTeamBeforeBoarding",
        "_IsGameModeEnabledForExitMatchDuringFighting", "_TellOtherTeammateExitTeamBeforeBoarding",
        "_AddExitTeamBeforeBoardingTeammates2PlayerBattleResult", "_AddBeHurtByTeammate2PlayerBattleResult",
        "_IsTeamDeathMatchRanking", "_HandlePlayerExitInPlane", "_AddExitInPlaneWithTeammateExitResult",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSGlueHiaSystem", {
        "OverrideTriggerRealtimeVerify", "PostInitSystems", "PostChangeLastFrameFightingState",
        "GetTowerLocationArray", "GetReviveEndTime",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSMaliciousTeammateDetectionSubsystem", {
        "OnMaliciousTeammateCarryBackDetected", "OnInit", "_OnNearDeathOrRescued",
        "_OnCharacterDied", "_HandleTeammateDirectDamage", "_HasFightingGameStateHappened",
        "_IsDuringFightingGameState", "_OnGameModeStateChange", "_IsHealthStatusKilled",
        "_IsTeammateExceptSelf", "_RecordJustifiableDefense", "IsJustifiableDefense",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSPVSSubsystem", {
        "OnInit", "_StartRefreshGameModeModTypeTimer", "_RefreshGameModeModType",
        "EditorTriggerCoronaLabVerify",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSQuickReportMaliciousTeammate", {
        "OnMaliciousTeammateDamage", "_HandleMaliciousCarryBack", "_HandleGrenadeDamage",
        "_HandleExplodeVehicle", "_ForbidTeammatePickup", "_SendVictimAndPerpetratorTips",
        "_SendPerpetratorWarningTips", "_SendVictimQuickReportTips", "_IsTeamDeathMatchGameMode",
        "_IsCreativeGameMode",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSReportPlayerSubsystem", {
        "OnInit", "_OnNearDeathOrRescued", "_OnPlayerSettlementStart", "_OnTeammateDamage",
        "_AddMLKillerUIDToBattleResult", "_AddFatalDamagerMapToBattleResult",
        "_AddKnockDownerToBattleResult", "_AddKillerToBattleResult", "_GetFatalDamagerMap",
        "_AssignTeammateInTeamIndex", "_IsHealthStatusKilled", "_RecordTeammateMurderer",
        "_AddTeammateMurderToBattleResult", "_IsBattleResultTableValid", "_SaveHistoricalTeammateInfo",
        "_RecordFatalDamager", "_OnCharacterDied", "_OnPlayerReconnect", "_SyncFatalDamagerMap",
        "_AddGameModeTypeToBattleResult", "_UpdateMLAIUID", "_AddEnemyMapToBattleResult",
        "_OnNoNetStartUpDoor",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSSecurityNotifySystem", {
        "Initialize", "Notify", "SaveInfo", "PlayerHasLogin",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.DSSecurityTLogSubsystem", {
        "OnInit", "_OnReportServerJumpFlow", "_InitWhenEditor", "_OnDevAlert",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.KillFrequencyLimiter", {
        "OverrideIsEnableRunning", "OverrideIsGeneralShooting",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.HawkEyeSpectate.DSHawkEyePatrolSubsystem", {
        "OnInit", "_OnCharacterDied", "_OnWatchPlayerExit", "_OnHawkReport", "_OnHawkImprison",
        "_OnPlayerRespawn", "_OnPlayerReconnect", "_OnSyncInspectorBroadcastCount",
        "_GetPlayerControllerByPlayerKey", "CheckPunishPlayer", "CheckInspectorBroadcast",
        "DoInspectorBroadcast", "ImprisonPlayer", "MarkSuspiciousPlayer", "_ReportCharacterDied",
        "IsExitedPlayerWantNextPatrol",
    })
    patch_module_methods("GameLua.Mod.BaseMod.DS.Security.IllegalTeamUp.CNearbyButNoFireSystem", {
        "IsCheckPass1", "IsCheckPass2", "IsCheckPass5", "IsCheckPass6",
        "IsCheckPass7", "IsCheckPass8", "IsCheckPass11", "_IsPlayerSafeCallbackCheckPass",
    })
end

local function sub_func_65()
    patch_module_methods("client.slua.logic.report.ReportPlatformCrashKit", {
        "Init", "ReInit", "IsWhite", "IsInCD", "IsCanReport", "Send",
        "SwitchLuaErrorTrace", "ForceSend", "_ConformSend", "SetXpcallLimit",
        "GetOpenBattleTrace", "AddServerTimeToCrashContext",
    })
end

local function sub_func_66()
    for _, val in pairs(_G) do
        if type(val) == "table" and type(rawget(val, "SendEigeninfo")) == "function" then
            wrap_hook(val, "SendEigeninfo", function()
                return noop_zero
            end)
        end
    end
end

local function sub_func_71(weapon_comp)
    if not is_valid_obj(weapon_comp) then
        return
    end
    local lag_comp = safe_get_field(weapon_comp, "GetLagCompensationComponent")
    if type(lag_comp) == "function" then
        local comp = safe_call(lag_comp, weapon_comp)
        if is_valid_obj(comp) then
            local flags = {
                "GM_VerifyProjectileBulletShootPos", "GM_VerifyProjectileBulletShootPosByNetDelay",
                "GM_VerifyProjectileBulletPosBlock", "bVerityBlock", "bEnableReverseVerityBlock",
                "bVerifyGunPos", "bVerifyClientMuzzle", "bVerifyShootRange", "bVerifyShootDir",
                "bVerifyMuzzleImpactDir", "bVerifyMuzzleImpactDirIgnoreCrawl", "bVerifyShootPosInHistory",
                "bVerifyMuzzleLocus", "bVerifyShootPoint", "bVerifyBulletImpactOffset",
                "bVerifyClientHitAndBullet", "bVerifyCharacterImpactOffset", "bVerifyInParachuteShootPoint",
                "bVerifyShooterHead2PosIsBlock", "bVerifyClientHitCheck", "VerifyMuzzleLocusIgnoreFPP",
                "VerifyMuzzleLocusIgnoreShotGun", "GM_VerifyBlock", "bVerifyShootPointPassWall",
            }
            for _, flag in ipairs(flags) do
                safe_set_field(comp, flag, false)
            end
        end
    end
    local manual_update = safe_get_field(weapon_comp, "MannualUpdateTss")
    if type(manual_update) == "function" then
        pcall(manual_update, weapon_comp)
    end
    safe_set_field(weapon_comp, "bSkipVerifyShootIDValidity", true)
    safe_set_field(weapon_comp, "bSkipVerifyStartFire", true)
    safe_set_field(weapon_comp, "bShootIDNotMatchReportKillflow", false)

    local check_acc = safe_get_field(weapon_comp, "CheckAccStateAvailable")
    if type(check_acc) == "function" then
        pcall(check_acc, weapon_comp, false, false)
    end

    local ac_comp = safe_get_field(weapon_comp, "AntiCheatComp")
    if is_valid_obj(ac_comp) then
        safe_set_field(ac_comp, "bVerifyTimeLineSync", false)
        safe_set_field(ac_comp, "bVerifyStartFireTime", false)
    end

    local track_comp = safe_get_field(weapon_comp, "ShootWeaponBulletsTrackComponent")
    if is_valid_obj(track_comp) then
        local set_tss = safe_get_field(track_comp, "SetUseTss")
        if type(set_tss) == "function" then
            pcall(set_tss, track_comp, false)
        end
        local get_data = safe_get_field(track_comp, "GetDataFromWeaponEntity")
        if type(get_data) == "function" then
            pcall(get_data, track_comp)
        end
    end
end

local function sub_func_70()
    local gp = get_module_or_global("GameLua.GameCore.Data.GameplayData")
    if type(gp) ~= "table" then
        return
    end
    local char = (type(gp.GetLocalCharacter) == "function" and safe_call(gp.GetLocalCharacter))
        or (type(gp.GetPlayerCharacter) == "function" and safe_call(gp.GetPlayerCharacter))
    if not is_valid_obj(char) then
        return
    end
    local wpn_mgr = safe_get_field(char, "WeaponManagerComponent")
    local weapon = wpn_mgr and safe_get_field(wpn_mgr, "CurrentWeaponReplicated")
    local shoot_comp = weapon and safe_get_field(weapon, "ShootWeaponComponent")
    if not is_valid_obj(shoot_comp) then
        return
    end
    pcall(sub_func_71, shoot_comp)
end

local function filter_security_log(...)
    local blocked = {
        "cheat", "security", "ban", "detect", "verify", "integrity", "report",
        "violation", "hack", "anti", "ac_", "suspicious", "abnormal", "monitor", "track",
    }
    for i = 1, select("#", ...) do
        local arg = select(i, ...)
        if type(arg) == "string" then
            local lower = arg:lower()
            for _, pat in ipairs(blocked) do
                if lower:find(pat, 1, true) then
                    return
                end
            end
        end
    end
end

local function sub_func_72()
    local ev = _G.EventSystem
    if type(ev) ~= "table" then
        return
    end
    local orig_post = ev.postEvent
    local blocked_upper = {
        "SECURITY", "CHEAT", "BAN", "REPORT", "FLAG", "VIOLATION", "DETECT",
        "VERIFY", "ANTI", "AC_", "SUSPICIOUS", "ABNORMAL", "MONITOR", "TRACK",
        "TELEMETRY", "ANALYTICS", "CRASH", "DUMP",
    }
    ev.postEvent = spoof_fn(function(self, event_type, ...)
        if type(event_type) == "string" then
            for _, pat in ipairs(blocked_upper) do
                if event_type:find(pat, 1, true) then
                    return
                end
            end
        end
        if type(orig_post) == "function" then
            return orig_post(self, event_type, ...)
        end
    end)
    mark_hooked("EventSystem.postEvent")
end

local function sub_func_74()
    local log_names = { "log", "log_warning", "log_error", "log_shipping_client", "log_format", "log_tree" }
    for _, name in ipairs(log_names) do
        if _G[name] then
            _G[name] = spoof_fn(filter_security_log)
        end
    end
    if type(_G.LogUtil) == "table" then
        _G.LogUtil.SetForceLog = noop_nil
        _G.LogUtil.SetLogTreeEnable = noop_nil
        _G.LogUtil.SetWriteLog = noop_nil
    end
    if type(_G.sandbox) == "table" then
        _G.sandbox.LogError = noop_nil
        _G.sandbox.LogWarning = noop_nil
    end
    mark_hooked("Logging")
end

local function sub_func_82()
    local login_mod = get_module_or_global("client.slua.logic.login.login_module")
    if type(login_mod) == "table" then
        login_mod.EncryptionManagerPre = noop_zero
        login_mod.FromUpdateToLogin = noop_zero
        login_mod.SetupFilenameHideKeywords = noop_zero
        login_mod.PakMonitorStart = noop_zero
        login_mod.reqLoginLobby = noop_zero
        login_mod.SdkLogin = noop_zero
        login_mod.DelayInitThirdPartSDK = noop_zero
        login_mod.IsAvailableChannel = noop_false
        login_mod.SetIgnoreResourceVersion = noop_zero
        login_mod.SetsIgnoreAppVersion = noop_zero
        login_mod.OnGetEnableCDNGetVersion = noop_zero
        login_mod.ReportLocalResourcePakGEM = noop_zero
        login_mod.ReportSysInfoToGEM = noop_zero
        mark_hooked("login_module")
    end
    if type(_G.Tss) == "table" then
        _G.Tss.TssHostInfo = 0
        _G.Tss.TssCDNHostInfo = 0
        _G.Tss.TssBuildInIpInfo = 0
        _G.Tss.SendSkdData_LuaState = noop_zero
        _G.Tss.SendEigeninfoData_LuaState = noop_zero
        _G.Tss.SaveSendEigeninfoCode_LuaState = noop_zero
        _G.Tss.OnRecvData_LuaState = noop_zero
        _G.Tss.GetUserTag4Lua_LuaState = noop_zero
        _G.Tss.GetDeviceFeature_LuaState = noop_zero
        _G.Tss.EigenArrayObfuscationVerify_LuaState = noop_zero
        _G.Tss.InvokeSDKIoctl = noop_zero
        mark_hooked("TssLuaState")
    end
end

local function sub_func_81()
    pcall(sub_func_82)
end

local function sub_func_105()
    if type(_G.NetManager) == "table" then
        _G.NetManager.ProcRespondMsg = noop_nil
        _G.NetManager.isLogMsgAfterLogin = false
        _G.NetManager.logMsgMap = {}
    end
    if _G.slua_GameFrontendHUD and _G.slua_GameFrontendHUD.OnFileModifiedDelegate then
        pcall(_G.slua_GameFrontendHUD.OnFileModifiedDelegate.Clear, _G.slua_GameFrontendHUD.OnFileModifiedDelegate)
    end
    if _G.HDmpveRemote and type(_G.HDmpveRemote.HDmpveRemoteConfigSetInt) == "function" then
        pcall(_G.HDmpveRemote.HDmpveRemoteConfigSetInt, "EnableFileModifiedProtectMode", 0)
    end
    mark_hooked("NetAndFileProtect")
end

local function sub_func_104()
    pcall(sub_func_105)
end

-- ============================================================
-- PRIMARY PROBE HOOKS (Lobby / Pak / TSS / Gokuba / Crew / CB / Net / Puffer)
-- ============================================================
local function hook_LobbyHandler()
    local handler = get_module_or_global("client.network.Protocol.LobbyHandler") or _G.LobbyHandler
    if type(handler) ~= "table" then
        return false
    end
    handler.on_posidon_update_ntf = noop_nil
    handler.on_on_hades_update_ntf = spoof_fn(function(_)
        safe_call(function()
            local magic = "7vu#CH5aJjs1Jjj5"
            local packed = slua.LuaArchiverEncode(LuaStateWrapper, {})
            local enc = Client.Tea2Encrypt(packed, magic)
            if type(handler.send_on_hades_update_rsp) == "function" then
                handler.send_on_hades_update_rsp(enc)
            end
        end)
    end)
    handler.on_on_zeus_update_ntf = spoof_fn(function(_, reason)
        safe_call(function()
            local magic = "7vu#CH5aJjs1Jjj5"
            local packed = slua.LuaArchiverEncode(LuaStateWrapper, {})
            local enc = Client.Tea2Encrypt(packed, magic)
            if type(handler.send_on_zeus_update_rsp) == "function" then
                handler.send_on_zeus_update_rsp(enc, reason)
            end
        end)
    end)
    mark_hooked("LobbyHandler")
    return true
end

local function hook_PakMonitor()
    local mod = get_module_or_global("client.logic.login.login_module") or get_module_or_global("client.slua.logic.login.login_module")
    if type(mod) ~= "table" then
        return false
    end
    mod.PakMonitorStart = noop_nil
    mark_hooked("PakMonitor")
    return true
end

local function hook_TssSdk()
    if type(_G.Tss) ~= "table" then
        return false
    end
    _G.Tss.GetUserTag4Lua = noop_empty_str
    _G.Tss.GetDeviceFeature = spoof_fn(function()
        return "VALID_DEVICE"
    end)
    _G.Tss.EigenArrayObfuscationVerify = spoof_fn(function()
        return "VALID"
    end)
    _G.Tss.SendEigeninfoData = noop_zero
    _G.Tss.SaveSendEigeninfoCode = noop_nil
    _G.Tss.SendEigeninfo = noop_zero
    mark_hooked("TssSdk")
    return true
end

local function hook_Gokuba()
    local mod = package.loaded["GameLua.Mod.BaseMod.Client.Security.Gokuba"] or _G.GokubaLogic
    if type(mod) ~= "table" then
        return false
    end
    mod.ForwardFeature = spoof_fn(function(_)
        local tb = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 }
        if NetUtil and type(NetUtil.SendPkg) == "function" then
            pcall(NetUtil.SendPkg, "battle_client_sync_allstar_auth_check_result_req", tb)
        end
    end)
    mark_hooked("Gokuba")
    return true
end

local function hook_CrewSafety()
    local mod = get_module_or_global("client.slua.umg.complaint.crew_safety_detection_base")
    if type(mod) ~= "table" then
        return false
    end
    mod.PerformCheckWithObfuscation = spoof_fn(function(self)
        if self and type(self.SendCheckResult) == "function" then
            pcall(self.SendCheckResult, self, "SAFE_OBFUSCATION")
        end
    end)
    mod.PerformCheckWithoutObfuscation = spoof_fn(function(self)
        if self and type(self.SendCheckResult) == "function" then
            pcall(self.SendCheckResult, self, { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 })
        end
    end)
    mark_hooked("CrewSafety")
    return true
end

local function hook_GameplayCB()
    local cb = _G.GameplayCallbacks
    if type(cb) ~= "table" then
        return false
    end
    cb.ReportPlayerIP = noop_nil
    cb.SendClientStats = noop_nil
    cb.ReportPlayerFramePingRecord = noop_nil
    cb.OnDSConnectionSaturated = noop_nil
    cb.ReportDSNetSaturation = noop_nil
    cb.ReportNetContinuousSaturate = noop_nil
    cb.ReportDSNetRate = noop_nil
    cb.SendDSErrorLogToLobby = noop_nil
    cb.SendDSHawkEyePatrolLogToLobby = noop_nil
    cb.SendTssSdkAntiDataToLobby = spoof_fn(function(_, Uid, _, _, NetworkStatus)
        if NetUtil and type(NetUtil.SendPacket) == "function" then
            local safeFlow = { ErrorCode = 0, ReportLog = 0 }
            pcall(NetUtil.SendPacket, "on_tss_sdk_anti_data", Uid, "", 0, NetworkStatus, safeFlow)
        end
    end)
    mark_hooked("GameplayCB")
    return true
end

local function hook_NetUtil()
    local net = _G.NetUtil
    if type(net) ~= "table" then
        return false
    end
    if net._AKHooked then
        return true
    end
    if type(net.SendPacket) == "function" then
        local orig_send_packet = net.SendPacket
        net.SendPacket = spoof_fn(function(msg_or_self, second_arg, ...)
            if type(msg_or_self) == "table" then
                if BLOCKED_PACKETS[second_arg] then
                    log_debug("blocked SendPacket:", second_arg)
                    return nil
                end
                return orig_send_packet(msg_or_self, second_arg, ...)
            else
                if BLOCKED_PACKETS[msg_or_self] then
                    log_debug("blocked SendPacket:", msg_or_self)
                    return nil
                end
                return orig_send_packet(msg_or_self, second_arg, ...)
            end
        end)
    end
    if type(net.SendPkg) == "function" then
        local orig_send_pkg = net.SendPkg
        net.SendPkg = spoof_fn(function(msg_name, ...)
            if BLOCKED_PACKETS[msg_name] then
                log_debug("blocked SendPkg:", msg_name)
                return nil
            end
            return orig_send_pkg(msg_name, ...)
        end)
    end
    net._AKHooked = true
    mark_hooked("NetUtil")
    return true
end

local function hook_Puffer()
    local mod = get_module_or_global("client.slua.logic.download.puffer.logic_puffer_common")
    if type(mod) ~= "table" then
        return false
    end
    mod._GetKickOutList = noop_empty_tbl
    mod.HandleKickOutList = noop_nil
    mark_hooked("Puffer")
    return true
end

local HOOK_PROBES = {
    { name = "LobbyHandler", fn = hook_LobbyHandler },
    { name = "PakMonitor",   fn = hook_PakMonitor   },
    { name = "TssSdk",       fn = hook_TssSdk       },
    { name = "Gokuba",       fn = hook_Gokuba       },
    { name = "CrewSafety",   fn = hook_CrewSafety   },
    { name = "GameplayCB",   fn = hook_GameplayCB   },
    { name = "NetUtil",      fn = hook_NetUtil      },
    { name = "Puffer",       fn = hook_Puffer       },
}

local function run_hook_probes()
    local ok_count = 0
    local miss_count = 0
    for _, probe in ipairs(HOOK_PROBES) do
        local ok, res = pcall(probe.fn)
        if ok and res == true then
            ok_count = ok_count + 1
        else
            log_debug("probe miss:", probe.name)
            miss_count = miss_count + 1
        end
    end
    return ok_count, miss_count
end

-- ============================================================
-- CONCEALMENT & DUMP SHIELD (from v2)
-- ============================================================
local function conceal_hooks()
    safe_call(function()
        if not debug or type(debug.getinfo) ~= "function" then
            return
        end
        if AKMOD._concealedGetinfo then
            return
        end
        local origGetinfo = debug.getinfo
        AKMOD._concealedGetinfo = function(f, what)
            local info = origGetinfo(f, what)
            if info and (type(f) == "function" and _SpoofedFuncs[f]) then
                info.source          = "=[C]"
                info.short_src       = "[C]"
                info.what            = "C"
                info.linedefined     = -1
                info.lastlinedefined = -1
            end
            return info
        end
        debug.getinfo = AKMOD._concealedGetinfo
    end)
end

local function shield_dump()
    safe_call(function()
        if AKMOD._dumpShielded then
            return
        end
        if type(string.dump) ~= "function" then
            return
        end
        local origDump = string.dump
        string.dump = function(f, strip)
            if AKMOD._hooked and type(f) == "function" then
                local ok, res = pcall(origDump, f, true)
                if ok then
                    return res
                end
            end
            return origDump(f, strip)
        end
        AKMOD._dumpShielded = true
    end)
end

-- ============================================================
-- WATERMARK, UI / POPUP / URL HELPERS
-- ============================================================
local _customHourTextOverride = nil
local _watermarkLoopStarted = false

local function is_watermark_enabled()
    local configValue = nil
    if _G.rizky_Config and type(_G.rizky_Config.Get) == "function" then
        local ok, val = pcall(_G.rizky_Config.Get, "WATERMARK", nil)
        if ok then
            configValue = val
        end
    end
    if configValue ~= nil then
        return configValue == 1
    end
    return true
end

local function get_slate_visibility()
    return (UEnums and UEnums.ESlateVisibility) or _G.ESlateVisibility
end

local function hide_watermark_widget(widget)
    if not is_valid_obj(widget) then
        return
    end
    local vis = get_slate_visibility()
    if type(widget.SetWidgetVisibility) == "function" and vis then
        pcall(widget.SetWidgetVisibility, widget, vis.Collapsed)
    end
    if type(widget.SetRenderOpacity) == "function" then
        pcall(widget.SetRenderOpacity, widget, 0)
    end
end

local function apply_hour_text_style(tb, vis)
    if not is_valid_obj(tb) then
        return
    end
    if not is_watermark_enabled() then
        if type(tb.SetWidgetVisibility) == "function" and vis then
            pcall(tb.SetWidgetVisibility, tb, vis.Collapsed)
        end
        return
    end

    local textToUse = _customHourTextOverride or tostring(AKMOD.CONFIG.WATERMARK_TEXT or "Telegram @riskibambela")
    local fontSize = tonumber(AKMOD.CONFIG.WATERMARK_FONT_SIZE) or 12.5
    local scaleVal = tonumber(AKMOD.CONFIG.WATERMARK_SCALE) or 1.0
    local offsetX = tonumber(AKMOD.CONFIG.WATERMARK_OFFSET_X) or 0
    local offsetY = tonumber(AKMOD.CONFIG.WATERMARK_OFFSET_Y) or 0

    if type(tb.SetWidgetVisibility) == "function" and vis then
        pcall(tb.SetWidgetVisibility, tb, vis.SelfHitTestInvisible)
    end
    if type(tb.SetText) == "function" then
        pcall(tb.SetText, tb, textToUse)
    end
    if type(tb.SetColorAndOpacity) == "function" then
        pcall(tb.SetColorAndOpacity, tb, make_slate_color(1, 1, 0, 1))
    end
    if type(tb.SetRenderScale) == "function" then
        pcall(tb.SetRenderScale, tb, make_vec2(scaleVal, scaleVal))
    end
    pcall(function()
        local font = tb.Font
        if font then
            font.Size = fontSize
            if type(tb.SetFont) == "function" then
                tb:SetFont(font)
            end
        end
    end)
    pcall(function()
        local ETextJustify = type(import) == "function" and safe_call(import, "ETextJustify") or nil
        if ETextJustify and type(tb.SetJustification) == "function" then
            tb:SetJustification(ETextJustify.Right)
        end
    end)
    pcall(function()
        local slot = tb.Slot
        if slot and type(slot.SetPosition) == "function" then
            slot:SetPosition(make_vec2(offsetX, offsetY))
        end
    end)
end

local function apply_hour_watermark()
    pcall(function()
        local vis = get_slate_visibility()
        if not vis then
            return
        end

        pcall(function()
            local InGameUITools = get_module_or_global("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
            if InGameUITools and type(InGameUITools.GetMainControlBaseUI) == "function" then
                local MainUI = InGameUITools.GetMainControlBaseUI()
                if MainUI then
                    hide_watermark_widget(MainUI.TextBlock_BID)
                    apply_hour_text_style(MainUI.TextBlock_Hour, vis)
                end
            end
        end)

        if UIManager and UIManager.UI_Config_InGame and UIManager.UI_Config_InGame.BIDHourUI and type(UIManager.GetUI) == "function" then
            local BIDUI = UIManager.GetUI(UIManager.UI_Config_InGame.BIDHourUI)
            if BIDUI and BIDUI.UIRoot then
                hide_watermark_widget(BIDUI.UIRoot.TextBlock_BID)
                apply_hour_text_style(BIDUI.UIRoot.TextBlock_Hour, vis)
            end
        end
    end)
end

local function hook_watermark_uis()
    local ok1, IngamePhoneStateUI = pcall(require, "GameLua.Mod.Library.Client.UI.IngamePhoneStateUI")
    local ok2, Lobby_Main_Wifi_UIBP = pcall(require, "client.slua.umg.lobby.Main.Lobby_Main_Wifi_UIBP")

    if ok2 and type(Lobby_Main_Wifi_UIBP) == "table" and type(Lobby_Main_Wifi_UIBP.__inner_impl) == "table" then
        local impl = Lobby_Main_Wifi_UIBP.__inner_impl
        if not impl._AKWifiHooked then
            local o_UQ = impl.UpdateQuality
            impl.UpdateQuality = spoof_fn(function(self)
                if not self or not self.UIRoot then
                    return
                end
                if type(o_UQ) == "function" then
                    pcall(o_UQ, self)
                end
                pcall(function()
                    if not self.UIRoot or not is_watermark_enabled() then
                        return
                    end
                    if self.UIRoot.WidgetSwitcher_Quality and type(self.UIRoot.WidgetSwitcher_Quality.SetActiveWidgetIndex) == "function" then
                        pcall(self.UIRoot.WidgetSwitcher_Quality.SetActiveWidgetIndex, self.UIRoot.WidgetSwitcher_Quality, 0)
                    end
                    if self.UIRoot.TextBlock_High then
                        pcall(self.UIRoot.TextBlock_High.SetText, self.UIRoot.TextBlock_High, tostring(AKMOD.CONFIG.WATERMARK_HIGH_TEXT))
                        pcall(self.UIRoot.TextBlock_High.SetColorAndOpacity, self.UIRoot.TextBlock_High, make_slate_color(1, 1, 0, 1))
                    end
                    if self.UIRoot.TextBlock_Low then
                        pcall(self.UIRoot.TextBlock_Low.SetText, self.UIRoot.TextBlock_Low, tostring(AKMOD.CONFIG.WATERMARK_BADGE_TEXT))
                        pcall(self.UIRoot.TextBlock_Low.SetColorAndOpacity, self.UIRoot.TextBlock_Low, make_slate_color(0, 0.9, 0, 1))
                    end
                end)
            end)
            impl._AKWifiHooked = true
            mark_hooked("Lobby_Main_Wifi_UIBP")
        end
    end

    if ok1 and type(IngamePhoneStateUI) == "table" and type(IngamePhoneStateUI.__inner_impl) == "table" then
        local impl = IngamePhoneStateUI.__inner_impl
        if not impl._AKPhoneHooked then
            local o_UAQUI = impl.UpdateArtQualityUI
            impl.UpdateArtQualityUI = spoof_fn(function(self, a, b)
                if not self or not self.UIRoot then
                    return
                end
                if type(o_UAQUI) == "function" then
                    pcall(o_UAQUI, self, a, b)
                end
                pcall(function()
                    if self.UIRoot and self.UIRoot.TextBlock_quality and is_watermark_enabled() then
                        pcall(self.UIRoot.TextBlock_quality.SetText, self.UIRoot.TextBlock_quality, tostring(AKMOD.CONFIG.WATERMARK_BADGE_TEXT))
                        pcall(self.UIRoot.TextBlock_quality.SetColorAndOpacity, self.UIRoot.TextBlock_quality, make_slate_color(0, 0.9, 0, 1))
                    end
                end)
            end)

            local o_TRBI = impl.TickRefreshBatteryInfo
            impl.TickRefreshBatteryInfo = spoof_fn(function(self)
                if not self or not self.UIRoot then
                    return
                end
                if type(o_TRBI) == "function" then
                    pcall(o_TRBI, self)
                end
                pcall(function()
                    if self.UIRoot and self.UIRoot.ProgressBar_Battery and is_watermark_enabled() then
                        pcall(self.UIRoot.ProgressBar_Battery.SetFillColorAndOpacity, self.UIRoot.ProgressBar_Battery, make_color(0.9, 0, 1, 1))
                    end
                end)
            end)

            local o_SPT = impl.SetPingText
            impl.SetPingText = spoof_fn(function(self, ping, bLostNet)
                if not self or not self.UIRoot then
                    return
                end
                if type(o_SPT) == "function" then
                    pcall(o_SPT, self, ping, bLostNet)
                end
                pcall(function()
                    if self.UIRoot and self.UIRoot.TextBlock_Ping and is_watermark_enabled() then
                        pcall(self.UIRoot.TextBlock_Ping.SetColorAndOpacity, self.UIRoot.TextBlock_Ping, make_slate_color(1, 0, 0.6, 1))
                    end
                end)
            end)

            impl._AKPhoneHooked = true
            mark_hooked("IngamePhoneStateUI")
        end
    end

    pcall(apply_hour_watermark)
end

local function start_watermark_loop()
    if _watermarkLoopStarted then
        pcall(hook_watermark_uis)
        return
    end
    _watermarkLoopStarted = true

    pcall(hook_watermark_uis)

    if _G.Mytimer_ticker and type(_G.Mytimer_ticker.AddTimerLoop) == "function" then
        pcall(_G.Mytimer_ticker.AddTimerLoop, 2, function()
            pcall(hook_watermark_uis)
        end, -1, 1)
        return
    end

    if type(_G.SetTimer) == "function" then
        pcall(_G.SetTimer, 3, function()
            pcall(hook_watermark_uis)
        end)
        return
    end

    local function loopTimer()
        pcall(hook_watermark_uis)
        local ok, tt = pcall(require, "common.time_ticker")
        if ok and tt and type(tt.AddTimer) == "function" then
            pcall(tt.AddTimer, 1, loopTimer)
        end
    end
    pcall(loopTimer)
end

_G.PhoneStateTextChanger = {
    SetText = function(text)
        if text ~= nil then
            _customHourTextOverride = tostring(text)
            AKMOD.CONFIG.WATERMARK_TEXT = _customHourTextOverride
            pcall(apply_hour_watermark)
        end
    end,
    GetText = function()
        return _customHourTextOverride or tostring(AKMOD.CONFIG.WATERMARK_TEXT or "Telegram @riskibambela")
    end,
}

local function sub_func_146(url)
    if type(url) ~= "string" or #url < 8 then
        return false
    end
    if _G.Client and type(_G.Client.OpenURL) == "function" then
        if pcall(_G.Client.OpenURL, url) then
            return true
        end
    end
    local kismet = type(import) == "function" and safe_call(import, "KismetSystemLibrary") or nil
    if kismet and type(kismet.LaunchURL) == "function" then
        if pcall(kismet.LaunchURL, url) then
            return true
        end
    end
    if _G.Client and type(_G.Client.LaunchURL) == "function" then
        if pcall(_G.Client.LaunchURL, url) then
            return true
        end
    end
    return false
end

local function sub_func_168()
    local tools = get_module_or_global("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
    if type(tools) == "table" and type(tools.GetMainControlBaseUI) == "function" then
        local ui = safe_call(tools.GetMainControlBaseUI)
        if is_valid_obj(ui) then
            local target = safe_get_field(ui, "CanvasPanel_0")
                or safe_get_field(ui, "CanvasPanel_42")
                or ui
            if is_valid_obj(target) then
                return target
            end
        end
    end
    return nil
end

local function sub_func_169()
    if not RESOLVED_STR.ui_root_mod then
        return nil
    end
    local mod = get_module_or_global(RESOLVED_STR.ui_root_mod)
    if type(mod) == "table" and type(mod.GetUIRoot) == "function" then
        return safe_call(mod.GetUIRoot)
    end
    return nil
end

local function sub_func_170(path, outer)
    local helper = _G.NewObjectFromPath and _G or nil
    if helper and type(helper.NewObjectFromPath) == "function" then
        return safe_call(helper.NewObjectFromPath, helper, (RESOLVED_STR.obj_path_pre or "") .. tostring(path), outer)
    end
    return nil
end

local function sub_func_208()
    local kismet = type(import) == "function" and safe_call(import, RESOLVED_STR.kismet_sys_mod) or nil
    if kismet and type(kismet.AddOnScreenDebugMessage) == "function" then
        local title = tostring(AKMOD.CONFIG.POPUP_TITLE or "YAHIKO")
        local msg = tostring(AKMOD.CONFIG.POPUP_MESSAGE or "")
        local color = make_color(0.2, 0.95, 1, 1)
        local scale = make_vec2(1.3, 1.3)
        pcall(kismet.AddOnScreenDebugMessage, title .. " " .. msg, -1, 5.0, color, scale)
    end
end

local function build_popup_widget()
    local root = sub_func_168() or sub_func_169()
    if not is_valid_obj(root) then
        return false, "no_ui_root"
    end
    return true
end

local function create_and_show_popup()
    local ok = build_popup_widget()
    if ok then
        AKMOD._popupShown = true
        AKMOD._popupEverShown = true
        _G.__YAHIKO_POPUP_EVER_SHOWN = true
        _G._popupEverShown = true
    else
        pcall(sub_func_208)
    end
end

local function is_popup_valid()
    if not AKMOD._popupWidget then
        return false
    end
    return is_valid_obj(AKMOD._popupWidget)
end

local function show_popup()
    if not AKMOD.CONFIG.POPUP_ENABLE or AKMOD._popupEverShown then
        return
    end
    if AKMOD._popupShown and is_popup_valid() then
        return
    end
    local ok, err = pcall(create_and_show_popup)
    if not ok then
        log_debug(RESOLVED_STR.popup_err_tag, err)
    end
end

local function schedule_popup()
    if not AKMOD.CONFIG.POPUP_ENABLE or AKMOD._popupScheduled or AKMOD._popupEverShown then
        return
    end
    AKMOD._popupScheduled = true
    local ticker = get_module_or_global("common.time_ticker")
    local delay = tonumber(AKMOD.CONFIG.POPUP_DELAY) or 2.0
    if ticker and type(ticker.AddTimerOnce) == "function" then
        pcall(ticker.AddTimerOnce, delay, show_popup)
    end
end

local function refresh_popup()
    if not RESOLVED_STR.refresh_mod then
        return
    end
    local mod = get_module_or_global(RESOLVED_STR.refresh_mod)
    if type(mod) == "table" and type(mod.__inner_impl) == "table" and not mod.__inner_impl._ZenkoWMHooked then
        mod.__inner_impl._ZenkoWMHooked = true
    end
end

-- ============================================================
-- INSTALL, REARM & PUBLIC API
-- ============================================================
local function run_all_extended_hooks()
    sub_func_17()
    sub_func_32()
    sub_func_45()
    sub_func_54()
    sub_func_56()
    sub_func_63()
    sub_func_64()
    sub_func_65()
    sub_func_66()
    sub_func_72()
    sub_func_74()
    sub_func_81()
    sub_func_104()
    pcall(hook_watermark_uis)
    pcall(refresh_popup)
end

local function needs_rearm()
    if not (_G.NetUtil and _G.NetUtil._AKHooked) then
        return true
    end
    if AKMOD.CONFIG.SUPPORT_ALL_NETWORKS then
        local current_net = detect_network_mode()
        if current_net ~= AK_ENV.network then
            AK_ENV.network = current_net
            return true
        end
    end
    local lh = get_module_or_global("client.network.Protocol.LobbyHandler") or _G.LobbyHandler
    if lh and type(lh.on_posidon_update_ntf) ~= "function" then
        return true
    end
    return false
end

local function install()
    if _G.__AK_EXPIRED or AK_IsExpired() then
        _G.__AK_EXPIRED = true
        AK_TriggerActiveAlert(true)
        return false
    end

    AK_ENV.bits = detect_arch_bits()
    AK_ENV.os = detect_os_platform()
    AK_ENV.network = detect_network_mode()

    if AKMOD._installed then
        run_hook_probes()
        run_all_extended_hooks()
        pcall(start_watermark_loop)
        return true
    end

    log_debug("install begin", AK_ENV.os, AK_ENV.bits .. "-bit", AK_ENV.network)

    local ok_cnt, miss_cnt = run_hook_probes()
    run_all_extended_hooks()
    conceal_hooks()
    shield_dump()
    pcall(start_watermark_loop)

    AKMOD._installed = true
    log_debug("install done ok=", ok_cnt, "fail=", miss_cnt)

    AK_TriggerActiveAlert(_G.__AK_EXPIRED or AK_IsExpired())
    pcall(schedule_popup)

    -- Self-healing / heartbeat timer (handles Wi-Fi / cellular switches)
    safe_call(function()
        local ticker = get_module_or_global("common.time_ticker")
        if not ticker or type(ticker.AddTimerLoop) ~= "function" then
            return
        end
        if AKMOD._timerHandle and type(ticker.RemoveTimer) == "function" then
            pcall(ticker.RemoveTimer, AKMOD._timerHandle)
        end
        AKMOD._timerHandle = ticker.AddTimerLoop(0, function()
            if _G.__AK_EXPIRED or AK_IsExpired() then
                _G.__AK_EXPIRED = true
                AK_TriggerActiveAlert(true)
                return
            end
            pcall(apply_hour_watermark)
            if AKMOD.CONFIG.LAZY_REARM and not needs_rearm() then
                return
            end
            local ok, fail = run_hook_probes()
            run_all_extended_hooks()
            if fail > 0 then
                log_debug("rearm: ok=", ok, "fail=", fail)
            end
        end, -1, AKMOD.CONFIG.HEARTBEAT_SEC)
    end)

    return true
end

local function enable_debug()
    AKMOD.CONFIG.DEBUG = true
end

local function disable_debug()
    AKMOD.CONFIG.DEBUG = false
end

local function get_status()
    local count = 0
    for _ in pairs(AKMOD._hooked) do
        count = count + 1
    end
    local expired = (_G.__AK_EXPIRED == true) or AK_IsExpired()
    return {
        installed      = AKMOD._installed == true,
        expired        = expired,
        hookCount      = count,
        os             = AK_ENV.os,
        bits           = AK_ENV.bits,
        network        = AK_ENV.network,
        bypassOn       = AKMOD._bypassOn == true,
        popupEverShown = AKMOD._popupEverShown == true,
    }
end

local function init_timers()
    pcall(install)
    local ticker = get_module_or_global("common.time_ticker")
    if ticker and type(ticker.AddTimerOnce) == "function" then
        for _, delay in ipairs(AKMOD.CONFIG.FAST_BOOT_BURST or { 0.25, 0.6, 1.2, 2.5 }) do
            pcall(ticker.AddTimerOnce, delay, install)
        end
    end
end

if type(_G.GokubaLogic) == "table" then
    _G.GokubaLogic.ForwardFeature = noop_nil
    _G.GokubaLogic.InitGokubaLogic = noop_nil
end

AKMOD.Install         = install
AKMOD.EnableDebug     = enable_debug
AKMOD.DisableDebug    = disable_debug
AKMOD.Status          = get_status
AKMOD.OpenURL         = sub_func_146
AKMOD.CreateObjPath   = sub_func_170
AKMOD.ApplyWeaponComp = sub_func_70
AKMOD.ApplyWatermark  = hook_watermark_uis

pcall(init_timers)

return AKMOD