JShop = exports['JShopBridge']:getSharedObject()

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == 'JShopBridge' then
        JShop = exports['JShopBridge']:getSharedObject()
    end
end)

if not IsDuplicityVersion() then
    AddEventHandler('JShopBridge:playerLoaded', function(playerData)
        JShop.playerLoaded = true
        JShop.playerData = playerData or {}
    end)

    AddEventHandler('JShopBridge:onPlayerLogout', function()
        JShop.playerLoaded = false
        JShop.playerData = {}
    end)

    AddEventHandler('JShopBridge:setPlayerData', function(playerData)
        JShop.playerData = playerData or {}
    end)
end