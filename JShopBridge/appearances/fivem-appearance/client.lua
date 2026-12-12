if JShop.Appearance ~= 'illenium-appearance' then return end

local cachedAppearance = nil

function JShop.ApplyClothing(outfit)
    local ped = PlayerPedId()
    cachedAppearance = exports['illenium-appearance']:getPedAppearance(ped)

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
        exports['illenium-appearance']:setPedComponents(ped, outfit.components)
    end

    if outfit.props then
        exports['illenium-appearance']:setPedProps(ped, outfit.props)
    end
end

function JShop.RefreshClothing()
    if cachedAppearance then
        exports['illenium-appearance']:setPlayerAppearance(cachedAppearance)
        cachedAppearance = nil
        return
    end

    TriggerEvent('illenium-appearance:client:reloadSkin')
end