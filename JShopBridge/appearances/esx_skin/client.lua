if JShop.Appearance ~= 'esx_skin' then return end

local cachedSkin = nil

local function getESX()
    if GetResourceState('es_extended') == 'started' then
        return exports['es_extended']:getSharedObject()
    end
    return nil
end

function JShop.ApplyClothing(outfit)
    local ped = PlayerPedId()

    TriggerEvent('skinchanger:getSkin', function(skin)
        cachedSkin = skin
    end)

    Wait(100)

    if outfit.model then
        local model = joaat(outfit.model)
        if GetEntityModel(ped) ~= model then
            RequestModel(model)
            while not HasModelLoaded(model) do Wait(0) end
            SetPlayerModel(PlayerId(), model)
            SetModelAsNoLongerNeeded(model)
            ped = PlayerPedId()
            Wait(150)
        end
    end

    if outfit.components then
        for i = 1, #outfit.components do
            local comp = outfit.components[i]
            SetPedComponentVariation(ped, comp.component_id, comp.drawable, comp.texture or 0, 0)
        end
    end

    if outfit.props then
        for i = 1, #outfit.props do
            local prop = outfit.props[i]
            if prop.drawable == -1 then
                ClearPedProp(ped, prop.prop_id)
            else
                SetPedPropIndex(ped, prop.prop_id, prop.drawable, prop.texture or 0, true)
            end
        end
    end
end

function JShop.RefreshClothing()
    if cachedSkin then
        TriggerEvent('skinchanger:loadSkin', cachedSkin)
        cachedSkin = nil
        return
    end

    local ESX = getESX()
    if ESX and ESX.TriggerServerCallback then
        ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
            if skin then
                TriggerEvent('skinchanger:loadSkin', skin)
            end
        end)
    end
end