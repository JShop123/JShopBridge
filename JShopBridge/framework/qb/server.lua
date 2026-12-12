if JShop.framework ~= 'qb' and JShop.framework ~= 'qbox' then return end

local qboxState = GetResourceState('qbx_core')
local qbState = GetResourceState('qb-core')
local isQbox = qboxState == 'started' or qboxState == 'starting'
local hasQB = qbState == 'started' or qbState == 'starting'

if not isQbox and not hasQB then return end

QBCore = hasQB and exports['qb-core']:GetCoreObject() or nil

local needsDefaults = {
    hunger = 100,
    thirst = 100
}

function JShop.getCore()
    if isQbox then
        return exports.qbx_core
    end
    return QBCore
end

function JShop.getPlayer(source)
    if isQbox then
        return exports.qbx_core:GetPlayer(source)
    end
    return QBCore and QBCore.Functions.GetPlayer(source) or nil
end

function JShop.getIdentifier(source)
    local player = JShop.getPlayer(source)
    return player and player.PlayerData and player.PlayerData.citizenid or nil
end

function JShop.getName(source)
    local player = JShop.getPlayer(source)
    if player and player.PlayerData and player.PlayerData.charinfo then
        local info = player.PlayerData.charinfo
        return ('%s %s'):format(info.firstname or '', info.lastname or '')
    end
    return GetPlayerName(source)
end

function JShop.getGroup(source)
    local player = JShop.getPlayer(source)
    if not player or not player.PlayerData or not player.PlayerData.job then return nil, 0 end
    local job = player.PlayerData.job
    local gradeLevel = type(job.grade) == 'table' and job.grade.level or (job.grade or 0)
    return job.name, gradeLevel
end

function JShop.hasGroup(source, filter)
    local jobName, gradeLevel = JShop.getGroup(source)
    if not jobName then return false end
    local fType = type(filter)

    if fType == 'string' then
        if jobName == filter then
            return jobName, gradeLevel
        end
    elseif fType == 'table' then
        local tableType = table.type(filter)
        if tableType == 'hash' then
            local grade = filter[jobName]
            if grade and grade <= gradeLevel then
                return jobName, gradeLevel
            end
        elseif tableType == 'array' then
            for i = 1, #filter do
                if jobName == filter[i] then
                    return jobName, gradeLevel
                end
            end
        end
    end
    return false
end

function JShop.isAdmin(source, customGroups)
    if source == 0 then return true end
    local allowed = JShop.getAdminGroups(customGroups)

    for i = 1, #allowed do
        local grp = allowed[i]
        if IsPlayerAceAllowed(source, grp) or IsPlayerAceAllowed(source, 'group.' .. grp) then
            return true
        end
        if QBCore and QBCore.Functions.HasPermission(source, grp) then
            return true
        end
    end
    return false
end

local function mapAccount(account)
    if account == 'money' then return 'cash' end
    return account or 'cash'
end

function JShop.getMoney(source, account)
    local player = JShop.getPlayer(source)
    if not player then return 0 end
    return player.Functions.GetMoney(mapAccount(account)) or 0
end

function JShop.addMoney(source, account, amount, reason)
    local player = JShop.getPlayer(source)
    if not player then return false end
    return player.Functions.AddMoney(mapAccount(account), tonumber(amount) or 0, reason or 'jshop-bridge')
end

function JShop.removeMoney(source, account, amount, reason)
    local player = JShop.getPlayer(source)
    if not player then return false end
    return player.Functions.RemoveMoney(mapAccount(account), tonumber(amount) or 0, reason or 'jshop-bridge')
end

function JShop.registerUsableItem(itemName, cb)
    local handler = function(source, item)
        local normalized = type(item) == 'table' and item or {}
        normalized.name = normalized.name or itemName
        normalized.metadata = normalized.metadata or normalized.info or {}
        cb(source, normalized)
    end

    if isQbox then
        exports.qbx_core:CreateUseableItem(itemName, handler)
    elseif QBCore then
        QBCore.Functions.CreateUseableItem(itemName, handler)
    end
end

function JShop.getItemCount(source, itemName)
    local player = JShop.getPlayer(source)
    if not player then return 0 end
    local item = player.Functions.GetItemByName(itemName)
    return item and (item.amount or item.count or 0) or 0
end

function JShop.hasItem(source, itemName, count)
    return JShop.getItemCount(source, itemName) >= (count or 1)
end

function JShop.addItem(source, itemName, count, metadata, slot)
    local player = JShop.getPlayer(source)
    if not player then return false end
    local ok = player.Functions.AddItem(itemName, count or 1, slot, metadata)
    if ok and QBCore and QBCore.Shared and QBCore.Shared.Items[itemName] then
        TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[itemName], 'add', count or 1)
    end
    return ok
end

function JShop.removeItem(source, itemName, count, slot)
    local player = JShop.getPlayer(source)
    if not player then return false end
    local ok = player.Functions.RemoveItem(itemName, count or 1, slot)
    if ok and QBCore and QBCore.Shared and QBCore.Shared.Items[itemName] then
        TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[itemName], 'remove', count or 1)
    end
    return ok
end

function JShop.setItemMetadata(source, slot, metadata)
    local player = JShop.getPlayer(source)
    if not player or not slot or not player.PlayerData or not player.PlayerData.items then return false end
    local item = player.PlayerData.items[slot]
    if not item then return false end
    item.info = metadata
    player.Functions.SetInventory(player.PlayerData.items)
    return true
end

function JShop.getStatusMultiplier()
    return 1
end

function JShop.getStatus(source, typeName, defaultVal)
    local player = JShop.getPlayer(source)
    local meta = player and player.PlayerData and player.PlayerData.metadata
    local raw = meta and meta[typeName]
    if raw ~= nil then
        return tonumber(raw) or 0
    end
    return defaultVal or needsDefaults[typeName] or 0
end

function JShop.modifyStatus(source, typeName, action, value)
    local player = JShop.getPlayer(source)
    if not player or not player.PlayerData then return end

    value = tonumber(value) or 0
    local metaData = player.PlayerData.metadata or {}
    local current = tonumber(metaData[typeName])
    if current == nil then
        current = needsDefaults[typeName] or 0
    end

    local newVal = current
    if action == 'add' then
        newVal = current + value
    elseif action == 'remove' then
        newVal = current - value
    elseif action == 'set' then
        newVal = value
    end

    newVal = math.max(0, math.min(100, newVal))
    player.Functions.SetMetaData(typeName, newVal)
    Player(source).state:set(typeName, newVal, true)

    if typeName == 'hunger' or typeName == 'thirst' then
        local hunger = tonumber(player.PlayerData.metadata.hunger) or 100
        local thirst = tonumber(player.PlayerData.metadata.thirst) or 100
        TriggerClientEvent('hud:client:UpdateNeeds', source, hunger, thirst)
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
    local player = JShop.getPlayer(source)
    if not player then return nil end
    local item = player.Functions.GetItemByName(itemName)
    if not item then return nil end
    return {
        name = item.name,
        count = item.amount or item.count or 1,
        slot = item.slot,
        metadata = item.info or item.metadata or {}
    }
end

function JShop.setItemMetadata(source, slot, metadata)
    local player = JShop.getPlayer(source)
    if not player or not slot or not player.PlayerData or not player.PlayerData.items then return false end
    local item = player.PlayerData.items[slot]
    if not item then return false end
    item.info = metadata
    player.Functions.SetInventory(player.PlayerData.items, true)
    return true
end