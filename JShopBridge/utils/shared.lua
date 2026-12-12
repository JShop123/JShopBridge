JShop = {}
JShop.playerLoaded = false
JShop.playerData = {}
JShop.isDead = false

local resourceAliases = {
    ox = 'ox_target',
    qb = 'qb-target',
    InteractSound = 'interact-sound'
}

local function isResourceActive(name)
    local state = GetResourceState(name)
    return state == 'started' or state == 'starting'
end

local function detectResource(configured, candidates)
    if configured == false or configured == 'none' then
        return nil
    end

    if configured and configured ~= 'auto' then
        return resourceAliases[configured] or configured
    end

    for i = 1, #candidates do
        if isResourceActive(candidates[i]) then
            return candidates[i]
        end
    end

    return nil
end

local function detectFramework(configured)
    if configured and configured ~= 'auto' and configured ~= 'none' then
        return configured
    end

    if isResourceActive('qbx_core') then
        return 'qbox'
    elseif isResourceActive('es_extended') then
        return 'esx'
    elseif isResourceActive('qb-core') then
        return 'qb'
    end

    return nil
end

local function detectAudio(configured)
    if configured == false or configured == 'none' then
        return nil
    end

    if configured and configured ~= 'auto' then
        return resourceAliases[configured] or configured
    end

    if isResourceActive('xsound') then
        return 'xsound'
    elseif isResourceActive('interact-sound') or isResourceActive('InteractSound') then
        return 'interact-sound'
    end

    return nil
end

JShop.framework = detectFramework(Config.Framework)

JShop.inventorySystem = detectResource(Config.Inventory, {
    'ox_inventory',
    'qs-inventory',
    'qb-inventory',
    'ps-inventory'
}) or 'framework'

JShop.Appearance = detectResource(Config.Appearance, {
    'illenium-appearance',
    'fivem-appearance',
    'qb-clothing',
    'esx_skin'
})

JShop.targetSystem = detectResource(Config.Target, {
    'ox_target',
    'qb-target'
})

JShop.audioSystem = detectAudio(Config.Audio)

JShop.target = {
    addBoxZone = function() end,
    addSphereZone = function() end,
    addLocalEntity = function() end,
    removeLocalEntity = function() end,
    player = function() end,
    vehicle = function() end,
    model = function() end,
    bone = function() end,
    boxZone = function() end,
    removeTarget = function() end,
    removeZone = function() end,
    disable = function() end
}

function JShop.disableTarget() end

function JShop.DebugPrint(tag, ...)
    if not Config.Debug then return end
    local args = { ... }
    if #args == 0 then
        print(('^5[JShopBridge]^0 %s'):format(tostring(tag)))
        return
    end
    for i = 1, #args do
        args[i] = tostring(args[i])
    end
    print(('^3[DEBUG] [%s]^7 %s'):format(tostring(tag), table.concat(args, ' ')))
end

function JShop.getCore() return nil end
function JShop.getPlayer() return nil end
function JShop.getIdentifier() return nil end
function JShop.getName() return '' end
function JShop.getPlayerData() return JShop.playerData end
function JShop.isPlayerLoaded() return JShop.playerLoaded end
function JShop.serverCallback() end
function JShop.awaitServerCallback() end
function JShop.clientCallback() end
function JShop.awaitClientCallback() end
function JShop.registerCallback() end
function JShop.hasGroup() return false end
function JShop.getGroup() return nil, 0 end
function JShop.isAdmin() return false end
function JShop.getAdminGroups() return { 'group.admin' } end
function JShop.isOnDuty() return false end
function JShop.openBossMenu() end
function JShop.getGender() return 'm' end
function JShop.isPlayerDead() return JShop.isDead end
function JShop.isPlayerHandcuffed() return false end
function JShop.getMoney() return 0 end
function JShop.addMoney() return false end
function JShop.removeMoney() return false end
function JShop.hasItem() return false end
function JShop.getItemCount() return 0 end
function JShop.addItem() return false end
function JShop.removeItem() return false end
function JShop.setItemMetadata() return false end
function JShop.getItem() return nil end
function JShop.registerUsableItem() end
function JShop.getStatusMultiplier() return 1 end
function JShop.getStatus(_, cb, defaultVal)
    local val = defaultVal or 0
    if cb then cb(val) end
    return val
end
function JShop.getStatusRaw(_, cb, defaultVal)
    local val = defaultVal or 0
    if cb then cb(val) end
    return val
end
function JShop.setStatus() end
function JShop.addStatus() end
function JShop.removeStatus() end
function JShop.modifyStatus() end
function JShop.refreshStatus() end
function JShop.loadJSON(_, defaultData) return defaultData or {} end
function JShop.saveJSON() end
function JShop.ApplyClothing() end
function JShop.RefreshClothing() end
function JShop.notify() end
function JShop.showNotification() end
function JShop.progressBar() return true end
function JShop.cancelProgressBar() end
function JShop.progressActive() return false end
function JShop.showTextUI() end
function JShop.hideTextUI() end
function JShop.isTextUIOpen() return false end
function JShop.playSound3D() end
function JShop.playSound() end
function JShop.stopSound() end
function JShop.setSoundVolume() end
function JShop.updateSoundPos() end

exports('getSharedObject', function()
    return JShop
end)