if JShop.inventorySystem ~= 'ox_inventory' then return end

local found = GetResourceState('ox_inventory')
if found ~= 'started' and found ~= 'starting' then return end

function JShop.getItemCount(source, itemName, metadata)
    return exports.ox_inventory:GetItemCount(source, itemName, metadata) or 0
end

function JShop.hasItem(source, itemName, count, metadata)
    return JShop.getItemCount(source, itemName, metadata) >= (count or 1)
end

function JShop.addItem(source, itemName, count, metadata, slot)
    return exports.ox_inventory:AddItem(source, itemName, count or 1, metadata, slot)
end

function JShop.removeItem(source, itemName, count, slot, metadata)
    return exports.ox_inventory:RemoveItem(source, itemName, count or 1, metadata, slot)
end

function JShop.setItemMetadata(source, slot, metadata)
    if not slot then return false end
    exports.ox_inventory:SetMetadata(source, slot, metadata)
    return true
end

function JShop.getItem(source, itemName, metadata)
    local item = exports.ox_inventory:GetSlotWithItem(source, itemName, metadata)
    if not item then return nil end
    return {
        name = item.name,
        count = item.count or 1,
        slot = item.slot,
        metadata = item.metadata or {}
    }
end