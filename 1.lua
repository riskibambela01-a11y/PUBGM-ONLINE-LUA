local AK_EXPIRE_YEAR      = 2026
local AK_EXPIRE_MONTH     = 11
local AK_EXPIRE_DAY       = 30
local AK_OWNER_CONTACT    = "@riskibambela"
local AK_EXPIRE_INTERVAL  = 3.0 -- Interval muncul notifikasi expired berulang (detik)

local function AK_SafeRequire(modName)
    if type(modName) ~= "string" then return nil end
    if package and package.loaded and package.loaded[modName] then
        return package.loaded[modName]
    end
    if type(require) == "function" then
        local ok, mod = pcall(require, modName)
        if ok then return mod end
    end
    return nil
end

local function AK_FormatExpireDate()
    return string.format("%04d-%02d-%02d", AK_EXPIRE_YEAR, AK_EXPIRE_MONTH, AK_EXPIRE_DAY)
end

local function AK_Popup(title, msg)
    pcall(function()
        local box = AK_SafeRequire("client.slua.logic.common.logic_common_msg_box")
        if box and type(box.Show) == "function" then
            box.Show(2, title or "AKMOD SECURITY", tostring(msg), nil, nil, "OK")
            return
        end
    end)
    pcall(function()
        if type(_G.PUT_Notify) == "function" then _G.PUT_Notify(tostring(msg)) end
    end)
    pcall(function()
        if type(_G.LexusNotify) == "function" then _G.LexusNotify(tostring(msg)) end
    end)
    pcall(function()
        print("[AKMOD][POPUP] " .. tostring(title) .. " | " .. tostring(msg))
    end)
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
    local ok1, t1 = pcall(function()
        return type(os) == "table" and type(os.time) == "function" and os.time() or nil
    end)
    if ok1 and type(t1) == "number" and t1 > 1000000000 then
        return t1
    end

    local ok2, t2 = pcall(function()
        local net = _G.NetUtil
        if net and type(net.GetServerTime) == "function" then return net.GetServerTime() end
        if _G.Client and type(_G.Client.GetServerTime) == "function" then return _G.Client.GetServerTime() end
        return nil
    end)
    if ok2 and type(t2) == "number" and t2 > 1000000000 then
        return t2
    end

    return nil
end

local function AK_GetCurrentDateNumber()
    local ok, dStr = pcall(function()
        return type(os) == "table" and type(os.date) == "function" and os.date("%Y%m%d") or nil
    end)
    if ok and dStr and tonumber(dStr) then
        return tonumber(dStr)
    end
    return nil
end

