if JShop.targetSystem ~= 'ox_target' then return end

local found = GetResourceState('ox_target')
if found ~= 'started' and found ~= 'starting' then return end

local function convertOptions(options, identifier, targetType)
    local newOptions = {}
    for i = 1, #options do
        local option = options[i]
        local entry = {
            name = option.name or (targetType .. '_' .. tostring(identifier) .. '_' .. i),
            groups = option.groups or option.job or false,
            distance = option.distance
        }
        for k, v in pairs(option) do
            entry[k] = v
        end
        newOptions[#newOptions + 1] = entry
    end
    return newOptions
end

function JShop.target.addBoxZone(coords, heading, size, distance, options, compatibilityIdentifier, debug)
    if type(coords) == 'table' and coords.coords then
        local data = coords
        coords = data.coords
        heading = data.heading or data.rotation or 0.0
        size = data.size or vec3(2.0, 2.0, 2.0)
        distance = data.distance
        options = data.options
        compatibilityIdentifier = data.name
        debug = data.debug
    end

    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier

    if compatibilityIdentifier then
        identifier = exports.ox_target:addBoxZone({
            name = compatibilityIdentifier,
            coords = coords,
            size = size,
            rotation = heading or 0.0,
            debug = debug or Config.Debug or false,
            options = options
        })
    else
        identifier = exports.ox_target:addBoxZone({
            coords = coords,
            size = size,
            rotation = heading or 0.0,
            debug = debug or Config.Debug or false,
            options = options
        })
    end

    SaveTargetOptions('boxZone', invokingResource, identifier, options)
    return identifier
end

function JShop.target.addSphereZone(coords, radius, options, compatibilityIdentifier, debug)
    if type(coords) == 'table' and coords.coords then
        local data = coords
        coords = data.coords
        radius = data.radius or 1.5
        options = data.options
        compatibilityIdentifier = data.name
        debug = data.debug
    end

    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local zoneData = {
        coords = coords,
        radius = radius or 1.5,
        debug = debug or Config.Debug or false,
        options = options
    }

    if compatibilityIdentifier then
        zoneData.name = compatibilityIdentifier
    end

    local identifier = exports.ox_target:addSphereZone(zoneData)
    SaveTargetOptions('sphereZone', invokingResource, identifier, options)
    return identifier
end

function JShop.target.addLocalEntity(entities, options)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = GenerateTargetIdentifier('localEntity', invokingResource)
    local currentOptions = convertOptions(options, identifier, 'localEntity')

    exports.ox_target:addLocalEntity(entities, currentOptions)
    SaveTargetOptions('localEntity', invokingResource, identifier, currentOptions, { entities = entities })
    return 'localEntity_' .. identifier
end

function JShop.target.removeLocalEntity(entities, optionNames)
    exports.ox_target:removeLocalEntity(entities, optionNames)
end

function JShop.target.player(data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = GenerateTargetIdentifier('player', invokingResource)
    local currentOptions = convertOptions(data.options, identifier, 'player')

    SaveTargetOptions('player', invokingResource, 'player_' .. identifier, currentOptions)
    exports.ox_target:addGlobalPlayer(currentOptions)
    return 'player_' .. identifier
end

function JShop.target.vehicle(data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = GenerateTargetIdentifier('vehicle', invokingResource)
    local currentOptions = convertOptions(data.options, identifier, 'vehicle')

    SaveTargetOptions('vehicle', invokingResource, 'vehicle_' .. identifier, currentOptions)
    exports.ox_target:addGlobalVehicle(currentOptions)
    return 'vehicle_' .. identifier
end

function JShop.target.model(models, data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = GenerateTargetIdentifier('model', invokingResource)
    local currentOptions = convertOptions(data.options, identifier, 'model')

    SaveTargetOptions('model', invokingResource, 'model_' .. identifier, currentOptions, { models = models })
    exports.ox_target:addModel(models, currentOptions)
    return 'model_' .. identifier
end

function JShop.target.bone(bones, data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = GenerateTargetIdentifier('bone', invokingResource)
    local currentOptions = convertOptions(data.options, identifier, 'bone')

    for i = 1, #currentOptions do
        currentOptions[i].bones = bones
    end

    SaveTargetOptions('bone', invokingResource, 'bone_' .. identifier, currentOptions)
    exports.ox_target:addGlobalVehicle(currentOptions)
    return 'bone_' .. identifier
end

function JShop.target.removeTarget(id)
    if not id then return end
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local targetType

    if type(id) == 'string' then
        if string.sub(id, 1, 7) == 'player_' then
            targetType = 'player'
            local target = FindActiveTarget(targetType, invokingResource, id)
            local names = {}
            if target then
                for i = 1, #target.options do names[#names + 1] = target.options[i].name end
            end
            exports.ox_target:removeGlobalPlayer(#names > 0 and names or id)
        elseif string.sub(id, 1, 8) == 'vehicle_' then
            targetType = 'vehicle'
            local target = FindActiveTarget(targetType, invokingResource, id)
            local names = {}
            if target then
                for i = 1, #target.options do names[#names + 1] = target.options[i].name end
            end
            exports.ox_target:removeGlobalVehicle(#names > 0 and names or id)
        elseif string.sub(id, 1, 6) == 'model_' then
            targetType = 'model'
            local target = FindActiveTarget(targetType, invokingResource, id)
            if target then
                local names = {}
                for i = 1, #target.options do names[#names + 1] = target.options[i].name end
                exports.ox_target:removeModel(target.models, names)
            end
        elseif string.sub(id, 1, 5) == 'bone_' then
            targetType = 'bone'
            local target = FindActiveTarget(targetType, invokingResource, id)
            local names = {}
            if target then
                for i = 1, #target.options do names[#names + 1] = target.options[i].name end
            end
            exports.ox_target:removeGlobalVehicle(#names > 0 and names or id)
        else
            exports.ox_target:removeZone(id)
        end
    else
        exports.ox_target:removeZone(id)
    end

    if targetType then
        RemoveActiveTarget(targetType, invokingResource, id)
    else
        RemoveActiveTarget('boxZone', invokingResource, id)
        RemoveActiveTarget('sphereZone', invokingResource, id)
    end
end

function JShop.target.boxZone(identifier, coords, width, length, data)
    local options = data.options
    local z = coords.z - data.minZ + data.maxZ
    return JShop.target.addBoxZone(coords, data.heading, vec3(width, length, z), nil, options, identifier, data.debug)
end

function JShop.target.removeZone(id)
    if not id then return end
    JShop.target.removeTarget(id)
end

function JShop.target.disable(bool)
    return exports.ox_target:disableTargeting(bool)
end

function JShop.disableTarget(bool)
    return exports.ox_target:disableTargeting(bool)
end

AddEventHandler('onResourceStop', function(resource)
    for targetType, targets in pairs(ActiveTargets) do
        local targetData = targets[resource]
        if targetData then
            for i = 1, #targetData do
                local target = targetData[i]
                local names = {}
                if target.options then
                    for j = 1, #target.options do
                        if target.options[j].name then
                            names[#names + 1] = target.options[j].name
                        end
                    end
                end

                if targetType == 'player' then
                    exports.ox_target:removeGlobalPlayer(names)
                elseif targetType == 'vehicle' or targetType == 'bone' then
                    exports.ox_target:removeGlobalVehicle(names)
                elseif targetType == 'model' then
                    exports.ox_target:removeModel(target.models, names)
                elseif targetType == 'localEntity' then
                    exports.ox_target:removeLocalEntity(target.entities, names)
                else
                    exports.ox_target:removeZone(target.identifier)
                end
            end
            ActiveTargets[targetType][resource] = nil
        end
    end
end)