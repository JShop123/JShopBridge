local ESXObj, QBObj

local validTypes = {
    success = true,
    error = true,
    inform = true,
    info = true,
    warning = true,
    primary = true
}

local function getESX()
    if not ESXObj and GetResourceState('es_extended') == 'started' then
        ESXObj = exports['es_extended']:getSharedObject()
    end
    return ESXObj
end

local function getQB()
    if not QBObj and GetResourceState('qb-core') == 'started' then
        QBObj = exports['qb-core']:GetCoreObject()
    end
    return QBObj
end

local function parseNotifyArgs(arg1, arg2, arg3)
    local title = Config.DefaultNotifyTitle or 'Info'
    local msg = ''
    local nType = 'inform'

    if arg3 ~= nil then
        title = tostring(arg1)
        msg = tostring(arg2)
        nType = tostring(arg3)
    elseif arg2 ~= nil then
        if validTypes[arg1] then
            nType = arg1
            msg = tostring(arg2)
        elseif validTypes[arg2] then
            msg = tostring(arg1)
            nType = arg2
        else
            title = tostring(arg1)
            msg = tostring(arg2)
        end
    else
        msg = tostring(arg1)
    end

    if nType == 'info' then
        nType = 'inform'
    end

    return title, msg, nType
end

local function callCustomNotify(title, msg, nType)
    if type(Config.CustomNotify) ~= 'function' then
        return false
    end

    local ok = pcall(function()
        Config.CustomNotify(title, msg, nType, 'client')
    end)

    return ok == true
end

function JShop.notify(arg1, arg2, arg3)
    if arg1 == nil and arg2 == nil and arg3 == nil then return end

    local title, msg, nType = parseNotifyArgs(arg1, arg2, arg3)
    local pref = Config.Notify or 'auto'
    local shown = false

    if pref == 'custom' then
        shown = callCustomNotify(title, msg, nType)
    end

    if not shown and pref == 'ox' and GetResourceState('ox_lib') == 'started' then
        lib.notify({ title = title, description = msg, type = nType })
        shown = true
    end

    if not shown and (pref == 'esx' or (pref == 'auto' and JShop.framework == 'esx')) then
        local esx = getESX()
        if esx and esx.ShowNotification then
            esx.ShowNotification(msg)
            shown = true
        end
    end

    if not shown and (pref == 'qbox' or (pref == 'auto' and JShop.framework == 'qbox')) then
        if GetResourceState('qbx_core') == 'started' then
            local qbxType = (nType == 'inform') and 'primary' or nType
            exports.qbx_core:Notify(msg, qbxType)
            shown = true
        end
    end

    if not shown and (pref == 'qb' or (pref == 'auto' and JShop.framework == 'qb')) then
        local qb = getQB()
        if qb and qb.Functions and qb.Functions.Notify then
            local qbType = (nType == 'inform') and 'primary' or nType
            qb.Functions.Notify(msg, qbType)
            shown = true
        end
    end

    if not shown and GetResourceState('ox_lib') == 'started' then
        lib.notify({ title = title, description = msg, type = nType })
    end
end

JShop.showNotification = JShop.notify

RegisterNetEvent('JShopBridge:notify', function(...)
    JShop.notify(...)
end)