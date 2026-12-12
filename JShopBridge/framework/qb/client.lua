if JShop.framework ~= 'qb' and JShop.framework ~= 'qbox' then return end

local qboxState = GetResourceState('qbx_core')
local qbState = GetResourceState('qb-core')
local isQbox = qboxState == 'started' or qboxState == 'starting'
local hasQB = qbState == 'started' or qbState == 'starting'

if not isQbox and not hasQB then return end

QBCore = hasQB and exports['qb-core']:GetCoreObject() or nil

local function fetchPlayerData()
    if isQbox then
        local ok, data = pcall(function()
            return exports.qbx_core:GetPlayerData()
        end)
        if ok and data then return data end
    end
    if QBCore then
        return QBCore.Functions.GetPlayerData() or {}
    end
    return {}
end

JShop.playerData = fetchPlayerData()
JShop.playerLoaded = (JShop.playerData and JShop.playerData.citizenid ~= nil) or LocalPlayer.state.isLoggedIn or false

function JShop.getCore()
    if isQbox then
        return exports.qbx_core
    end
    return QBCore
end

function JShop.getPlayerData()
    local data = fetchPlayerData()
    if data and next(data) then
        JShop.playerData = data
    end
    return JShop.playerData
end

function JShop.isPlayerLoaded()
    if JShop.playerLoaded then return true end
    local data = fetchPlayerData()
    return (data and data.citizenid ~= nil) or LocalPlayer.state.isLoggedIn or false
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    JShop.isDead = false
    SwitchHandler('isLoggedIn', fetchPlayerData())
    TriggerEvent('JShopBridge:onPlayerSpawn', false)
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    SwitchHandler('isLoggedOut')
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    SwitchHandler('setJob', job)
end)

RegisterNetEvent('QBCore:Player:SetPlayerData', function(val)
    SwitchHandler('qb:setPlayerData', val)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    local pData = fetchPlayerData()
    if pData and pData.citizenid then
        SwitchHandler('start', pData)
    end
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
    local gradeLevel = type(pData.job.grade) == 'table' and pData.job.grade.level or (pData.job.grade or 0)
    local fType = type(filter)

    if fType == 'string' then
        if pData.job.name == filter then
            return pData.job.name, gradeLevel
        end
    elseif fType == 'table' then
        local tableType = table.type(filter)
        if tableType == 'hash' then
            local grade = filter[pData.job.name]
            if grade and grade <= gradeLevel then
                return pData.job.name, gradeLevel
            end
        elseif tableType == 'array' then
            for i = 1, #filter do
                if pData.job.name == filter[i] then
                    return pData.job.name, gradeLevel
                end
            end
        end
    end
    return false
end

function JShop.getGroup()
    local pData = JShop.getPlayerData()
    if not pData or not pData.job then return nil, 0 end
    local gradeLevel = type(pData.job.grade) == 'table' and pData.job.grade.level or (pData.job.grade or 0)
    return pData.job.name, gradeLevel
end

function JShop.isOnDuty()
    local pData = JShop.getPlayerData()
    if not pData or not pData.job then return false end
    return pData.job.onduty == true
end

function JShop.openBossMenu()
    TriggerEvent('qb-bossmenu:client:OpenMenu')
end

function JShop.getGender()
    local pData = JShop.getPlayerData()
    if not pData or not pData.charinfo then return 'm' end
    return pData.charinfo.gender == 1 and 'f' or 'm'
end

function JShop.isPlayerDead()
    local pData = JShop.getPlayerData()
    local meta = pData and pData.metadata
    if meta and (meta.isdead or meta.inlaststand) then
        return true
    end
    return JShop.isDead
end

function JShop.isPlayerHandcuffed()
    local pData = JShop.getPlayerData()
    local meta = pData and pData.metadata
    return (meta and meta.ishandcuffed) or LocalPlayer.state.handcuffed or false
end

function JShop.getStatusMultiplier()
    return 1
end

function JShop.getStatus(name, cb, defaultVal)
    local pData = JShop.getPlayerData()
    local raw = pData and pData.metadata and pData.metadata[name]
    local value = raw ~= nil and (tonumber(raw) or 0) or (defaultVal or 0)
    if cb then cb(value) end
    return value
end

function JShop.getStatusRaw(name, cb, defaultVal)
    return JShop.getStatus(name, cb, defaultVal)
end

function JShop.setStatus(name, value)
    local pData = JShop.getPlayerData()
    if pData and pData.metadata then
        pData.metadata[name] = tonumber(value) or 0
    end
end

function JShop.addStatus(name, value)
    local pData = JShop.getPlayerData()
    if pData and pData.metadata then
        local current = tonumber(pData.metadata[name]) or 0
        pData.metadata[name] = math.min(100, current + (tonumber(value) or 0))
    end
end

function JShop.removeStatus(name, value)
    local pData = JShop.getPlayerData()
    if pData and pData.metadata then
        local current = tonumber(pData.metadata[name]) or 0
        pData.metadata[name] = math.max(0, current - (tonumber(value) or 0))
    end
end

function JShop.refreshStatus() end