local function AK_IsExpired()
    local currentTime = AK_GetCurrentTimestamp()
    local okExp, expireTime = pcall(function()
        if type(os) ~= "table" or type(os.time) ~= "function" then return nil end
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

    return true
end

local function AK_DisableBypassFlags()
    _G._WHA_BYPASS_ACTIVE = false
    _G._MOD_EXPIRED = true
    _G._MOD_REMAINING_SECONDS = 0
end

local function AK_StartExpiredLoop()
    AK_DisableBypassFlags()
    if _G.__AK_EXPIRED_LOOP_STARTED then return end
    _G.__AK_EXPIRED_LOOP_STARTED = true

    AK_TriggerActiveAlert(true)

    pcall(function()
        local ticker = AK_SafeRequire("common.time_ticker")
        if ticker and type(ticker.AddTimerLoop) == "function" then
            ticker.AddTimerLoop(0, function()
                AK_DisableBypassFlags()
                AK_TriggerActiveAlert(_G.__AK_EXPIRED or AK_IsExpired())
            end, -1, AK_EXPIRE_INTERVAL)
        end
    end)
end

local _expiredNow = (_G.__AK_EXPIRED == true) or AK_IsExpired()

if _expiredNow then
    _G.__AK_EXPIRED = true
    AK_DisableBypassFlags()
    pcall(function()
        print("[AKMOD] Script has expired. Execution blocked & alert loop started.")
    end)

    AK_StartExpiredLoop()

    _G.AKMOD = {
        Install = function()
            AK_StartExpiredLoop()
            return false
        end,
        Status = function()
            return { installed = false, expired = true, hookCount = 0 }
        end
    }
    return _G.AKMOD
end

-- ============================================================
-- AKMOD MODULE CORE
-- ============================================================
_G._WHA_BYPASS_ACTIVE = true
_G._MOD_EXPIRED = false
_G._MOD_REMAINING_SECONDS = math.huge

local AK = {}
_G.AKMOD = AK

-- ============================================================
-- CONFIG
-- ============================================================
AK.CONFIG = {
    DEBUG          = false,
    HEARTBEAT_SEC  = 10.0,   -- re-arm interval
    LAZY_REARM     = true,   -- only rearm if hooks lost
    LOG_TAG        = "[AKMOD]",
}

local function log(...)
    if AK.CONFIG.DEBUG then
        local parts = { AK.CONFIG.LOG_TAG }
        for i = 1, select("#", ...) do
            parts[#parts + 1] = tostring(select(i, ...))
        end
        pcall(function()
            print(table.concat(parts, " "))
        end)
    end
end

local function safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, ret = pcall(fn, ...)
    if ok then return ret end
    log("safe() failed:", ret)
    return nil
end

local function getModule(name)
    if package and package.loaded and package.loaded[name] then
        return package.loaded[name]
    end
    if type(_G[name]) == "table" then
        return _G[name]
    end
    return nil
end

-- ============================================================
-- HOOK REGISTRY (prevents double-wrapping & tracks hooks)
-- ============================================================
AK._hooked = AK._hooked or {}
AK._hookedFuncs = AK._hookedFuncs or {}

local function registerHook(key, fn)
    if type(fn) == "function" then
        AK._hooked[key] = true
        AK._hookedFuncs[fn] = true
    end
end

-- ============================================================
-- BANFIX DEVICE SPOOF DATA
-- ============================================================
pcall(function()
    if type(math) == "table" and type(math.randomseed) == "function" then
        local seed = AK_GetCurrentTimestamp() or 123456789
        if type(os) == "table" and type(os.clock) == "function" then
            seed = seed + math.floor((os.clock() * 1000) % 100000)
        end
        math.randomseed(seed)
    end
end)

local _BANFIX_CHARS = "0123456789ABCDEF"
local function _banfix_randhex(n)
    local s = {}
    for i = 1, n do
        local k = math.random(1, #_BANFIX_CHARS)
        s[i] = _BANFIX_CHARS:sub(k, k)
    end
    return table.concat(s)
end

_G.__BANFIX_DEVICE = _G.__BANFIX_DEVICE or {
    deviceId    = _banfix_randhex(32),
    androidId   = _banfix_randhex(16),
    mac         = string.format("%02X:%02X:%02X:%02X:%02X:%02X",
        math.random(0, 255), math.random(0, 255), math.random(0, 255),
        math.random(0, 255), math.random(0, 255), math.random(0, 255)),
    imei        = "35" .. tostring(math.random(100000000, 999999999)) .. tostring(math.random(100000, 999999)),
    model       = "Pixel 6",
    brand       = "google",
    fingerprint = "google/oriole/oriole:13/TQ1A.221205.011/2022120500:user/release-keys",
    sdkInt      = 33,
}

local function _banfix_override(modName, fnName, fakeFn)
    local hookedFn = nil
    pcall(function()
        if type(import) ~= "function" then return end
        local okMod, mod = pcall(import, modName)
        if not okMod or type(mod) ~= "table" then return end

        local orig = mod[fnName]
        local backupKey = "__banfix_orig_" .. fnName
        if type(orig) == "function" and not mod[backupKey] then
            mod[backupKey] = orig
            local wrapper = function(...)
                if _G._WHA_BYPASS_ACTIVE and not _G.__AK_EXPIRED and _G.__BANFIX_DEVICE then
                    local ok, val = pcall(fakeFn, ...)
                    if ok and val ~= nil then
                        return val
                    end
                end
                return mod[backupKey](...)
            end
            mod[fnName] = wrapper
            hookedFn = wrapper
        elseif type(mod[fnName]) == "function" and mod[backupKey] then
            hookedFn = mod[fnName]
        end
    end)
    if hookedFn then
        registerHook("Banfix." .. tostring(modName) .. "." .. tostring(fnName), hookedFn)
    end
    return hookedFn ~= nil
end

-- ============================================================
-- 1) POSEIDON / HADES / ZEUS  (Lobby checks)
-- ============================================================
local function hookLobbySecurity()
    local LobbyHandler = getModule("client.network.Protocol.LobbyHandler") or _G.LobbyHandler
    if type(LobbyHandler) ~= "table" then return false end

    local posidonHook = function(_) end
    LobbyHandler.on_posidon_update_ntf = posidonHook
    registerHook("LobbyHandler.on_posidon_update_ntf", posidonHook)

    local hadesHook = function(_)
        safe(function()
            local magic = "7vu#CH5aJjs1Jjj5"
            if type(slua) == "table" and type(slua.LuaArchiverEncode) == "function"
                and type(Client) == "table" and type(Client.Tea2Encrypt) == "function"
                and type(LobbyHandler.send_on_hades_update_rsp) == "function" then
                local packed = slua.LuaArchiverEncode(LuaStateWrapper, {})
                local enc = Client.Tea2Encrypt(packed, magic)
                LobbyHandler.send_on_hades_update_rsp(enc)
            end
        end)
    end
    LobbyHandler.on_on_hades_update_ntf = hadesHook
    registerHook("LobbyHandler.on_on_hades_update_ntf", hadesHook)

    local zeusHook = function(_, reason)
        safe(function()
            local magic = "7vu#CH5aJjs1Jjj5"
            if type(slua) == "table" and type(slua.LuaArchiverEncode) == "function"
                and type(Client) == "table" and type(Client.Tea2Encrypt) == "function"
                and type(LobbyHandler.send_on_zeus_update_rsp) == "function" then
                local packed = slua.LuaArchiverEncode(LuaStateWrapper, {})
                local enc = Client.Tea2Encrypt(packed, magic)
                LobbyHandler.send_on_zeus_update_rsp(enc, reason)
            end
        end)
    end
    LobbyHandler.on_on_zeus_update_ntf = zeusHook
    registerHook("LobbyHandler.on_on_zeus_update_ntf", zeusHook)

    return true
end

-- ============================================================
-- 2) PAK MONITOR (blocks pak-file integrity scan)
-- ============================================================
local function hookPakMonitor()
    local login_module = getModule("client.logic.login.login_module") or _G.login_module
    if type(login_module) ~= "table" then return false end

    local pakHook = function(_) end
    login_module.PakMonitorStart = pakHook
    registerHook("login_module.PakMonitorStart", pakHook)
    return true
end

-- ============================================================
-- 3) TSS SDK (Tencent Security) + Gokuba + Crew Safety + Banfix TssSdk
-- ============================================================
local function hookTssSdk()
    if type(_G.Tss) ~= "table" then return false end

    local f1 = function() return "" end
    local f2 = function() return "VALID_DEVICE" end
    local f3 = function() return "VALID" end
    local f4 = function() return 0 end
    local f5 = function() end
    local f6 = function() return 0 end

    _G.Tss.GetUserTag4Lua              = f1
    _G.Tss.GetDeviceFeature            = f2
    _G.Tss.EigenArrayObfuscationVerify = f3
    _G.Tss.SendEigeninfoData           = f4
    _G.Tss.SaveSendEigeninfoCode       = f5
    _G.Tss.SendEigeninfo               = f6

    registerHook("Tss.GetUserTag4Lua", f1)
    registerHook("Tss.GetDeviceFeature", f2)
    registerHook("Tss.EigenArrayObfuscationVerify", f3)
    registerHook("Tss.SendEigeninfoData", f4)
    registerHook("Tss.SaveSendEigeninfoCode", f5)
    registerHook("Tss.SendEigeninfo", f6)
    return true
