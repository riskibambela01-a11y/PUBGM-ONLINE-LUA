-- AKMOD / YAHIKO - Versi Lengkap (Bypass Stabil + Online/Loader + Watermark Anti-Kedap-Kedip + Expired & Notifikasi)

local AKMOD = _G.AKMOD or {}

local loader_opts = type(_G.AKMOD_LOADER_OPTS) == "table" and _G.AKMOD_LOADER_OPTS or {}

AKMOD.CONFIG = AKMOD.CONFIG or {}
local cfg = AKMOD.CONFIG

cfg.DEBUG = (loader_opts.DEBUG ~= nil) and (loader_opts.DEBUG == true) or (cfg.DEBUG == nil and true or cfg.DEBUG)
cfg.HEARTBEAT_SEC = tonumber(loader_opts.HEARTBEAT_SEC or cfg.HEARTBEAT_SEC or 10.0)
cfg.LAZY_REARM = (cfg.LAZY_REARM == nil) and true or cfg.LAZY_REARM
cfg.LOG_TAG = tostring(loader_opts.LOG_TAG or cfg.LOG_TAG or "[AKMOD]")
cfg.WATERMARK_TEXT = tostring(loader_opts.WATERMARK_TEXT or cfg.WATERMARK_TEXT or "BYPASS @riskibambela")
cfg.DRAGON_TAG = tostring(loader_opts.DRAGON_TAG or cfg.DRAGON_TAG or "◀▶DRAGON◀▶")
cfg.SAFE_STARTUP_DELAY = tonumber(loader_opts.SAFE_STARTUP_DELAY or cfg.SAFE_STARTUP_DELAY or 5.0)

-- Konfigurasi Expired & Notifikasi (YYYY, MM, DD)
cfg.AK_EXPIRE_YEAR = tonumber(loader_opts.AK_EXPIRE_YEAR or cfg.AK_EXPIRE_YEAR or 2026)
cfg.AK_EXPIRE_MONTH = tonumber(loader_opts.AK_EXPIRE_MONTH or cfg.AK_EXPIRE_MONTH or 12)
cfg.AK_EXPIRE_DAY = tonumber(loader_opts.AK_EXPIRE_DAY or cfg.AK_EXPIRE_DAY or 12)
cfg.AK_OWNER_CONTACT = tostring(loader_opts.AK_OWNER_CONTACT or cfg.AK_OWNER_CONTACT or "@riskibambela")
cfg.AK_EXPIRE_INTERVAL = tonumber(loader_opts.AK_EXPIRE_INTERVAL or cfg.AK_EXPIRE_INTERVAL or 3.0)

-- Konfigurasi Online (untuk endpoint config JSON/KEY=VALUE bila dipakai)
cfg.ONLINE_ENABLE = (loader_opts.ONLINE_ENABLE ~= nil) and (loader_opts.ONLINE_ENABLE == true) or (cfg.ONLINE_ENABLE == nil and true or cfg.ONLINE_ENABLE)
cfg.ONLINE_CONFIG_URL = tostring(loader_opts.ONLINE_CONFIG_URL or cfg.ONLINE_CONFIG_URL or "")
cfg.ONLINE_TIMEOUT_SEC = tonumber(loader_opts.ONLINE_TIMEOUT_SEC or cfg.ONLINE_TIMEOUT_SEC or 5)
cfg.ONLINE_SYNC_INTERVAL = tonumber(loader_opts.ONLINE_SYNC_INTERVAL or cfg.ONLINE_SYNC_INTERVAL or 30.0)

-- Validasi Build & Expiry tambahan (kosongkan jika tidak dipakai)
cfg.REQUIRED_BUILD = tostring(loader_opts.REQUIRED_BUILD or cfg.REQUIRED_BUILD or "")
cfg.EXPIRY_DATETIME = tostring(loader_opts.EXPIRY_DATETIME or cfg.EXPIRY_DATETIME or "")

-- Status & UI
cfg.AUTO_ENABLE_BYPASS = (cfg.AUTO_ENABLE_BYPASS == nil) and true or cfg.AUTO_ENABLE_BYPASS
cfg.BYPASS_ON_DELAY = tonumber(loader_opts.BYPASS_ON_DELAY or cfg.BYPASS_ON_DELAY or 2.0)
cfg.POPUP_ENABLE = (loader_opts.POPUP_ENABLE ~= nil) and (loader_opts.POPUP_ENABLE == true) or (cfg.POPUP_ENABLE == nil and true or cfg.POPUP_ENABLE)
cfg.POPUP_SHOW_DELAY = tonumber(loader_opts.POPUP_SHOW_DELAY or cfg.POPUP_SHOW_DELAY or 6.0)
cfg.POPUP_FALLBACK_ON_SCREEN = (cfg.POPUP_FALLBACK_ON_SCREEN == nil) and true or cfg.POPUP_FALLBACK_ON_SCREEN
cfg.POPUP_TITLE = tostring(loader_opts.POPUP_TITLE or cfg.POPUP_TITLE or "♛ YAHIKO BYPASS SERVER ♛")
cfg.POPUP_MESSAGE = tostring(loader_opts.POPUP_MESSAGE or cfg.POPUP_MESSAGE or "[ BYPASS OFF ]")
cfg.POPUP_MESSAGE_ON = tostring(loader_opts.POPUP_MESSAGE_ON or cfg.POPUP_MESSAGE_ON or "[ BYPASS ON ]")
cfg.POPUP_MESSAGE_OFF = tostring(loader_opts.POPUP_MESSAGE_OFF or cfg.POPUP_MESSAGE_OFF or "[ BYPASS OFF ]")
cfg.POPUP_SUBTITLE = tostring(loader_opts.POPUP_SUBTITLE or cfg.POPUP_SUBTITLE or "")
cfg.WHATSAPP_URL = tostring(loader_opts.WHATSAPP_URL or cfg.WHATSAPP_URL or "https://whatsapp.com/channel/0029Vb84jB6AzNbvQFX5Vi2I")
cfg.TELEGRAM_URL = tostring(loader_opts.TELEGRAM_URL or cfg.TELEGRAM_URL or "https://t.me/YAHIKO_CH")
cfg.BTN_WHATSAPP = tostring(loader_opts.BTN_WHATSAPP or cfg.BTN_WHATSAPP or "WhatsApp")
cfg.BTN_TELEGRAM = tostring(loader_opts.BTN_TELEGRAM or cfg.BTN_TELEGRAM or "Telegram")

AKMOD.MODULES = {
  SUBSYSTEM_MGR = "GameLua.GameCore.Module.Subsystem.SubsystemMgr",
  GAMEPLAY_DATA = "GameLua.GameCore.Data.GameplayData",
  INGAME_UI_TOOLS = "GameLua.Mod.BaseMod.Common.UI.InGameUITools",
  UI_ROOT_MGR = "GameLua.Mod.BaseMod.Common.UI.UIRootMgr",
  ART_QUALITY_UI = "GameLua.Mod.BaseMod.Client.UI.ArtQualityUI",
  INGAME_PHONE_UI = "GameLua.Mod.Library.Client.UI.IngamePhoneStateUI",
  LOBBY_WIFI_UI = "client.slua.umg.lobby.Main.Lobby_Main_Wifi_UIBP",
  GOKUBA = "GameLua.Mod.BaseMod.Client.Security.Gokuba",
  LOGIN_SLUA = "client.slua.logic.login.login_module",
  LOGIN_COMMON = "client.logic.login.login_module",
  LOBBY_HANDLER = "client.network.Protocol.LobbyHandler",
  EQUIP_REPORT = "client.slua.logic.report.EquipmentExceptionReport",
  PUFFER_MGR = "client.slua.logic.download.puffer.puffer_manager",
  PUFFER_COMMON = "client.slua.logic.download.puffer.logic_puffer_common",
  CREW_SAFETY = "client.slua.umg.complaint.crew_safety_detection_base",
  BATCH_CLASS = "client.slua.data.BasicData.BaseClass.BasicDataBatchClass",
  BASIC_REPORT = "client.slua.data.BasicData.BaseClass.BasicDataReport",
  BASIC_BASE = "client.slua.data.BasicData.BaseClass.BasicDataBaseClass",
  TLOG_REPORT = "client.slua.data.BasicData.BasicDataTLogReport",
  TIME_TICKER = "common.time_ticker",
  COMMON_MSG_BOX = "client.slua.logic.common.logic_common_msg_box",
  REPORT_LIST = {
    "client.slua.logic.report.ClientToolsReport",
    "client.slua.logic.report.ToolReportUtil",
    "client.slua.logic.report.ReportPlatformCrashKit",
    "client.slua.data.BasicData.BasicDataTLogReport",
  },
}

