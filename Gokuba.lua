local function AKMOD_INSTALL()
    local function SafeHook(moduleName, funcName, hookFunc)
        pcall(function()
            local mod = package.loaded[moduleName] or (type(_G[moduleName]) == "table" and _G[moduleName])
            if mod and type(mod[funcName]) == "function" then
                mod[funcName] = hookFunc
            end
        end)
    end

    pcall(function()
        local LobbyHandler = package.loaded["client.network.Protocol.LobbyHandler"] or _G.LobbyHandler
        if not LobbyHandler then return end

        LobbyHandler.on_posidon_update_ntf = function(res_list)
        end

        LobbyHandler.on_on_hades_update_ntf = function(check_list)
            pcall(function()
                local magic = "7vu#CH5aJjs1Jjj5"
                local packed_chk_list = slua.LuaArchiverEncode(LuaStateWrapper, {})
                local encrypt_data = Client.Tea2Encrypt(packed_chk_list, magic)
                if LobbyHandler.send_on_hades_update_rsp then
                    LobbyHandler.send_on_hades_update_rsp(encrypt_data)
                end
            end)
        end

        LobbyHandler.on_on_zeus_update_ntf = function(check_list, reason)
            pcall(function()
                local magic = "7vu#CH5aJjs1Jjj5"
                local packed_chk_list = slua.LuaArchiverEncode(LuaStateWrapper, {})
                local encrypt_data = Client.Tea2Encrypt(packed_chk_list, magic)
                if LobbyHandler.send_on_zeus_update_rsp then
                    LobbyHandler.send_on_zeus_update_rsp(encrypt_data, reason)
                end
            end)
        end
    end)

    pcall(function()
        local login_module = package.loaded["client.logic.login.login_module"] or _G.login_module
        if login_module then
            login_module.PakMonitorStart = function(self, EnableMode)
            end
        end
    end)

    pcall(function()
        if _G.Tss then
            _G.Tss.GetUserTag4Lua = function() return "" end
            _G.Tss.GetDeviceFeature = function() return "VALID_DEVICE" end
            _G.Tss.EigenArrayObfuscationVerify = function() return "VALID" end
            _G.Tss.SendEigeninfoData = function() return 0 end
            _G.Tss.SaveSendEigeninfoCode = function() end
        end

        local GokubaLogic = package.loaded["GameLua.Mod.BaseMod.Client.Security.Gokuba"] or _G.GokubaLogic
        if GokubaLogic then
            GokubaLogic.ForwardFeature = function()
                local tbResult = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 }
                local net = _G.NetUtil
                if net and net.SendPkg then
                    net.SendPkg("battle_client_sync_allstar_auth_check_result_req", tbResult)
                end
            end
        end

        local crew_safety = package.loaded["client.slua.umg.complaint.crew_safety_detection_base"] or _G.crew_safety_detection_base
        if crew_safety then
            crew_safety.PerformCheckWithObfuscation = function(self)
                if self and self.SendCheckResult then
                    self:SendCheckResult("SAFE_OBFUSCATION")
                end
            end
            crew_safety.PerformCheckWithoutObfuscation = function(self)
                if self and self.SendCheckResult then
                    self:SendCheckResult({ [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0 })
                end
            end
        end
    end)

    pcall(function()
        local GC = _G.GameplayCallbacks
        if GC then
            local DoNothing = function() end
            GC.ReportPlayerIP = DoNothing
            GC.SendClientStats = DoNothing
            GC.ReportPlayerFramePingRecord = DoNothing
            GC.OnDSConnectionSaturated = DoNothing
            GC.ReportDSNetSaturation = DoNothing
            GC.ReportNetContinuousSaturate = DoNothing
            GC.ReportDSNetRate = DoNothing
            GC.SendDSErrorLogToLobby = DoNothing
            GC.SendDSHawkEyePatrolLogToLobby = DoNothing

            GC.SendTssSdkAntiDataToLobby = function(GameID, Uid, Data, DataLen, NetworkStatus)
                local net = _G.NetUtil
                if net and net.SendPacket then
                    local safeFlow = { ErrorCode = 0, ReportLog = 0 }
                    net.SendPacket("on_tss_sdk_anti_data", Uid, "", 0, NetworkStatus, safeFlow)
                end
            end
        end

        local net = _G.NetUtil
        if net and not net._AKHooked then
            local orig_SendPacket = net.SendPacket
            local orig_SendPkg = net.SendPkg
            local Blacklist = {
                ["report_unrealnet_exception"] = true,
                ["report_dh_calc_key_error"] = true,
                ["report_client_net_continuous_saturate"] = true,
                ["report_player_ip"] = true,
                ["report_unrealnet_clientstats"] = true,
                ["shutdown_after_error"] = true,
            }

            if type(orig_SendPacket) == "function" then
                net.SendPacket = function(msgName, ...)
                    if Blacklist[msgName] then return nil end
                    return orig_SendPacket(msgName, ...)
                end
            end

            if type(orig_SendPkg) == "function" then
                net.SendPkg = function(msgName, ...)
                    if Blacklist[msgName] then return nil end
                    return orig_SendPkg(msgName, ...)
                end
            end

            net._AKHooked = true
        end
    end)

    pcall(function()
        local puffer_common = package.loaded["client.slua.logic.download.puffer.logic_puffer_common"] or _G.logic_puffer_common
        if puffer_common then
            puffer_common._GetKickOutList = function()
                return {}
            end

            puffer_common.HandleKickOutList = function(hashList)
                return
            end
        end
    end)
end

AKMOD_INSTALL()

pcall(function()
    local ticker = package.loaded["common.time_ticker"]
    if not ticker then
        local ok, mod = pcall(require, "common.time_ticker")
        if ok then
            ticker = mod
        end
    end
    if ticker and type(ticker.AddTimerLoop) == "function" then
        ticker.AddTimerLoop(0, function()
            pcall(AKMOD_INSTALL)
        end, -1, 5.0)
    end
end)