end

local function hookBanfixTssSdk()
    local Tss = _G.TssSdk
    if type(Tss) ~= "table" then return false end

    local hookedAny = false

    if type(Tss.GetDeviceInfo) == "function" then
        if not Tss.__banfix_di then
            Tss.__banfix_di = Tss.GetDeviceInfo
            Tss.GetDeviceInfo = function(...)
                if _G._WHA_BYPASS_ACTIVE and not _G.__AK_EXPIRED and _G.__BANFIX_DEVICE then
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
                return Tss.__banfix_di(...)
            end
        end
        registerHook("TssSdk.GetDeviceInfo", Tss.GetDeviceInfo)
        hookedAny = true
    end

    if type(Tss.GetFingerprint) == "function" then
        if not Tss.__banfix_fp then
            Tss.__banfix_fp = Tss.GetFingerprint
            Tss.GetFingerprint = function(...)
                if _G._WHA_BYPASS_ACTIVE and not _G.__AK_EXPIRED and _G.__BANFIX_DEVICE then
                    return _G.__BANFIX_DEVICE.fingerprint
                end
                return Tss.__banfix_fp(...)
            end
        end
        registerHook("TssSdk.GetFingerprint", Tss.GetFingerprint)
        hookedAny = true
    end

    if type(Tss.GetClientID) == "function" then
        if not Tss.__banfix_cid then
            Tss.__banfix_cid = Tss.GetClientID
            Tss.GetClientID = function(...)
                if _G._WHA_BYPASS_ACTIVE and not _G.__AK_EXPIRED and _G.__BANFIX_DEVICE then
                    return _G.__BANFIX_DEVICE.deviceId
                end
                return Tss.__banfix_cid(...)
            end
        end
        registerHook("TssSdk.GetClientID", Tss.GetClientID)
        hookedAny = true
    end

    return hookedAny
