function SwitchHandler(eventType, data)
    if eventType == 'isLoggedIn' then
        JShop.playerData = data or JShop.getPlayerData()
        JShop.playerLoaded = true
        TriggerEvent('JShopBridge:playerLoaded', JShop.playerData)
    elseif eventType == 'isLoggedOut' then
        JShop.playerLoaded = false
        JShop.playerData = {}
        TriggerEvent('JShopBridge:onPlayerLogout')
    elseif eventType == 'setJob' then
        JShop.playerData = JShop.playerData or {}
        JShop.playerData.job = data
        TriggerEvent('JShopBridge:setJob', data)
        TriggerEvent('JShopBridge:setPlayerData', JShop.playerData)
    elseif eventType == 'start' then
        JShop.playerData = data or JShop.getPlayerData()
        JShop.playerLoaded = true
        TriggerEvent('JShopBridge:playerLoaded', JShop.playerData)
    elseif eventType == 'esx:setPlayerData' then
        if data and data.key then
            JShop.playerData = JShop.playerData or {}
            JShop.playerData[data.key] = data.value
            TriggerEvent('JShopBridge:setPlayerData', JShop.playerData)
        end
    elseif eventType == 'qb:setPlayerData' then
        JShop.playerData = data or JShop.getPlayerData()
        TriggerEvent('JShopBridge:setPlayerData', JShop.playerData)
    end
end

AddEventHandler('gameEventTriggered', function(event, data)
    if event ~= 'CEventNetworkEntityDamage' then return end
    local playerPed = PlayerPedId()
    local victim, victimDied = data[1], data[4]
    if not IsPedAPlayer(victim) then return end

    if victimDied and NetworkGetPlayerIndexFromPed(victim) == PlayerId() and (IsPedDeadOrDying(victim, true) or IsPedFatallyInjured(victim)) then
        JShop.isDead = true
        TriggerEvent('JShopBridge:onPlayerDeath', {
            deathCause = GetPedCauseOfDeath(playerPed),
            victimCoords = GetEntityCoords(victim)
        })
    end
end)