AKMOD.PATHS = {
  CANVAS_MAIN = "CanvasPanel_42",
  CANVAS_FALLBACK = "CanvasPanel_0",
  KISMET_LIB = "KismetSystemLibrary",
}

AKMOD.SECURITY_TARGETS = {
  {
    name = "GameLua.Mod.BaseMod.DS.Security.DSGlueHiaSystem",
    methods = {
      "OverrideTriggerRealtimeVerify",
      "PostInitSystems",
      "PostChangeLastFrameFightingState",
      "GetTowerLocationArray",
      "GetReviveEndTime",
    },
  },
  {
    name = "GameLua.Mod.BaseMod.DS.Security.DSPVSSubsystem",
    methods = {
      "OnInit",
      "_StartRefreshGameModeModTypeTimer",
      "_RefreshGameModeModType",
      "EditorTriggerCoronaLabVerify",
    },
  },
  {
    name = "GameLua.Mod.BaseMod.DS.Security.DSSecurityNotifySystem",
    methods = { "Initialize", "Notify", "SaveInfo", "PlayerHasLogin" },
  },
  {
    name = "GameLua.Mod.BaseMod.DS.Security.DSSecurityTLogSubsystem",
    methods = { "OnInit", "_OnReportServerJumpFlow", "_InitWhenEditor", "_OnDevAlert" },
  },
  {
    name = "GameLua.Mod.BaseMod.DS.Security.KillFrequencyLimiter",
    methods = { "OverrideIsEnableRunning", "OverrideIsGeneralShooting" },
  },
  {
    name = "GameLua.Mod.BaseMod.DS.Security.HawkEyeSpectate.DSHawkEyePatrolSubsystem",
    methods = {
      "OnInit", "_OnCharacterDied", "_OnWatchPlayerExit", "_OnHawkReport",
      "_OnHawkImprison", "_OnPlayerRespawn", "_OnPlayerReconnect",
      "_OnSyncInspectorBroadcastCount", "_GetPlayerControllerByPlayerKey",
      "CheckPunishPlayer", "CheckInspectorBroadcast", "DoInspectorBroadcast",
      "ImprisonPlayer", "MarkSuspiciousPlayer", "_ReportCharacterDied",
      "IsExitedPlayerWantNextPatrol",
    },
  },
  {
    name = "GameLua.Mod.BaseMod.DS.Security.IllegalTeamUp.CNearbyButNoFireSystem",
    methods = {
      "IsCheckPass1", "IsCheckPass2", "IsCheckPass5", "IsCheckPass6",
      "IsCheckPass7", "IsCheckPass8", "IsCheckPass11", "_IsPlayerSafeCallbackCheckPass",
    },
  },
}

