function JShop.playSound3D(soundId, soundFile, coords, distance, volume, loop, target)
    if not JShop.audioSystem or not soundFile then return end

    local id = tostring(soundId or ('jshop_sfx_' .. os.time()))
    local maxDist = tonumber(distance) or 10.0
    local vol = tonumber(volume) or 0.5
    local recipient = target or -1

    if JShop.audioSystem == 'xsound' then
        exports.xsound:PlayUrlPos(recipient, id, soundFile, vol, coords, loop == true)
        exports.xsound:Distance(recipient, id, maxDist)
        return id
    end

    TriggerClientEvent('JShopBridge:audio:play3D', recipient, id, soundFile, coords, maxDist, vol, loop == true)
    return id
end

function JShop.playSound(target, soundId, soundFile, volume, loop)
    if not JShop.audioSystem or not soundFile then return end

    local id = tostring(soundId or ('jshop_sfx_' .. os.time()))
    local vol = tonumber(volume) or 0.5
    local recipient = target or -1

    if JShop.audioSystem == 'xsound' then
        exports.xsound:PlayUrl(recipient, id, soundFile, vol, loop == true)
        return id
    end

    TriggerClientEvent('JShopBridge:audio:play', recipient, id, soundFile, vol, loop == true)
    return id
end

function JShop.stopSound(soundId, target)
    if not JShop.audioSystem or not soundId then return end

    local id = tostring(soundId)
    local recipient = target or -1

    if JShop.audioSystem == 'xsound' then
        exports.xsound:Destroy(recipient, id)
        return
    end

    TriggerClientEvent('JShopBridge:audio:stop', recipient, id)
end

function JShop.setSoundVolume(soundId, volume, target)
    if JShop.audioSystem ~= 'xsound' or not soundId then return end
    exports.xsound:setVolume(target or -1, tostring(soundId), tonumber(volume) or 0.5)
end

function JShop.updateSoundPos(soundId, coords, target)
    if JShop.audioSystem ~= 'xsound' or not soundId or not coords then return end
    exports.xsound:Position(target or -1, tostring(soundId), coords)
end