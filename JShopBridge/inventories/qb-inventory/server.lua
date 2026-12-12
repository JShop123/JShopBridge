if JShop.inventorySystem ~= 'qb-inventory' and JShop.inventorySystem ~= 'ps-inventory' then return end

local invName = JShop.inventorySystem
local found = GetResourceState(invName)
if found ~= 'started' and found ~= 'starting' then return end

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
