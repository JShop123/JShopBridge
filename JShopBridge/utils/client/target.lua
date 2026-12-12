ActiveTargets = {}
local targetCounters = {}

function GenerateTargetIdentifier(targetType, resourceName)
    targetCounters[targetType] = (targetCounters[targetType] or 0) + 1
    return ('%s_%d'):format(resourceName, targetCounters[targetType])
end

function SaveTargetOptions(targetType, resourceName, identifier, options, extra)
    if not ActiveTargets[targetType] then
        ActiveTargets[targetType] = {}
    end

    if not ActiveTargets[targetType][resourceName] then
        ActiveTargets[targetType][resourceName] = {}
    end

    local entry = {
        identifier = identifier,
        options = options
    }

    if extra then
        for k, v in pairs(extra) do
            entry[k] = v
        end
    end

    ActiveTargets[targetType][resourceName][#ActiveTargets[targetType][resourceName] + 1] = entry
end

function FindActiveTarget(targetType, resourceName, identifier)
    local resourceTargets = ActiveTargets[targetType] and ActiveTargets[targetType][resourceName]
    if not resourceTargets then return nil end

    for i = 1, #resourceTargets do
        if resourceTargets[i].identifier == identifier then
            return resourceTargets[i], i
        end
    end

    return nil
end

function RemoveActiveTarget(targetType, resourceName, identifier)
    local resourceTargets = ActiveTargets[targetType] and ActiveTargets[targetType][resourceName]
    if not resourceTargets then return end

    for i = #resourceTargets, 1, -1 do
        if resourceTargets[i].identifier == identifier then
            table.remove(resourceTargets, i)
        end
    end
end