end

local function hookGokuba()
    local GokubaLogic = getModule("GameLua.Mod.BaseMod.Client.Security.Gokuba") or _G.GokubaLogic
    if type(GokubaLogic) ~= "table" then return false end

    local gokubaHook = function(_)
        local tb = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 }
        local net = _G.NetUtil
        if net and type(net.SendPkg) == "function" then
            safe(net.SendPkg, "battle_client_sync_allstar_auth_check_result_req", tb)
        end
    end
    GokubaLogic.ForwardFeature = gokubaHook
    registerHook("GokubaLogic.ForwardFeature", gokubaHook)
    return true
end

local function hookCrewSafety()
    local crew = getModule("client.slua.umg.complaint.crew_safety_detection_base") or _G.crew_safety_detection_base
    if type(crew) ~= "table" then return false end

    local obfHook = function(self)
        if self and type(self.SendCheckResult) == "function" then
            safe(function() self:SendCheckResult("SAFE_OBFUSCATION") end)
        end
    end
    local plainHook = function(self)
        if self and type(self.SendCheckResult) == "function" then
            safe(function() self:SendCheckResult({ [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 }) end)
        end
    end

    crew.PerformCheckWithObfuscation = obfHook
    crew.PerformCheckWithoutObfuscation = plainHook
    registerHook("crew.PerformCheckWithObfuscation", obfHook)
    registerHook("crew.PerformCheckWithoutObfuscation", plainHook)
    return true
end

-- ============================================================
-- 3B) SYSTEM INFO SPOOF (Banfix)
-- ============================================================
local function hookBanfixSystemInfo()
    local anyOk = false
    if _banfix_override("SystemInfo", "GetDeviceID",       function() return _G.__BANFIX_DEVICE.deviceId    end) then anyOk = true end
    if _banfix_override("SystemInfo", "GetUniqueDeviceId", function() return _G.__BANFIX_DEVICE.deviceId    end) then anyOk = true end
    if _banfix_override("SystemInfo", "GetMacAddress",     function() return _G.__BANFIX_DEVICE.mac         end) then anyOk = true end
    if _banfix_override("SystemInfo", "GetAndroidId",      function() return _G.__BANFIX_DEVICE.androidId   end) then anyOk = true end
    if _banfix_override("SystemInfo", "GetIMEI",           function() return _G.__BANFIX_DEVICE.imei        end) then anyOk = true end
    if _banfix_override("SystemInfo", "GetDeviceName",     function() return _G.__BANFIX_DEVICE.model       end) then anyOk = true end
    if _banfix_override("SystemInfo", "GetDeviceModel",    function() return _G.__BANFIX_DEVICE.model       end) then anyOk = true end
    return anyOk
end

