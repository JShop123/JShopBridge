local function extractInteractName(soundFile)
    local name = tostring(soundFile or '')
    name = name:match('([^/\\]+)$') or name
    name = name:gsub('%.[%w]+$', '')
    return name
end

function JShop.playSound3D(soundId, soundFile, coords, distance, volume, loop)
    if not JShop.audioSystem or not soundFile then return end

    local id = tostring(soundId or ('jshop_sfx_' .. GetGameTimer()))
    local maxDist = tonumber(distance) or 10.0
    local vol = tonumber(volume) or 0.5
    local pos = coords or GetEntityCoords(PlayerPedId())

    if JShop.audioSystem == 'xsound' then
        if exports.xsound:soundExists(id) then
            exports.xsound:Destroy(id)
        end
        exports.xsound:PlayUrlPos(id, soundFile, vol, pos, loop == true)
        exports.xsound:Distance(id, maxDist)
        return id
    end

    if JShop.audioSystem == 'interact-sound' then
        local myCoords = GetEntityCoords(PlayerPedId())
        local targetPos = vector3(pos.x, pos.y, pos.z)
        local dist = #(myCoords - targetPos)
        if dist <= maxDist then
            local scaledVol = vol * (1.0 - (dist / maxDist))
            if scaledVol > 0.01 then
                TriggerEvent('InteractSound_CL:PlayOnOne', extractInteractName(soundFile), scaledVol)
            end
        end
        return id
    end
end

function JShop.playSound(soundId, soundFile, volume, loop)
    if not JShop.audioSystem or not soundFile then return end

    local id = tostring(soundId or ('jshop_sfx_' .. GetGameTimer()))
    local vol = tonumber(volume) or 0.5

    if JShop.audioSystem == 'xsound' then
        if exports.xsound:soundExists(id) then
            exports.xsound:Destroy(id)
        end
        exports.xsound:PlayUrl(id, soundFile, vol, loop == true)
        return id
    end

    if JShop.audioSystem == 'interact-sound' then
        TriggerEvent('InteractSound_CL:PlayOnOne', extractInteractName(soundFile), vol)
        return id
    end
end

function JShop.stopSound(soundId)
    if not JShop.audioSystem or not soundId then return end

    if JShop.audioSystem == 'xsound' then
        local id = tostring(soundId)
        if exports.xsound:soundExists(id) then
            exports.xsound:Destroy(id)
        end
    end
end

function JShop.setSoundVolume(soundId, volume)
    if JShop.audioSystem ~= 'xsound' or not soundId then return end
    local id = tostring(soundId)
    if exports.xsound:soundExists(id) then
        exports.xsound:setVolume(id, tonumber(volume) or 0.5)
    end
end

function JShop.updateSoundPos(soundId, coords)
    if JShop.audioSystem ~= 'xsound' or not soundId or not coords then return end
    local id = tostring(soundId)
    if exports.xsound:soundExists(id) then
        exports.xsound:Position(id, coords)
    end
end

RegisterNetEvent('JShopBridge:audio:play3D', function(soundId, soundFile, coords, distance, volume, loop)
    JShop.playSound3D(soundId, soundFile, coords, distance, volume, loop)
end)

RegisterNetEvent('JShopBridge:audio:play', function(soundId, soundFile, volume, loop)
    JShop.playSound(soundId, soundFile, volume, loop)
end)

RegisterNetEvent('JShopBridge:audio:stop', function(soundId)
    JShop.stopSound(soundId)
end)

RegisterNetEvent('JShopBridge:audio:setVolume', function(soundId, volume)
    JShop.setSoundVolume(soundId, volume)
end)

RegisterNetEvent('JShopBridge:audio:updatePos', function(soundId, coords)
    JShop.updateSoundPos(soundId, coords)
end)