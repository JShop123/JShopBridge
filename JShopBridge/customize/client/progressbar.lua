local isProgressActive = false

local function runQBProgress(data)
    local p = promise.new()
    local disable = data.disable or {}
    local anim = data.anim and {
        animDict = data.anim.dict,
        anim = data.anim.clip,
        flags = data.anim.flag or 49
    } or {}

    local prop = {}
    if data.prop and data.prop.model then
        prop = {
            model = data.prop.model,
            bone = data.prop.bone or 18905,
            coords = data.prop.pos or vec3(0.0, 0.0, 0.0),
            rotation = data.prop.rot or vec3(0.0, 0.0, 0.0)
        }
    end

    local controlDisables = {
        disableMovement = disable.move == true,
        disableCarMovement = disable.car == true,
        disableMouse = disable.mouse == true,
        disableCombat = disable.combat == true
    }

    if GetResourceState('progressbar') == 'started' then
        exports['progressbar']:Progress({
            name = data.name or 'jshop_progress',
            duration = data.duration or 5000,
            label = data.label or '',
            useWhileDead = data.useWhileDead or false,
            canCancel = data.canCancel or false,
            controlDisables = controlDisables,
            animation = anim,
            prop = prop
        }, function(cancelled)
            p:resolve(not cancelled)
        end)
    else
        local qb = exports['qb-core']:GetCoreObject()
        qb.Functions.Progressbar(
            data.name or 'jshop_progress',
            data.label or '',
            data.duration or 5000,
            data.useWhileDead or false,
            data.canCancel or false,
            controlDisables,
            anim,
            prop,
            {},
            function() p:resolve(true) end,
            function() p:resolve(false) end
        )
    end

    return Citizen.Await(p)
end

local function runESXProgress(data)
    local p = promise.new()
    local disable = data.disable or {}
    local anim = data.anim and {
        type = 'anim',
        dict = data.anim.dict,
        lib = data.anim.clip
    } or nil

    exports['esx_progressbar']:Progressbar(data.label or '', data.duration or 5000, {
        FreezePlayer = disable.move == true,
        animation = anim,
        onFinish = function() p:resolve(true) end,
        onCancel = function() p:resolve(false) end
    })

    return Citizen.Await(p)
end

function JShop.progressBar(data)
    if type(data) ~= 'table' then return false end

    local pref = Config.ProgressBar or 'ox'
    isProgressActive = true
    local completed = false

    if pref == 'custom' and type(Config.CustomProgressBar) == 'function' then
        completed = Config.CustomProgressBar(data) == true
    elseif pref == 'qb' and (GetResourceState('progressbar') == 'started' or GetResourceState('qb-core') == 'started') then
        completed = runQBProgress(data)
    elseif pref == 'esx' and GetResourceState('esx_progressbar') == 'started' then
        completed = runESXProgress(data)
    else
        local style = data.type or Config.ProgressBarType or 'bar'
        if style == 'circle' then
            completed = lib.progressCircle(data)
        else
            completed = lib.progressBar(data)
        end
    end

    isProgressActive = false
    return completed
end

function JShop.cancelProgressBar()
    local pref = Config.ProgressBar or 'ox'
    if pref == 'ox' and lib.progressActive() then
        lib.cancelProgress()
    elseif pref == 'esx' and GetResourceState('esx_progressbar') == 'started' then
        exports['esx_progressbar']:CancelProgressbar()
    elseif pref == 'qb' and GetResourceState('progressbar') == 'started' then
        TriggerEvent('progressbar:client:cancel')
    end
    isProgressActive = false
end

function JShop.progressActive()
    if (Config.ProgressBar or 'ox') == 'ox' then
        return lib.progressActive()
    end
    return isProgressActive
end