-- ============================================================
-- 4) GAMEPLAY CALLBACKS (telemetry silencing)
-- ============================================================
local function hookGameplayCallbacks()
    local GC = _G.GameplayCallbacks
    if type(GC) ~= "table" then return false end

    local noop = function() end
    GC.ReportPlayerIP                = noop
    GC.SendClientStats               = noop
    GC.ReportPlayerFramePingRecord   = noop
    GC.OnDSConnectionSaturated       = noop
    GC.ReportDSNetSaturation         = noop
    GC.ReportNetContinuousSaturate   = noop
    GC.ReportDSNetRate               = noop
    GC.SendDSErrorLogToLobby         = noop
    GC.SendDSHawkEyePatrolLogToLobby = noop

    local antiHook = function(GameID, Uid, Data, DataLen, NetworkStatus)
        local net = _G.NetUtil
        if net and type(net.SendPacket) == "function" then
            local safeFlow = { ErrorCode = 0, ReportLog = 0 }
            safe(net.SendPacket, "on_tss_sdk_anti_data", Uid, "", 0, NetworkStatus, safeFlow)
        end
    end
    GC.SendTssSdkAntiDataToLobby = antiHook

    registerHook("GC.ReportPlayerIP", noop)
    registerHook("GC.SendTssSdkAntiDataToLobby", antiHook)
    return true
end

-- ============================================================
-- 5) NET PACKET BLACKLIST (extended)
-- ============================================================
local NET_BLACKLIST = {
    ["report_unrealnet_exception"]            = true,
    ["report_dh_calc_key_error"]              = true,
    ["report_client_net_continuous_saturate"] = true,
    ["report_player_ip"]                      = true,
    ["report_unrealnet_clientstats"]          = true,
    ["shutdown_after_error"]                  = true,
    -- extended additions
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

local function hookNetUtil()
    local net = _G.NetUtil
    if type(net) ~= "table" then return false end
    if net._AKHooked then return true end

    local orig_SendPacket = net.SendPacket
    local orig_SendPkg    = net.SendPkg

    if type(orig_SendPacket) == "function" then
        local sendPacketHook = function(msgName, ...)
            if NET_BLACKLIST[msgName] then
                log("blocked SendPacket:", msgName)
                return nil
            end
            return orig_SendPacket(msgName, ...)
        end
        net.SendPacket = sendPacketHook
        registerHook("NetUtil.SendPacket", sendPacketHook)
    end

    if type(orig_SendPkg) == "function" then
        local sendPkgHook = function(msgName, ...)
            if NET_BLACKLIST[msgName] then
                log("blocked SendPkg:", msgName)
                return nil
            end
            return orig_SendPkg(msgName, ...)
        end
        net.SendPkg = sendPkgHook
        registerHook("NetUtil.SendPkg", sendPkgHook)
    end

    net._AKHooked = true
    return true
end

-- ============================================================
-- 6) PUFFER KICK-OUT NEUTRALIZATION
-- ============================================================
local function hookPuffer()
    local pc = getModule("client.slua.logic.download.puffer.logic_puffer_common") or _G.logic_puffer_common
    if type(pc) ~= "table" then return false end

    local getKickHook = function() return {} end
    local handleKickHook = function(_) end

    pc._GetKickOutList = getKickHook
    pc.HandleKickOutList = handleKickHook
    registerHook("puffer._GetKickOutList", getKickHook)
    registerHook("puffer.HandleKickOutList", handleKickHook)
    return true
end

-- ============================================================
-- 7) HOOK-CONCEALMENT (hide from debug.getinfo)
-- ============================================================
local function concealHooks()
    safe(function()
        if type(debug) ~= "table" or type(debug.getinfo) ~= "function" then return end
        if AK._concealedGetinfo then return end

        local origGetinfo = debug.getinfo
        local wrapping = false

        AK._concealedGetinfo = function(f, what)
            if wrapping then
                return origGetinfo(f, what)
            end
            wrapping = true
            local ok, info = pcall(origGetinfo, f, what)
            wrapping = false
            if not ok or not info then return info end

            if type(f) == "function" and AK._hookedFuncs[f] then
                info.source          = "=[C]"
                info.short_src       = "[C]"
                info.what            = "C"
                info.linedefined     = -1
                info.lastlinedefined = -1
            end
            return info
        end

        debug.getinfo = AK._concealedGetinfo
    end)
end

-- ============================================================
-- 8) LEAK SHIELD (block string.dump of our hooks)
-- ============================================================
local function shieldDump()
    safe(function()
        if AK._dumpShielded then return end
        if type(string) ~= "table" or type(string.dump) ~= "function" then return end

        local origDump = string.dump
        string.dump = function(f, strip)
            if type(f) == "function" and AK._hookedFuncs[f] then
                local ok, res = pcall(origDump, f, true)
                if ok then return res end
            end
            return origDump(f, strip)
        end
        AK._dumpShielded = true
    end)
