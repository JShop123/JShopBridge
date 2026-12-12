if JShop.framework ~= 'esx' then return end

local found = GetResourceState('es_extended')
if found ~= 'started' and found ~= 'starting' then return end

ESX = exports['es_extended']:getSharedObject()

function JShop.getCore()
    return ESX
end

function JShop.getPlayer(source)
    return ESX.GetPlayerFromId(source)
end

function JShop.getIdentifier(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    return xPlayer and xPlayer.identifier or nil
end

function JShop.getName(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    return xPlayer and xPlayer.getName() or GetPlayerName(source)
end

function JShop.getGroup(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not xPlayer.job then return nil, 0 end
    return xPlayer.job.name, xPlayer.job.grade
end

function JShop.hasGroup(source, filter)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not xPlayer.job then return false end
    local fType = type(filter)

    if fType == 'string' then
        if xPlayer.job.name == filter then
            return xPlayer.job.name, xPlayer.job.grade
        end
    elseif fType == 'table' then
        local tableType = table.type(filter)
        if tableType == 'hash' then
            local grade = filter[xPlayer.job.name]
            if grade and grade <= xPlayer.job.grade then
                return xPlayer.job.name, xPlayer.job.grade
            end
        elseif tableType == 'array' then
            for i = 1, #filter do
                if xPlayer.job.name == filter[i] then
                    return xPlayer.job.name, xPlayer.job.grade
                end
            end
        end
    end
    return false
end

function JShop.isAdmin(source, customGroups)
    if source == 0 then return true end
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end

    local playerGroup = xPlayer.getGroup()
    local allowed = JShop.getAdminGroups(customGroups)

    for i = 1, #allowed do
        local grp = allowed[i]
        if playerGroup == grp or IsPlayerAceAllowed(source, grp) or IsPlayerAceAllowed(source, 'group.' .. grp) then
            return true
        end
    end
    return false
end

local function mapAccount(account)
    if account == 'cash' then return 'money' end
    return account or 'money'
end

function JShop.getMoney(source, account)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return 0 end
    local acc = xPlayer.getAccount(mapAccount(account))
    return acc and acc.money or 0
end

function JShop.addMoney(source, account, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    xPlayer.addAccountMoney(mapAccount(account), tonumber(amount) or 0)
    return true
end

function JShop.removeMoney(source, account, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    amount = tonumber(amount) or 0
    if JShop.getMoney(source, account) < amount then return false end
    xPlayer.removeAccountMoney(mapAccount(account), amount)
    return true
end

function JShop.registerUsableItem(itemName, cb)
    ESX.RegisterUsableItem(itemName, function(source, item, itemData)
        local normalized = type(itemData) == 'table' and itemData or (type(item) == 'table' and item or {})
        normalized.name = normalized.name or itemName
        normalized.metadata = normalized.metadata or normalized.info or {}
        cb(source, normalized)
    end)
end

function JShop.getItemCount(source, itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return 0 end
    local item = xPlayer.getInventoryItem(itemName)
    return item and item.count or 0
end

function JShop.hasItem(source, itemName, count)
    return JShop.getItemCount(source, itemName) >= (count or 1)
end

function JShop.addItem(source, itemName, count)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    xPlayer.addInventoryItem(itemName, count or 1)
    return true
end

function JShop.removeItem(source, itemName, count)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    xPlayer.removeInventoryItem(itemName, count or 1)
    return true
end

function JShop.getStatusMultiplier()
    return 10000
end

function JShop.modifyStatus(source, typeName, action, value)
    value = tonumber(value) or 0
    local esxType = typeName == 'thirst' and 'drink' or typeName

    if action == 'remove' then
        TriggerClientEvent('esx_status:remove', source, esxType, value)
    elseif action == 'add' then
        TriggerClientEvent('esx_status:add', source, esxType, value)
    elseif action == 'set' then
        TriggerClientEvent('esx_status:set', source, esxType, value)
    end
end

function JShop.setStatus(source, typeName, value)
    JShop.modifyStatus(source, typeName, 'set', value)
end

function JShop.addStatus(source, typeName, value)
    JShop.modifyStatus(source, typeName, 'add', value)
end

function JShop.removeStatus(source, typeName, value)
    JShop.modifyStatus(source, typeName, 'remove', value)
end

function JShop.getItem(source, itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return nil end
    local item = xPlayer.getInventoryItem(itemName)
    if not item or (item.count or 0) <= 0 then return nil end
    return {
        name = item.name,
        count = item.count,
        slot = nil,
        metadata = {}
    }
end