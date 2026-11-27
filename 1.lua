-- ============================================================
-- BAN FIX — LOBBY-SAFE DEVICE SPOOF
-- ============================================================
_G._WHA_BYPASS_ACTIVE = true
_G._MOD_EXPIRED = false
_G._MOD_REMAINING_SECONDS = math.huge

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
    pcall(function()
        if type(import) ~= "function" then return end
        local okMod, mod = pcall(import, modName)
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

_banfix_override("SystemInfo", "GetDeviceID",       function() return _G.__BANFIX_DEVICE.deviceId    end)
_banfix_override("SystemInfo", "GetUniqueDeviceId", function() return _G.__BANFIX_DEVICE.deviceId    end)
_banfix_override("SystemInfo", "GetMacAddress",     function() return _G.__BANFIX_DEVICE.mac         end)
_banfix_override("SystemInfo", "GetAndroidId",      function() return _G.__BANFIX_DEVICE.androidId   end)
_banfix_override("SystemInfo", "GetIMEI",           function() return _G.__BANFIX_DEVICE.imei        end)
_banfix_override("SystemInfo", "GetDeviceName",     function() return _G.__BANFIX_DEVICE.model       end)
_banfix_override("SystemInfo", "GetDeviceModel",    function() return _G.__BANFIX_DEVICE.model       end)

-- TssSdk hooks (hanya jika TssSdk berupa table dan method berupa function)
pcall(function()
    local Tss = _G.TssSdk
    if type(Tss) == "table" then
        if type(Tss.GetDeviceInfo) == "function" and not Tss.__banfix_di then
            Tss.__banfix_di = Tss.GetDeviceInfo
            Tss.GetDeviceInfo = function(...)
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
                return Tss.__banfix_di(...)
            end
        end

        if type(Tss.GetFingerprint) == "function" and not Tss.__banfix_fp then
            Tss.__banfix_fp = Tss.GetFingerprint
            Tss.GetFingerprint = function(...)
                if _G._WHA_BYPASS_ACTIVE and _G.__BANFIX_DEVICE then
                    return _G.__BANFIX_DEVICE.fingerprint
                end
                return Tss.__banfix_fp(...)
            end
        end

        if type(Tss.GetClientID) == "function" and not Tss.__banfix_cid then
            Tss.__banfix_cid = Tss.GetClientID
            Tss.GetClientID = function(...)
                if _G._WHA_BYPASS_ACTIVE and _G.__BANFIX_DEVICE then
                    return _G.__BANFIX_DEVICE.deviceId
                end
                return Tss.__banfix_cid(...)
            end
        end
    end
end)

print("[BANFIX] Lobby-safe spoof loaded")