end

-- ============================================================
-- 9) INTEGRITY PROBE (diagnostic — logs missing systems)
-- ============================================================
local PROBES = {
    { name = "LobbyHandler",     fn = hookLobbySecurity     },
    { name = "PakMonitor",       fn = hookPakMonitor        },
    { name = "TssSdk",           fn = hookTssSdk            },
    { name = "BanfixTssSdk",     fn = hookBanfixTssSdk      },
    { name = "BanfixSystemInfo", fn = hookBanfixSystemInfo  },
    { name = "Gokuba",           fn = hookGokuba            },
    { name = "CrewSafety",       fn = hookCrewSafety        },
    { name = "GameplayCB",       fn = hookGameplayCallbacks },
    { name = "NetUtil",          fn = hookNetUtil           },
    { name = "Puffer",           fn = hookPuffer            },
}

local function runProbes()
    local okCount, failCount = 0, 0
    for _, p in ipairs(PROBES) do
        local ok = safe(p.fn) == true
        if ok then
            okCount = okCount + 1
        else
            failCount = failCount + 1
            log("probe miss:", p.name)
        end
    end
    return okCount, failCount
end

-- ============================================================
-- 10) REARM LOGIC (lazy — only if any hook lost)
-- ============================================================
local function needsRearm()
    if not (_G.NetUtil and _G.NetUtil._AKHooked) then return true end
    local LH = getModule("client.network.Protocol.LobbyHandler") or _G.LobbyHandler
    if LH and type(LH.on_posidon_update_ntf) == "function" then
        if not AK._hookedFuncs[LH.on_posidon_update_ntf] then
            return true
        end
    end
    return false
end

-- ============================================================
-- 11) MAIN INSTALL
-- ============================================================
function AK.Install()
    if _G.__AK_EXPIRED or AK_IsExpired() then
        _G.__AK_EXPIRED = true
        AK_StartExpiredLoop()
        return false
    end
    if AK._installed then return true end
    log("install begin")

    local okCount, failCount = runProbes()
    concealHooks()
    shieldDump()

    AK._installed = true
    log("install done ok=", okCount, "fail=", failCount)

    pcall(function()
        print("[BANFIX] Lobby-safe spoof loaded")
    end)

    AK_TriggerActiveAlert(_G.__AK_EXPIRED or AK_IsExpired())

    safe(function()
        local ticker = AK_SafeRequire("common.time_ticker")
        if not ticker or type(ticker.AddTimerLoop) ~= "function" then return end
        if AK._timerHandle and type(ticker.RemoveTimer) == "function" then
            pcall(function() ticker.RemoveTimer(AK._timerHandle) end)
        end
        AK._timerHandle = ticker.AddTimerLoop(0, function()
            if _G.__AK_EXPIRED or AK_IsExpired() then
                _G.__AK_EXPIRED = true
                AK_StartExpiredLoop()
                return
            end
            if AK.CONFIG.LAZY_REARM and not needsRearm() then return end
            local ok, fail = runProbes()
            if fail > 0 then log("rearm: ok=", ok, "fail=", fail) end
        end, -1, AK.CONFIG.HEARTBEAT_SEC)
    end)

    return true
end

-- ============================================================
-- 12) PUBLIC: manual control
-- ============================================================
function AK.EnableDebug()  AK.CONFIG.DEBUG = true  end
function AK.DisableDebug() AK.CONFIG.DEBUG = false end
function AK.Status()
    local ok = 0
    for _ in pairs(AK._hooked) do ok = ok + 1 end
    local expired = (_G.__AK_EXPIRED == true) or AK_IsExpired()
    return { installed = AK._installed, expired = expired, hookCount = ok }
end

-- ============================================================
-- BOOT
-- ============================================================
AK.Install()

pcall(function()
    local t = AK_SafeRequire("common.time_ticker")
    if t and type(t.AddTimerOnce) == "function" then
        t.AddTimerOnce(1.0, function()
            if not (_G.__AK_EXPIRED or AK_IsExpired()) then pcall(AK.Install) end
        end)
        t.AddTimerOnce(4.0, function()
            if not (_G.__AK_EXPIRED or AK_IsExpired()) then pcall(AK.Install) end
        end)
    end
end)

return AK