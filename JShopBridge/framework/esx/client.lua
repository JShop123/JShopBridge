if JShop.framework ~= 'esx' then return end

local found = GetResourceState('es_extended')
if found ~= 'started' and found ~= 'starting' then return end

ESX = exports['es_extended']:getSharedObject()
JShop.playerLoaded = (ESX.IsPlayerLoaded and ESX.IsPlayerLoaded()) or ESX.PlayerLoaded or false
JShop.playerData = JShop.playerLoaded and ESX.GetPlayerData() or {}

function JShop.getCore()
    return ESX
end

function JShop.getPlayerData()
    local data = ESX.GetPlayerData()
    if data and next(data) then
        JShop.playerData = data
    end
    return JShop.playerData
end

function JShop.isPlayerLoaded()
    return JShop.playerLoaded or (ESX.IsPlayerLoaded and ESX.IsPlayerLoaded()) or ESX.PlayerLoaded or false
end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    SwitchHandler('isLoggedIn', xPlayer)
end)

AddEventHandler('esx:onPlayerSpawn', function(noAnim)
    if type(noAnim) ~= 'boolean' then noAnim = false end
    JShop.isDead = false
    TriggerEvent('JShopBridge:onPlayerSpawn', noAnim)
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    SwitchHandler('isLoggedOut')
end)

RegisterNetEvent('esx:setJob', function(job)
    SwitchHandler('setJob', job)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName or not JShop.isPlayerLoaded() then return end
    SwitchHandler('start', ESX.GetPlayerData())
end)

AddEventHandler('esx:setPlayerData', function(key, value)
    if GetInvokingResource() ~= 'es_extended' then return end
    SwitchHandler('esx:setPlayerData', { key = key, value = value })
end)

function JShop.serverCallback(name, cb, ...)
    lib.callback(name, false, cb, ...)
end

function JShop.awaitServerCallback(name, ...)
    return lib.callback.await(name, false, ...)
end

function JShop.registerCallback(name, fn)
    lib.callback.register(name, function(...)
        local results = nil
        local cb = function(...)
            results = { ... }
        end
        local ok, ret = pcall(function(...)
            return table.pack(fn(nil, cb, ...))
        end, ...)
        if not ok then
            error(ret)
        end
        if results then
            return table.unpack(results)
        end
        if ret and ret.n then
            return table.unpack(ret, 1, ret.n)
        end
    end)
end

function JShop.hasGroup(filter)
    local pData = JShop.getPlayerData()
    if not pData or not pData.job then return false end
    local fType = type(filter)

    if fType == 'string' then
        if pData.job.name == filter then
            return pData.job.name, pData.job.grade
        end
    elseif fType == 'table' then
        local tableType = table.type(filter)
        if tableType == 'hash' then
            local grade = filter[pData.job.name]
            if grade and grade <= pData.job.grade then
                return pData.job.name, pData.job.grade
            end
        elseif tableType == 'array' then
            for i = 1, #filter do
                if pData.job.name == filter[i] then
                    return pData.job.name, pData.job.grade
                end
            end
        end
    end
    return false
end

function JShop.getGroup()
    local pData = JShop.getPlayerData()
    if not pData or not pData.job then return nil, 0 end
    return pData.job.name, pData.job.grade
end

function JShop.isOnDuty()
    local pData = JShop.getPlayerData()
    if not pData or not pData.job then return false end
    return pData.job.name:sub(1, 3) ~= 'off'
end

function JShop.openBossMenu()
    local pData = JShop.getPlayerData()
    if not pData or not pData.job then return end
    TriggerEvent('esx_society:openBossMenu', pData.job.name, function() end, { wash = false })
end

function JShop.getGender()
    local pData = JShop.getPlayerData()
    if not pData or pData.sex == nil then return 'm' end
    return pData.sex
end

function JShop.isPlayerDead()
    return JShop.isDead
end

function JShop.isPlayerHandcuffed()
    return LocalPlayer.state.handcuffed or false
end

function JShop.getStatusMultiplier()
    return 10000
end

function JShop.getStatus(name, cb, defaultVal)
    local value = defaultVal or 0
    TriggerEvent('esx_status:getStatus', name, function(status)
        if status and status.val ~= nil then
            value = status.val / 10000
        end
    end)
    if cb then cb(value) end
    return value
end

function JShop.getStatusRaw(name, cb, defaultVal)
    local value = defaultVal or 0
    TriggerEvent('esx_status:getStatus', name, function(status)
        if status and status.val ~= nil then
            value = status.val
        end
    end)
    if cb then cb(value) end
    return value
end

function JShop.setStatus(name, value)
    TriggerEvent('esx_status:set', name, (tonumber(value) or 0) * 10000)
end

function JShop.addStatus(name, value)
    TriggerEvent('esx_status:add', name, (tonumber(value) or 0) * 10000)
end

function JShop.removeStatus(name, value)
    TriggerEvent('esx_status:remove', name, (tonumber(value) or 0) * 10000)
end

function JShop.refreshStatus()
    TriggerEvent('esx_status:updateColor')
end