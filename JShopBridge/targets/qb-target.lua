if JShop.targetSystem ~= 'qb-target' then return end

local found = GetResourceState('qb-target')
if found ~= 'started' and found ~= 'starting' then return end

local function convertOptions(options)
    local newOptions = {}
    local maxDistance = 2.0

    for i = 1, #options do
        local option = options[i]
        local entry = {
            icon = option.icon,
            label = option.label,
            job = option.groups or option.job,
            canInteract = option.canInteract,
            item = option.item
        }

        if option.distance and option.distance > maxDistance then
            maxDistance = option.distance
        end

        if option.onSelect then
            local cb = option.onSelect
            entry.action = function(entity)
                cb({ entity = entity })
            end
        elseif option.action then
            entry.action = option.action
        elseif option.serverEvent then
            entry.type = 'server'
            entry.event = option.serverEvent
            entry.args = option.args
        elseif option.event then
            entry.type = option.type or 'client'
            entry.event = option.event
            entry.args = option.args
        end

        newOptions[#newOptions + 1] = entry
    end

    return newOptions, maxDistance
end

local function extractLabels(options)
    local labels = {}
    for i = 1, #options do
        if options[i].label then
            labels[#labels + 1] = options[i].label
        end
    end
    return labels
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
    local identifier = compatibilityIdentifier or GenerateTargetIdentifier('boxZone', invokingResource)
    local currentOptions, optDist = convertOptions(options)

    exports['qb-target']:AddBoxZone(identifier, coords, size.x, size.y, {
        name = identifier,
        heading = heading or 0.0,
        debugPoly = debug or Config.Debug or false,
        minZ = coords.z - (size.z / 2),
        maxZ = coords.z + (size.z / 2)
    }, {
        options = currentOptions,
        distance = distance or optDist
    })

    SaveTargetOptions('boxZone', invokingResource, identifier, currentOptions)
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
    local identifier = compatibilityIdentifier or GenerateTargetIdentifier('sphereZone', invokingResource)
    local currentOptions, optDist = convertOptions(options)

    exports['qb-target']:AddCircleZone(identifier, coords, radius or 1.5, {
        name = identifier,
        debugPoly = debug or Config.Debug or false,
        useZ = true
    }, {
        options = currentOptions,
        distance = optDist
    })

    SaveTargetOptions('sphereZone', invokingResource, identifier, currentOptions)
    return identifier
end

function JShop.target.addLocalEntity(entities, options)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = GenerateTargetIdentifier('localEntity', invokingResource)
    local currentOptions, optDist = convertOptions(options)

    exports['qb-target']:AddTargetEntity(entities, {
        options = currentOptions,
        distance = optDist
    })

    SaveTargetOptions('localEntity', invokingResource, identifier, currentOptions, { entities = entities })
    return 'localEntity_' .. identifier
end

function JShop.target.removeLocalEntity(entities, labels)
    exports['qb-target']:RemoveTargetEntity(entities, labels)
end

function JShop.target.player(data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = 'player_' .. GenerateTargetIdentifier('player', invokingResource)
    local currentOptions, optDist = convertOptions(data.options)

    exports['qb-target']:AddGlobalPlayer({
        options = currentOptions,
        distance = data.distance or optDist
    })

    SaveTargetOptions('player', invokingResource, identifier, currentOptions)
    return identifier
end

function JShop.target.vehicle(data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = 'vehicle_' .. GenerateTargetIdentifier('vehicle', invokingResource)
    local currentOptions, optDist = convertOptions(data.options)

    exports['qb-target']:AddGlobalVehicle({
        options = currentOptions,
        distance = data.distance or optDist
    })

    SaveTargetOptions('vehicle', invokingResource, identifier, currentOptions)
    return identifier
end

function JShop.target.model(models, data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = 'model_' .. GenerateTargetIdentifier('model', invokingResource)
    local currentOptions, optDist = convertOptions(data.options)

    exports['qb-target']:AddTargetModel(models, {
        options = currentOptions,
        distance = data.distance or optDist
    })

    SaveTargetOptions('model', invokingResource, identifier, currentOptions, { models = models })
    return identifier
end

function JShop.target.bone(bones, data)
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local identifier = 'bone_' .. GenerateTargetIdentifier('bone', invokingResource)
    local currentOptions, optDist = convertOptions(data.options)

    exports['qb-target']:AddTargetBone(bones, {
        options = currentOptions,
        distance = data.distance or optDist
    })

    SaveTargetOptions('bone', invokingResource, identifier, currentOptions, { bones = bones })
    return identifier
end

function JShop.target.removeTarget(id)
    if not id then return end
    local invokingResource = GetInvokingResource() or GetCurrentResourceName()
    local targetType

    if type(id) == 'string' then
        if string.sub(id, 1, 7) == 'player_' then
            targetType = 'player'
            local target = FindActiveTarget(targetType, invokingResource, id)
            if target then exports['qb-target']:RemoveGlobalPlayer(extractLabels(target.options)) end
        elseif string.sub(id, 1, 8) == 'vehicle_' then
            targetType = 'vehicle'
            local target = FindActiveTarget(targetType, invokingResource, id)
            if target then exports['qb-target']:RemoveGlobalVehicle(extractLabels(target.options)) end
        elseif string.sub(id, 1, 6) == 'model_' then
            targetType = 'model'
            local target = FindActiveTarget(targetType, invokingResource, id)
            if target then exports['qb-target']:RemoveTargetModel(target.models, extractLabels(target.options)) end
        elseif string.sub(id, 1, 5) == 'bone_' then
            targetType = 'bone'
            local target = FindActiveTarget(targetType, invokingResource, id)
            if target then exports['qb-target']:RemoveTargetBone(target.bones, extractLabels(target.options)) end
        else
            exports['qb-target']:RemoveZone(id)
        end
    else
        exports['qb-target']:RemoveZone(id)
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
    return JShop.target.addBoxZone(coords, data.heading, vec3(width, length, z), data.distance, options, identifier, data.debug)
end

function JShop.target.removeZone(id)
    if not id then return end
    JShop.target.removeTarget(id)
end

function JShop.target.disable(bool)
    return exports['qb-target']:AllowTargeting(not bool)
end

function JShop.disableTarget(bool)
    return exports['qb-target']:AllowTargeting(not bool)
end

AddEventHandler('onResourceStop', function(resource)
    for targetType, targets in pairs(ActiveTargets) do
        local targetData = targets[resource]
        if targetData then
            for i = 1, #targetData do
                local target = targetData[i]
                local labels = extractLabels(target.options or {})

                if targetType == 'player' then
                    exports['qb-target']:RemoveGlobalPlayer(labels)
                elseif targetType == 'vehicle' then
                    exports['qb-target']:RemoveGlobalVehicle(labels)
                elseif targetType == 'model' then
                    exports['qb-target']:RemoveTargetModel(target.models, labels)
                elseif targetType == 'bone' then
                    exports['qb-target']:RemoveTargetBone(target.bones, labels)
                elseif targetType == 'localEntity' then
                    exports['qb-target']:RemoveTargetEntity(target.entities, labels)
                else
                    exports['qb-target']:RemoveZone(target.identifier)
                end
            end
            ActiveTargets[targetType][resource] = nil
        end
    end
end)