AKMOD.BLOCKED_PACKETS = {
  report_unrealnet_exception = true,
  report_dh_calc_key_error = true,
  report_client_net_continuous_saturate = true,
  report_player_ip = true,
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

AKMOD._loadedCount = (AKMOD._loadedCount or 0) + 1
AKMOD._installed = AKMOD._installed or false
AKMOD._hooked = AKMOD._hooked or {}
AKMOD._bypassOn = AKMOD._bypassOn or false
AKMOD._timerHandle = AKMOD._timerHandle or nil
AKMOD._expireLoopStarted = AKMOD._expireLoopStarted or false
AKMOD._activeAlertShown = AKMOD._activeAlertShown or false
AKMOD._wmTimerStarted = AKMOD._wmTimerStarted or false
AKMOD._popupWidget = AKMOD._popupWidget or nil
AKMOD._popupMsgWidget = AKMOD._popupMsgWidget or nil
AKMOD._popupEverShown = (_G.__YAHIKO_POPUP_EVER_SHOWN == true) or (AKMOD._popupEverShown == true)
AKMOD._onlineState = AKMOD._onlineState or {
  lastSync = 0,
  lastStatus = "LOCAL_ONLY",
  enabled = true,
}

-- =========================
-- Utilitas & Validasi
-- =========================
local function log_debug(...)
  if not AKMOD.CONFIG.DEBUG then
    return
  end
  local out = { AKMOD.CONFIG.LOG_TAG }
  for i = 1, select("#", ...) do
    out[#out + 1] = tostring(select(i, ...))
  end
  print(table.concat(out, " "))
end

local function safe_call(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local ok, res = pcall(fn, ...)
  if ok then
    return res
  end
  log_debug("safe_call err:", res)
  return nil
end

local function get_mod(name, allow_require)
  if type(name) ~= "string" or name == "" then
    return nil
  end
  if package.loaded[name] then
    return package.loaded[name]
  end
  if allow_require then
    local ok, m = pcall(require, name)
    if ok and type(m) == "table" then
      return m
    end
  end
  if type(_G[name]) == "table" then
    return _G[name]
  end
  return nil
end

local function is_valid_obj(obj)
  if obj == nil then
    return false
  end
  if slua and type(slua.isValid) == "function" then
    local ok, v = pcall(slua.isValid, obj)
    return ok and (v == true)
  end
  return true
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
  local col = make_color(r, g, b, a)
  if type(FSlateColor) == "function" then
    local ok, sc = pcall(FSlateColor, col)
    if ok and sc then
      return sc
    end
  end
  return col
end

local function make_vec2d(x, y)
  if type(FVector2D) == "function" then
    local ok, vec = pcall(FVector2D, x, y)
    if ok and vec then
      return vec
    end
  end
  return { X = x, Y = y }
end

local function mark_hook(key)
  AKMOD._hooked[key] = true
end

local function stub_zero() return 0 end
local function stub_true() return true end
local function stub_false() return false end
local function stub_empty_str() return "" end
local function stub_empty_tbl() return {} end
local function stub_zero_arr() return { 0, 0, 0, 0, 0 } end
local function stub_noop() end

-- =========================
-- Modul & Fungsi Expired + Notifikasi
-- =========================
local function AK_FormatExpireDate()
  return string.format(
    "%04d-%02d-%02d",
    tonumber(AKMOD.CONFIG.AK_EXPIRE_YEAR) or 2026,
    tonumber(AKMOD.CONFIG.AK_EXPIRE_MONTH) or 11,
    tonumber(AKMOD.CONFIG.AK_EXPIRE_DAY) or 30
  )
end

local function AK_Popup(title, msg)
  pcall(function()
    local box = get_mod(AKMOD.MODULES.COMMON_MSG_BOX, true)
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
  print("[AKMOD][POPUP] " .. tostring(title) .. " | " .. tostring(msg))
end

local function AK_TriggerExpiredAlert()
  local owner = tostring(AKMOD.CONFIG.AK_OWNER_CONTACT or "@riskibambela")
  AK_Popup(
    "BYPASS  OFF",
    "BYPASS  \nStatus: OFF: " .. AK_FormatExpireDate() .. "\nHubungi Owner: " .. owner
  )
end

local function AK_TriggerActiveAlert(isExpired)
  if isExpired or _G.__AK_EXPIRED then
    AK_TriggerExpiredAlert()
    return
  end
  local owner = tostring(AKMOD.CONFIG.AK_OWNER_CONTACT or "@riskibambela")
  AK_Popup(
    "B A N  BYPASS",
    "BYPASS   \nStatus: ON\nMasa aktif s/d: " .. AK_FormatExpireDate() .. "\nOwner: " .. owner
  )
end

local function AK_GetCurrentTimestamp()
  local ok1, t1 = pcall(function() return os.time() end)
  if ok1 and type(t1) == "number" and t1 > 1000000000 then
    return t1
  end

  local ok2, t2 = pcall(function()
    if NetUtil and type(NetUtil.GetServerTime) == "function" then return NetUtil.GetServerTime() end
    if Client and type(Client.GetServerTime) == "function" then return Client.GetServerTime() end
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
  local exp_y = tonumber(AKMOD.CONFIG.AK_EXPIRE_YEAR) or 2026
  local exp_m = tonumber(AKMOD.CONFIG.AK_EXPIRE_MONTH) or 11
  local exp_d = tonumber(AKMOD.CONFIG.AK_EXPIRE_DAY) or 30

  local currentTime = AK_GetCurrentTimestamp()
  local okExp, expireTime = pcall(function()
    return os.time({
      year  = exp_y,
      month = exp_m,
      day   = exp_d,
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
    local expireDateNum = (exp_y * 10000) + (exp_m * 100) + exp_d
    return currentDateNum > expireDateNum
  end

  return true
end

local function AK_StartExpiredLoop()
  if AKMOD._expireLoopStarted then
    return
  end
  AKMOD._expireLoopStarted = true
  _G.__AK_EXPIRED = true
  AKMOD._bypassOn = false
  print("[AKMOD] Script has expired. Execution blocked & alert loop started.")

  AK_TriggerActiveAlert(true)

  local interval = tonumber(AKMOD.CONFIG.AK_EXPIRE_INTERVAL) or 3.0
  pcall(function()
    local ticker = get_mod(AKMOD.MODULES.TIME_TICKER, true)
    if ticker and type(ticker.AddTimerLoop) == "function" then
      local ok = pcall(ticker.AddTimerLoop, 0, function()
        AK_TriggerActiveAlert(true)
      end, -1, interval)
      if not ok then
        pcall(ticker.AddTimerLoop, ticker, interval, function()
          AK_TriggerActiveAlert(true)
        end)
      end
    end
  end)
end

local function parse_datetime_epoch(str)
  if type(str) ~= "string" or str == "" then
    return nil
  end
  local y, m, d, H, M, S = str:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)%s+(%d%d):(%d%d):(%d%d)$")
  if not y then
    return nil
  end
  return os.time({
    year = tonumber(y),
    month = tonumber(m),
    day = tonumber(d),
    hour = tonumber(H),
    min = tonumber(M),
    sec = tonumber(S),
  })
end

local function check_access_allowed()
  if _G.__AK_EXPIRED or AK_IsExpired() then
    AK_StartExpiredLoop()
    return false, "AK_EXPIRED"
  end
  if AKMOD._onlineState.enabled == false then
    return false, "REMOTE_DISABLED"
  end
  local req_build = tostring(AKMOD.CONFIG.REQUIRED_BUILD or "")
  if req_build ~= "" then
    local cur_build = tostring(_G.AKMOD_BUILD or AKMOD.CONFIG.CURRENT_BUILD or req_build)
    if cur_build ~= req_build then
      return false, "BUILD_MISMATCH"
    end
  end
  local exp_epoch = parse_datetime_epoch(AKMOD.CONFIG.EXPIRY_DATETIME)
  if exp_epoch and os.time() > exp_epoch then
    return false, "EXPIRED"
  end
  return true, "OK"
end

local function schedule_once(delay, fn)
  local ticker = get_mod(AKMOD.MODULES.TIME_TICKER, true)
  if ticker and type(ticker.AddTimerOnce) == "function" then
    if not pcall(ticker.AddTimerOnce, delay, fn) then
      pcall(ticker.AddTimerOnce, ticker, delay, fn)
    end
    return true
  end
  return false
end

local function schedule_loop(sec, fn)
  local ticker = get_mod(AKMOD.MODULES.TIME_TICKER, true)
  if ticker and type(ticker.AddTimerLoop) == "function" then
    if AKMOD._timerHandle and type(ticker.RemoveTimer) == "function" then
      pcall(ticker.RemoveTimer, AKMOD._timerHandle)
      pcall(ticker.RemoveTimer, ticker, AKMOD._timerHandle)
    end
    local ok, handle = pcall(ticker.AddTimerLoop, sec, fn)
    if not ok or not handle then
      ok, handle = pcall(ticker.AddTimerLoop, ticker, sec, -1, fn)
    end
    if ok then
      AKMOD._timerHandle = handle
      return true
    end
  end
  return false
end

-- =========================
-- Sinkronisasi Konfigurasi Online
-- =========================
local function http_fetch_raw(url)
  if type(url) ~= "string" or url == "" then
    return nil
  end
  local fetchers = {
    function()
      if type(_G.HttpGet) == "function" then return _G.HttpGet(url) end
      if type(_G.http_get) == "function" then return _G.http_get(url) end
      if type(_G.fetch_url) == "function" then return _G.fetch_url(url) end
      return nil
    end,
    function()
      if type(http) == "table" and type(http.get) == "function" then
        local res = http.get(url)
        if type(res) == "table" then return res.body or res.data or res.text end
        return res
      end
      return nil
    end,
    function()
      if type(Client) == "table" then
        if type(Client.HttpGet) == "function" then return Client.HttpGet(url) end
        if type(Client.GetUrl) == "function" then return Client.GetUrl(url) end
      end
      return nil
    end,
    function()
      if type(os) == "table" and type(os.execute) == "function" and type(io) == "table" and type(io.popen) == "function" then
        local timeout = tonumber(AKMOD.CONFIG.ONLINE_TIMEOUT_SEC) or 5
        local cmd = string.format("curl -fsSL --max-time %d '%s' 2>/dev/null", timeout, url:gsub("'", "'\\''"))
        local p = io.popen(cmd)
        if p then
          local data = p:read("*a")
          p:close()
          if data and #data > 0 then
            return data
          end
        end
      end
      return nil
    end,
  }
  for _, fn in ipairs(fetchers) do
    local ok, body = pcall(fn)
    if ok and type(body) == "string" and #body > 0 then
      return body
    end
  end
  return nil
end

local function parse_online_payload(raw)
  if type(raw) ~= "string" or raw == "" then
    return nil
  end
  local parsed = {}
  for k, v in raw:gmatch('"([%w_]+)"%s*:%s*"([^"]*)"') do
    parsed[k] = v
  end
  for k, b in raw:gmatch('"([%w_]+)"%s*:%s*(true|false)') do
    parsed[k] = (b == "true")
  end
  for line in raw:gmatch("[^\r\n]+") do
    local lk, lv = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
    if lk and lv and parsed[lk] == nil then
      lv = lv:gsub('^"(.*)"$', "%1")
      if lv == "true" then
        parsed[lk] = true
      elseif lv == "false" then
        parsed[lk] = false
      else
        parsed[lk] = lv
      end
    end
  end
  return next(parsed) and parsed or nil
end

local function apply_online_config(tbl)
  if type(tbl) ~= "table" then
    return
  end
  if tbl.enabled ~= nil then
    AKMOD._onlineState.enabled = (tbl.enabled == true)
  end
  if type(tbl.POPUP_TITLE) == "string" and tbl.POPUP_TITLE ~= "" then
    AKMOD.CONFIG.POPUP_TITLE = tbl.POPUP_TITLE
  end
  if type(tbl.POPUP_MESSAGE_ON) == "string" and tbl.POPUP_MESSAGE_ON ~= "" then
    AKMOD.CONFIG.POPUP_MESSAGE_ON = tbl.POPUP_MESSAGE_ON
  end
  if type(tbl.POPUP_MESSAGE_OFF) == "string" and tbl.POPUP_MESSAGE_OFF ~= "" then
    AKMOD.CONFIG.POPUP_MESSAGE_OFF = tbl.POPUP_MESSAGE_OFF
  end
  if type(tbl.POPUP_SUBTITLE) == "string" then
    AKMOD.CONFIG.POPUP_SUBTITLE = tbl.POPUP_SUBTITLE
  end
  if type(tbl.WATERMARK_TEXT) == "string" and tbl.WATERMARK_TEXT ~= "" then
    AKMOD.CONFIG.WATERMARK_TEXT = tbl.WATERMARK_TEXT
  end
  if type(tbl.WHATSAPP_URL) == "string" and tbl.WHATSAPP_URL ~= "" then
    AKMOD.CONFIG.WHATSAPP_URL = tbl.WHATSAPP_URL
  end
  if type(tbl.TELEGRAM_URL) == "string" and tbl.TELEGRAM_URL ~= "" then
    AKMOD.CONFIG.TELEGRAM_URL = tbl.TELEGRAM_URL
  end
  if type(tbl.EXPIRY_DATETIME) == "string" then
    AKMOD.CONFIG.EXPIRY_DATETIME = tbl.EXPIRY_DATETIME
  end
  if type(tbl.REQUIRED_BUILD) == "string" then
    AKMOD.CONFIG.REQUIRED_BUILD = tbl.REQUIRED_BUILD
  end
  if tbl.POPUP_ENABLE ~= nil then
    AKMOD.CONFIG.POPUP_ENABLE = (tbl.POPUP_ENABLE == true)
  end
  if tonumber(tbl.AK_EXPIRE_YEAR) then
    AKMOD.CONFIG.AK_EXPIRE_YEAR = tonumber(tbl.AK_EXPIRE_YEAR)
  end
  if tonumber(tbl.AK_EXPIRE_MONTH) then
    AKMOD.CONFIG.AK_EXPIRE_MONTH = tonumber(tbl.AK_EXPIRE_MONTH)
  end
  if tonumber(tbl.AK_EXPIRE_DAY) then
    AKMOD.CONFIG.AK_EXPIRE_DAY = tonumber(tbl.AK_EXPIRE_DAY)
  end
  if type(tbl.AK_OWNER_CONTACT) == "string" and tbl.AK_OWNER_CONTACT ~= "" then
    AKMOD.CONFIG.AK_OWNER_CONTACT = tbl.AK_OWNER_CONTACT
  end
end

local function sync_online_config()
  if not AKMOD.CONFIG.ONLINE_ENABLE then
    AKMOD._onlineState.lastStatus = "ONLINE_DISABLED"
    return false
  end
  local url = tostring(AKMOD.CONFIG.ONLINE_CONFIG_URL or "")
  if url == "" then
    AKMOD._onlineState.lastStatus = "GITHUB_SCRIPT_MODE"
    return false
  end
  local raw = http_fetch_raw(url)
  if not raw then
    AKMOD._onlineState.lastStatus = "OFFLINE_FALLBACK_LOCAL"
    return false
  end
  local parsed = parse_online_payload(raw)
  if not parsed then
    AKMOD._onlineState.lastStatus = "PARSE_ERROR_FALLBACK_LOCAL"
    return false
  end
  apply_online_config(parsed)
  AKMOD._onlineState.lastSync = os.time()
  AKMOD._onlineState.lastStatus = "SYNC_OK"
  return true
end

-- =========================
-- Hook Modul & Bypass
-- =========================
local function hook_version_and_client()
  if Server and type(Server) == "table" then
    Server.GetDSAppVersion = function() return "44.7.0.0" end
  end
  if Client and type(Client) == "table" then
    Client.SetTssNetworkStatus = stub_noop
    Client.GetIsPlayerUsingVPN = stub_zero
    Client.GetAndroidSOVersion = stub_zero
    Client.GetNativeVersion = function() return "44.7.0.0" end
    Client.GetApplicationVersion = function() return "4.7.0.99999" end
    Client.GetSrcVersion = stub_empty_str
    Client.MD5LuaString = stub_zero
    Client.OnPakFileCRCCheck = stub_zero
    Client.GetBlockCRC = stub_zero
  end
  mark_hook("VersionAndClient")
  return true
end

local function hook_gokuba_module()
  local mod = get_mod(AKMOD.MODULES.GOKUBA, false) or _G.GokubaLogic
  if type(mod) ~= "table" then
    return false
  end
  mod.ForwardFeature = function()
    if AKMOD._bypassOn and NetUtil and type(NetUtil.SendPkg) == "function" then
      pcall(NetUtil.SendPkg, "battle_client_sync_allstar_auth_check_result_req", stub_zero_arr())
    end
    return stub_zero_arr()
  end
  mod.InitGokubaLogic = stub_noop

  if mod.TimerHandle then
    local ticker = get_mod(AKMOD.MODULES.TIME_TICKER, false)
    if ticker and type(ticker.RemoveTimer) == "function" then
      pcall(ticker.RemoveTimer, mod.TimerHandle)
      pcall(ticker.RemoveTimer, ticker, mod.TimerHandle)
    end
    mod.TimerHandle = nil
  end

  local patterns = {
    "Init", "Start", "Check", "Scan", "Report", "Forward", "Feature",
    "Detect", "Collect", "Send", "Upload", "Verify", "Analyze", "Process", "Handle",
  }
  for k, fn in pairs(mod) do
    if type(fn) == "function" and k ~= "ForwardFeature" and k ~= "InitGokubaLogic" then
      for _, pat in ipairs(patterns) do
        if tostring(k):find(pat, 1, true) then
          mod[k] = stub_noop
          break
        end
      end
    end
  end
  mark_hook("Gokuba")
  return true
end

local function hook_security_targets()
  local hooked_any = false
  for _, entry in ipairs(AKMOD.SECURITY_TARGETS) do
    local mod = get_mod(entry.name, false)
    if type(mod) == "table" then
      for _, fn_name in ipairs(entry.methods) do
        if type(mod[fn_name]) == "function" then
          if fn_name:find("^IsCheckPass") or fn_name == "_IsPlayerSafeCallbackCheckPass" then
            mod[fn_name] = stub_true
          elseif fn_name:find("^Get") then
            mod[fn_name] = stub_zero
          else
            mod[fn_name] = stub_noop
          end
        end
      end
      hooked_any = true
    end
  end
  if hooked_any then
    mark_hook("SecurityTargets")
  end
  return hooked_any
end

local function hook_basic_data_all()
  local targets = {
    AKMOD.MODULES.BATCH_CLASS,
    AKMOD.MODULES.BASIC_REPORT,
    AKMOD.MODULES.BASIC_BASE,
    AKMOD.MODULES.TLOG_REPORT,
  }
  local any = false
  for _, mod_name in ipairs(targets) do
    local mod = get_mod(mod_name, false)
    if type(mod) == "table" then
      mod._SendReqMsg = stub_noop
      mod._BatchProcessing = stub_noop
      mod._BatchReqMsg = function(self)
        if type(self) == "table" then
          if self._RemoveTimer then pcall(self._RemoveTimer, self) end
          self._batchReqKeyTable = {}
          self._batchReqKeyTableCount = 0
        end
      end
      mod.ReportImmediate = stub_noop
      mod.ReportDelay = function() return nil end
      mod.OnImmediateReqMsg = stub_noop
      mod.OnSendBatchReqMsg = stub_noop
      mod.OnMergeReqMsg = stub_noop
      mod.send_report_event_duration_log = stub_noop
      any = true
    end
  end
  if any then
    mark_hook("BasicDataAll")
  end
  return any
end

local function hook_login_and_tss()
  local login_mod = get_mod(AKMOD.MODULES.LOGIN_SLUA, false) or get_mod(AKMOD.MODULES.LOGIN_COMMON, false)
  if type(login_mod) == "table" then
    login_mod.EncryptionManagerPre = stub_zero
    login_mod.SetupFilenameHideKeywords = stub_zero
    login_mod.PakMonitorStart = stub_zero
    login_mod.DelayInitThirdPartSDK = stub_zero
    login_mod.SetIgnoreResourceVersion = stub_zero
    login_mod.SetsIgnoreAppVersion = stub_zero
    login_mod.OnGetEnableCDNGetVersion = stub_zero
    login_mod.ReportLocalResourcePakGEM = stub_zero
    login_mod.ReportSysInfoToGEM = stub_zero
  end

  if type(_G.Tss) == "table" then
    _G.Tss.TssHostInfo = 0
    _G.Tss.TssCDNHostInfo = 0
    _G.Tss.TssBuildInIpInfo = 0
    _G.Tss.SendSkdData_LuaState = stub_zero
    _G.Tss.SendEigeninfoData_LuaState = stub_zero
    _G.Tss.SaveSendEigeninfoCode_LuaState = stub_zero
    _G.Tss.OnRecvData_LuaState = stub_zero
    _G.Tss.GetUserTag4Lua_LuaState = stub_zero
    _G.Tss.GetDeviceFeature_LuaState = stub_zero
    _G.Tss.EigenArrayObfuscationVerify_LuaState = stub_zero
    _G.Tss.InvokeSDKIoctl = stub_zero
    _G.Tss.GetUserTag4Lua = stub_empty_str
    _G.Tss.GetDeviceFeature = function() return "VALID_DEVICE" end
    _G.Tss.EigenArrayObfuscationVerify = function() return "VALID" end
    _G.Tss.SendEigeninfoData = stub_zero
    _G.Tss.SaveSendEigeninfoCode = stub_noop
    _G.Tss.SendEigeninfo = stub_zero
  end
  mark_hook("LoginAndTss")
  return true
end

local function hook_lobby_handler()
  local mod = get_mod(AKMOD.MODULES.LOBBY_HANDLER, false) or _G.LobbyHandler
  if type(mod) ~= "table" then
    return false
  end
  mod.on_posidon_update_ntf = stub_noop
  mod.on_on_hades_update_ntf = function()
    if Client and type(Client.Tea2Encrypt) == "function" and slua and type(slua.LuaArchiverEncode) == "function" then
      local encoded = slua.LuaArchiverEncode(LuaStateWrapper, {})
      local payload = Client.Tea2Encrypt(encoded, "7vu#CH5aJjs1Jjj5")
      if type(mod.send_on_hades_update_rsp) == "function" then
        pcall(mod.send_on_hades_update_rsp, payload)
      end
    end
  end
  mod.on_on_zeus_update_ntf = function(_, extra)
    if Client and type(Client.Tea2Encrypt) == "function" and slua and type(slua.LuaArchiverEncode) == "function" then
      local encoded = slua.LuaArchiverEncode(LuaStateWrapper, {})
      local payload = Client.Tea2Encrypt(encoded, "7vu#CH5aJjs1Jjj5")
      if type(mod.send_on_zeus_update_rsp) == "function" then
        pcall(mod.send_on_zeus_update_rsp, payload, extra)
      end
    end
  end
  mark_hook("LobbyHandler")
  return true
end

local function hook_crew_safety()
  local mod = get_mod(AKMOD.MODULES.CREW_SAFETY, false)
  if type(mod) ~= "table" then
    return false
  end
  mod.PerformCheckWithObfuscation = function(self)
    if self and type(self.SendCheckResult) == "function" then
      pcall(self.SendCheckResult, self, "SAFE_OBFUSCATION")
    end
  end
  mod.PerformCheckWithoutObfuscation = function(self)
    if self and type(self.SendCheckResult) == "function" then
      pcall(self.SendCheckResult, self, stub_zero_arr())
    end
  end
  mark_hook("CrewSafety")
  return true
end

local function hook_gameplay_callbacks()
  if type(_G.GameplayCallbacks) ~= "table" then
    return false
  end
  local cb = _G.GameplayCallbacks
  cb.ReportPlayerIP = stub_noop
  cb.SendClientStats = stub_noop
  cb.ReportPlayerFramePingRecord = stub_noop
  cb.OnDSConnectionSaturated = stub_noop
  cb.ReportDSNetSaturation = stub_noop
  cb.ReportNetContinuousSaturate = stub_noop
  cb.ReportDSNetRate = stub_noop
  cb.SendDSErrorLogToLobby = stub_noop
  cb.SendDSHawkEyePatrolLogToLobby = stub_noop
  cb.SendTssSdkAntiDataToLobby = function(_, arg2, _, _, arg5)
    if NetUtil and type(NetUtil.SendPacket) == "function" then
      pcall(NetUtil.SendPacket, "on_tss_sdk_anti_data", arg2, "", 0, arg5, {
        ErrorCode = 0,
        ReportLog = 0,
      })
    end
  end
  mark_hook("GameplayCallbacks")
  return true
end

local function hook_net_util()
  if type(_G.NetUtil) ~= "table" then
    return false
  end
  local net = _G.NetUtil
  if net._AKHooked then
    return true
  end
  if type(net.SendPacket) == "function" then
    local orig_packet = net.SendPacket
    net.SendPacket = function(pkg_id, ...)
      if AKMOD._bypassOn and AKMOD.BLOCKED_PACKETS[pkg_id] then
        log_debug("blocked SendPacket:", pkg_id)
        return nil
      end
      return orig_packet(pkg_id, ...)
    end
  end
  if type(net.SendPkg) == "function" then
    local orig_pkg = net.SendPkg
    net.SendPkg = function(pkg_id, ...)
      if AKMOD._bypassOn and AKMOD.BLOCKED_PACKETS[pkg_id] then
        log_debug("blocked SendPkg:", pkg_id)
        return nil
      end
      return orig_pkg(pkg_id, ...)
    end
  end
  net._AKHooked = true
  mark_hook("NetUtil")
  return true
end

local function hook_subsystems_and_reports()
  local sub_mgr = get_mod(AKMOD.MODULES.SUBSYSTEM_MGR, false)
  if sub_mgr and type(sub_mgr.Get) == "function" then
    local file_check = safe_call(sub_mgr.Get, sub_mgr, "FileCheckSubsystem")
    if type(file_check) == "table" then
      file_check.StartCheck = stub_noop
      file_check.ReportAbnormalFile = stub_noop
    end
  end

  local eq_report = get_mod(AKMOD.MODULES.EQUIP_REPORT, false)
  if type(eq_report) == "table" then
    eq_report.Report = stub_noop
  end

  local puffer_mgr = get_mod(AKMOD.MODULES.PUFFER_MGR, false)
  if type(puffer_mgr) == "table" and puffer_mgr.CheckResourceValid then
    puffer_mgr.CheckResourceValid = stub_true
  end

  local puffer_common = get_mod(AKMOD.MODULES.PUFFER_COMMON, false)
  if type(puffer_common) == "table" then
    puffer_common._GetKickOutList = stub_empty_tbl
    puffer_common.HandleKickOutList = stub_noop
  end

  for _, mod_name in ipairs(AKMOD.MODULES.REPORT_LIST) do
    local mod = get_mod(mod_name, false)
    if type(mod) == "table" then
      for fn_name, fn in pairs(mod) do
        if type(fn) == "function" then
          mod[fn_name] = stub_noop
        end
      end
    end
  end

  mark_hook("SubsystemsAndReports")
  return true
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

local function hook_logs_and_debug()
  local log_fns = {
    "log", "log_warning", "log_error", "log_shipping_client", "log_format", "log_tree",
  }
  for _, name in ipairs(log_fns) do
    if _G[name] then
      _G[name] = filter_security_log
    end
  end
  if LogUtil then
    LogUtil.SetForceLog = stub_noop
    LogUtil.SetLogTreeEnable = stub_noop
    LogUtil.SetWriteLog = stub_noop
  end
  if sandbox then
    sandbox.LogError = stub_noop
    sandbox.LogWarning = stub_noop
  end
  if slua_GameFrontendHUD and slua_GameFrontendHUD.OnFileModifiedDelegate then
    if type(slua_GameFrontendHUD.OnFileModifiedDelegate.Clear) == "function" then
      pcall(slua_GameFrontendHUD.OnFileModifiedDelegate.Clear, slua_GameFrontendHUD.OnFileModifiedDelegate)
    end
  end
  if HDmpveRemote and type(HDmpveRemote.HDmpveRemoteConfigSetInt) == "function" then
    pcall(HDmpveRemote.HDmpveRemoteConfigSetInt, "EnableFileModifiedProtectMode", 0)
  end

  if debug and type(debug.getinfo) == "function" and not debug.getinfo._concealedGetinfo then
    local orig_getinfo = debug.getinfo
    local concealed_fns = {
      [stub_zero] = true,
      [stub_true] = true,
      [stub_false] = true,
      [stub_noop] = true,
    }
    local wrapper = function(fn, what)
      local info = orig_getinfo(fn, what)
      if type(info) == "table" and concealed_fns[fn] then
        info.source = "=[C]"
        info.short_src = "[C]"
        info.what = "C"
        info.linedefined = -1
        info.lastlinedefined = -1
      end
      return info
    end
    wrapper._concealedGetinfo = true
    debug.getinfo = wrapper
  end

  if type(string.dump) == "function" and not string.dump._dumpShielded then
    local orig_dump = string.dump
    local dump_wrapper = function(fn, strip)
      if type(fn) == "function" then
        local ok, dumped = pcall(orig_dump, fn, true)
        if ok then
          return dumped
        end
      end
      return orig_dump(fn, strip)
    end
    dump_wrapper._dumpShielded = true
    string.dump = dump_wrapper
  end

  mark_hook("LogsAndDebug")
  return true
end

local function hook_combat_verification()
  if not AKMOD._bypassOn then
    return false
  end
  local gp = get_mod(AKMOD.MODULES.GAMEPLAY_DATA, false)
  if not gp then
    return false
  end
  local char = nil
  if type(gp.GetLocalCharacter) == "function" then
    char = safe_call(gp.GetLocalCharacter)
  end
  if not is_valid_obj(char) and type(gp.GetPlayerCharacter) == "function" then
    char = safe_call(gp.GetPlayerCharacter)
  end
  if not is_valid_obj(char) then
    return false
  end

  local wmc = char.WeaponManagerComponent
  local weapon = wmc and wmc.CurrentWeaponReplicated
  local shoot_comp = weapon and weapon.ShootWeaponComponent
  if not shoot_comp then
    return false
  end

  local lag_comp = type(shoot_comp.GetLagCompensationComponent) == "function"
    and safe_call(shoot_comp.GetLagCompensationComponent, shoot_comp)
    or nil

  if is_valid_obj(lag_comp) then
    local flags = {
      "GM_VerifyProjectileBulletShootPos",
      "GM_VerifyProjectileBulletShootPosByNetDelay",
      "GM_VerifyProjectileBulletPosBlock",
      "bVerityBlock",
      "bEnableReverseVerityBlock",
      "bVerifyGunPos",
      "bVerifyClientMuzzle",
      "bVerifyShootRange",
      "bVerifyShootDir",
      "bVerifyMuzzleImpactDir",
      "bVerifyMuzzleImpactDirIgnoreCrawl",
      "bVerifyShootPosInHistory",
      "bVerifyMuzzleLocus",
      "bVerifyShootPoint",
      "bVerifyBulletImpactOffset",
      "bVerifyClientHitAndBullet",
      "bVerifyCharacterImpactOffset",
      "bVerifyInParachuteShootPoint",
      "bVerifyShooterHead2PosIsBlock",
      "bVerifyClientHitCheck",
      "VerifyMuzzleLocusIgnoreFPP",
      "VerifyMuzzleLocusIgnoreShotGun",
      "GM_VerifyBlock",
      "bVerifyShootPointPassWall",
    }
    for _, flag in ipairs(flags) do
      lag_comp[flag] = false
    end
  end

  shoot_comp.bSkipVerifyShootIDValidity = true
  shoot_comp.bSkipVerifyStartFire = true
  shoot_comp.bShootIDNotMatchReportKillflow = false

  if is_valid_obj(shoot_comp.AntiCheatComp) then
    shoot_comp.AntiCheatComp.bVerifyTimeLineSync = false
    shoot_comp.AntiCheatComp.bVerifyStartFireTime = false
  end

  mark_hook("CombatVerification")
  return true
end

-- =========================
-- Watermark Anti-Kedap-Kedip (Lobby, PhoneState & Ingame)
-- =========================
local function is_watermark_enabled()
  local configValue = nil
  if _G.rizky_Config and type(_G.rizky_Config.Get) == "function" then
    configValue = safe_call(_G.rizky_Config.Get, "WATERMARK", nil)
  end
  if configValue ~= nil then
    return configValue == 1 or configValue == true
  end
  return true
end

local function hide_wm_widget(widget)
  if not widget then
    return
  end
  local vis = (UEnums and UEnums.ESlateVisibility) or _G.ESlateVisibility
  if widget.SetWidgetVisibility and vis and vis.Collapsed then
    if widget._akHidden ~= true then
      pcall(function()
        widget:SetWidgetVisibility(vis.Collapsed)
        if widget.SetRenderOpacity then
          widget:SetRenderOpacity(0)
        end
      end)
      widget._akHidden = true
    end
  end
end

local function apply_wm_text_style(tb, vis, force_refresh)
  if not tb then
    return
  end
  local wm_text = tostring(AKMOD.CONFIG.WATERMARK_TEXT or "BYPASS @riskibambela")
  local font_size = 12.5
  local text_scale = 1.0
  local offset_x = 0
  local offset_y = 0

  if not is_watermark_enabled() then
    if tb.SetWidgetVisibility and vis and vis.Collapsed then
      pcall(function() tb:SetWidgetVisibility(vis.Collapsed) end)
    end
    tb._akLastWmText = nil
    return
  end

  local needs_apply = force_refresh
    or (tb._akLastWmText ~= wm_text)
    or (tb._akWmApplied ~= true)

  pcall(function()
    if tb.SetWidgetVisibility and vis and vis.SelfHitTestInvisible then
      tb:SetWidgetVisibility(vis.SelfHitTestInvisible)
    end
    if tb.SetRenderOpacity then
      tb:SetRenderOpacity(1)
    end
  end)

  if not needs_apply then
    return
  end

  pcall(function()
    if tb.SetText then
      tb:SetText(wm_text)
    end
  end)
  pcall(function()
    if tb.SetColorAndOpacity then
      tb:SetColorAndOpacity(make_slate_color(1, 1, 0, 1))
    end
  end)
  pcall(function()
    if tb.SetRenderScale then
      tb:SetRenderScale(make_vec2d(text_scale, text_scale))
    end
  end)
  pcall(function()
    local font = tb.Font
    if font and font.Size ~= font_size then
      font.Size = font_size
      if tb.SetFont then
        tb:SetFont(font)
      end
    end
  end)
  pcall(function()
    local ETextJustify = type(import) == "function" and safe_call(import, "ETextJustify") or _G.ETextJustify
    if ETextJustify and ETextJustify.Right and tb.SetJustification then
      tb:SetJustification(ETextJustify.Right)
    end
  end)
  pcall(function()
    local slot = tb.Slot
    if slot and slot.SetPosition and (offset_x ~= 0 or offset_y ~= 0) then
      slot:SetPosition(make_vec2d(offset_x, offset_y))
    end
  end)

  tb._akLastWmText = wm_text
  tb._akWmApplied = true
end

local function apply_ingame_bid_hour_watermark(force_refresh)
  pcall(function()
    local vis = (UEnums and UEnums.ESlateVisibility) or _G.ESlateVisibility
    if not vis then
      return
    end

    pcall(function()
      local InGameUITools = get_mod(AKMOD.MODULES.INGAME_UI_TOOLS, false)
      if InGameUITools and type(InGameUITools.GetMainControlBaseUI) == "function" then
        local MainUI = safe_call(InGameUITools.GetMainControlBaseUI)
        if MainUI then
          hide_wm_widget(MainUI.TextBlock_BID)
          apply_wm_text_style(MainUI.TextBlock_Hour, vis, force_refresh)
        end
      end
    end)

    if UIManager and UIManager.UI_Config_InGame and UIManager.UI_Config_InGame.BIDHourUI and type(UIManager.GetUI) == "function" then
      local BIDUI = safe_call(UIManager.GetUI, UIManager.UI_Config_InGame.BIDHourUI)
      if BIDUI and BIDUI.UIRoot then
        hide_wm_widget(BIDUI.UIRoot.TextBlock_BID)
        apply_wm_text_style(BIDUI.UIRoot.TextBlock_Hour, vis, force_refresh)
      end
    end
  end)
end

local function start_watermark_timer()
  if AKMOD._wmTimerStarted then
    return
  end
  AKMOD._wmTimerStarted = true

  pcall(function()
    if _G.Mytimer_ticker and type(_G.Mytimer_ticker.AddTimerLoop) == "function" then
      pcall(function()
        _G.Mytimer_ticker.AddTimerLoop(5, function()
          apply_ingame_bid_hour_watermark(false)
        end, -1, 5)
      end)
    elseif type(_G.SetTimer) == "function" then
      pcall(function()
        _G.SetTimer(5, function()
          apply_ingame_bid_hour_watermark(false)
        end)
      end)
    else
      local ok, tt = pcall(require, AKMOD.MODULES.TIME_TICKER)
      if ok and tt and type(tt.AddTimerLoop) == "function" then
        pcall(tt.AddTimerLoop, 5, function()
          apply_ingame_bid_hour_watermark(false)
        end)
      elseif ok and tt and type(tt.AddTimerOnce) == "function" then
        pcall(tt.AddTimerOnce, 5, function()
          apply_ingame_bid_hour_watermark(false)
        end)
      end
    end
  end)
end

local function hook_lobby_and_phone_watermark()
  local hooked_any = false
  local wm_text = tostring(AKMOD.CONFIG.WATERMARK_TEXT or "BYPASS @riskibambela")
  local dragon_text = tostring(AKMOD.CONFIG.DRAGON_TAG or "◀▶DRAGON◀▶")

  local ok1, IngamePhoneStateUI = pcall(require, AKMOD.MODULES.INGAME_PHONE_UI)
  local ok2, Lobby_Main_Wifi_UIBP = pcall(require, AKMOD.MODULES.LOBBY_WIFI_UI)

  if ok2 and type(Lobby_Main_Wifi_UIBP) == "table" and type(Lobby_Main_Wifi_UIBP.__inner_impl) == "table" then
    local impl = Lobby_Main_Wifi_UIBP.__inner_impl
    if not impl._AKLobbyWifiHooked then
      local o_UQ = impl.UpdateQuality
      impl.UpdateQuality = function(self)
        if not self or not self.UIRoot then
          return
        end
        if o_UQ then
          pcall(function() o_UQ(self) end)
        end
        pcall(function()
          if not self.UIRoot then
            return
          end
          if self.UIRoot.WidgetSwitcher_Quality and type(self.UIRoot.WidgetSwitcher_Quality.SetActiveWidgetIndex) == "function" then
            self.UIRoot.WidgetSwitcher_Quality:SetActiveWidgetIndex(0)
          end
          if self.UIRoot.TextBlock_High then
            if type(self.UIRoot.TextBlock_High.SetText) == "function" and self.UIRoot.TextBlock_High._akText ~= wm_text then
              self.UIRoot.TextBlock_High:SetText(wm_text)
              self.UIRoot.TextBlock_High._akText = wm_text
            end
            if type(self.UIRoot.TextBlock_High.SetColorAndOpacity) == "function" and self.UIRoot.TextBlock_High._akCol ~= true then
              self.UIRoot.TextBlock_High:SetColorAndOpacity(make_slate_color(1, 1, 0, 1))
              self.UIRoot.TextBlock_High._akCol = true
            end
          end
          if self.UIRoot.TextBlock_Low then
            if type(self.UIRoot.TextBlock_Low.SetText) == "function" and self.UIRoot.TextBlock_Low._akText ~= dragon_text then
              self.UIRoot.TextBlock_Low:SetText(dragon_text)
              self.UIRoot.TextBlock_Low._akText = dragon_text
            end
            if type(self.UIRoot.TextBlock_Low.SetColorAndOpacity) == "function" and self.UIRoot.TextBlock_Low._akCol ~= true then
              self.UIRoot.TextBlock_Low:SetColorAndOpacity(make_slate_color(0, 1, 0, 1))
              self.UIRoot.TextBlock_Low._akCol = true
            end
          end
        end)
      end
      impl._AKLobbyWifiHooked = true
    end
    hooked_any = true
  end

  if ok1 and type(IngamePhoneStateUI) == "table" and type(IngamePhoneStateUI.__inner_impl) == "table" then
    local impl = IngamePhoneStateUI.__inner_impl
    if not impl._AKPhoneStateHooked then
      local o_UAQUI = impl.UpdateArtQualityUI
      impl.UpdateArtQualityUI = function(self, a, b)
        if not self or not self.UIRoot then
          return
        end
        if o_UAQUI then
          pcall(function() o_UAQUI(self, a, b) end)
        end
        pcall(function()
          if self.UIRoot.TextBlock_quality then
            if type(self.UIRoot.TextBlock_quality.SetText) == "function" and self.UIRoot.TextBlock_quality._akText ~= dragon_text then
              self.UIRoot.TextBlock_quality:SetText(dragon_text)
              self.UIRoot.TextBlock_quality._akText = dragon_text
            end
            if type(self.UIRoot.TextBlock_quality.SetColorAndOpacity) == "function" and self.UIRoot.TextBlock_quality._akCol ~= true then
              self.UIRoot.TextBlock_quality:SetColorAndOpacity(make_slate_color(0, 1, 0, 1))
              self.UIRoot.TextBlock_quality._akCol = true
            end
          end
          apply_ingame_bid_hour_watermark(false)
        end)
      end

      local o_TRBI = impl.TickRefreshBatteryInfo
      impl.TickRefreshBatteryInfo = function(self)
        if not self or not self.UIRoot then
          return
        end
        if o_TRBI then
          pcall(function() o_TRBI(self) end)
        end
        pcall(function()
          if self.UIRoot.ProgressBar_Battery and type(self.UIRoot.ProgressBar_Battery.SetFillColorAndOpacity) == "function" then
            self.UIRoot.ProgressBar_Battery:SetFillColorAndOpacity(make_color(0.9, 0, 1, 1))
          end
          apply_ingame_bid_hour_watermark(false)
        end)
      end

      local o_SPT = impl.SetPingText
      impl.SetPingText = function(self, ping, bLostNet)
        if not self or not self.UIRoot then
          return
        end
        if o_SPT then
          pcall(function() o_SPT(self, ping, bLostNet) end)
        end
        pcall(function()
          if self.UIRoot.TextBlock_Ping and type(self.UIRoot.TextBlock_Ping.SetColorAndOpacity) == "function" then
            self.UIRoot.TextBlock_Ping:SetColorAndOpacity(make_slate_color(1, 0, 0.6, 1))
          end
          apply_ingame_bid_hour_watermark(false)
        end)
      end

      impl._AKPhoneStateHooked = true
    end
    hooked_any = true
  end

  start_watermark_timer()

  if hooked_any then
    mark_hook("Watermark")
  end
  return hooked_any
end

_G.PhoneStateTextChanger = _G.PhoneStateTextChanger or {
  SetText = function(text)
    if text then
      AKMOD.CONFIG.WATERMARK_TEXT = tostring(text)
      apply_ingame_bid_hour_watermark(true)
    end
  end,
  GetText = function()
    return tostring(AKMOD.CONFIG.WATERMARK_TEXT or "WeWeLola")
  end,
}

-- =========================
-- Orkestrasi Hook & Entry Loader
-- =========================
local HOOK_LIST = {
  { name = "VersionAndClient", fn = hook_version_and_client },
  { name = "Gokuba", fn = hook_gokuba_module },
  { name = "SecurityTargets", fn = hook_security_targets },
  { name = "BasicDataAll", fn = hook_basic_data_all },
  { name = "LoginAndTss", fn = hook_login_and_tss },
  { name = "LobbyHandler", fn = hook_lobby_handler },
  { name = "CrewSafety", fn = hook_crew_safety },
  { name = "GameplayCallbacks", fn = hook_gameplay_callbacks },
  { name = "NetUtil", fn = hook_net_util },
  { name = "SubsystemsAndReports", fn = hook_subsystems_and_reports },
  { name = "LogsAndDebug", fn = hook_logs_and_debug },
  { name = "Watermark", fn = hook_lobby_and_phone_watermark },
}

local function run_hooks()
  local ok_cnt, fail_cnt = 0, 0
  for _, item in ipairs(HOOK_LIST) do
    local ok, res = pcall(item.fn)
    if ok and res == true then
      ok_cnt = ok_cnt + 1
    else
      fail_cnt = fail_cnt + 1
    end
  end
  pcall(hook_combat_verification)
  return ok_cnt, fail_cnt
end

local function set_bypass_enabled(enabled)
  local allowed = check_access_allowed()
  if enabled and not allowed then
    AKMOD._bypassOn = false
    return false
  end
  AKMOD._bypassOn = (enabled == true)
  if AKMOD._bypassOn then
    pcall(run_hooks)
  end
  log_debug("Bypass state:", tostring(AKMOD._bypassOn))
  return true
end

local function install()
  pcall(sync_online_config)

  local allowed, reason = check_access_allowed()
  if not allowed then
    log_debug("Install blocked:", reason)
    return false
  end

  if AKMOD.CONFIG.AUTO_ENABLE_BYPASS then
    AKMOD._bypassOn = true
  end

  local ok_cnt, fail_cnt = run_hooks()
  AKMOD._installed = true
  log_debug("Install run -> active:", ok_cnt, "pending:", fail_cnt, "bypass:", tostring(AKMOD._bypassOn))

  if not AKMOD._activeAlertShown then
    AKMOD._activeAlertShown = true
    pcall(AK_TriggerActiveAlert, false)
  end

  schedule_loop(tonumber(AKMOD.CONFIG.HEARTBEAT_SEC) or 10.0, function()
    if os.time() - (AKMOD._onlineState.lastSync or 0) >= (tonumber(AKMOD.CONFIG.ONLINE_SYNC_INTERVAL) or 30.0) then
      pcall(sync_online_config)
    end
    if check_access_allowed() then
      pcall(run_hooks)
    else
      set_bypass_enabled(false)
    end
  end)

  return true
end

local function get_status()
  local count = 0
  for _ in pairs(AKMOD._hooked) do
    count = count + 1
  end
  local expired = (_G.__AK_EXPIRED == true) or AK_IsExpired()
  return {
    loadedCount = AKMOD._loadedCount,
    installed = AKMOD._installed,
    expired = expired,
    hookCount = count,
    bypassOn = (AKMOD._bypassOn == true),
    onlineStatus = AKMOD._onlineState.lastStatus,
    lastSync = AKMOD._onlineState.lastSync,
  }
end

local function run_from_loader(opts)
  if type(opts) == "table" then
    for k, v in pairs(opts) do
      AKMOD.CONFIG[k] = v
    end
  end
  local ok = pcall(install)
  schedule_once(tonumber(AKMOD.CONFIG.SAFE_STARTUP_DELAY) or 5.0, install)
  return ok and AKMOD or nil
end

if _G.GokubaLogic then
  _G.GokubaLogic.ForwardFeature = stub_zero_arr
  _G.GokubaLogic.InitGokubaLogic = stub_noop
end

_G.AKMOD = AKMOD
_G.CONFIG = AKMOD.CONFIG
_G.Install = install
_G.RunFromLoader = run_from_loader
_G.SetBypass = set_bypass_enabled
_G.IsBypassEnabled = function() return AKMOD._bypassOn == true end
_G.SyncOnline = sync_online_config
_G.EnableDebug = function() AKMOD.CONFIG.DEBUG = true end
_G.DisableDebug = function() AKMOD.CONFIG.DEBUG = false end
_G.Status = get_status
_G.AK_IsExpired = AK_IsExpired
_G.AK_FormatExpireDate = AK_FormatExpireDate
_G.AK_Popup = AK_Popup

if type(_G.AKMOD_ON_LOAD) == "function" then
  pcall(_G.AKMOD_ON_LOAD, AKMOD)
end

if _G.__AK_EXPIRED or AK_IsExpired() then
  AK_StartExpiredLoop()
else
  pcall(install)
  schedule_once(tonumber(AKMOD.CONFIG.SAFE_STARTUP_DELAY) or 5.0, install)
end

return AKMOD