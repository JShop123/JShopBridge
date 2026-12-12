if JShop.Appearance ~= 'qb-clothing' then return end

local componentMap = {
    [1] = 'mask',
    [3] = 'arms',
    [4] = 'pants',
    [5] = 'bag',
    [6] = 'shoes',
    [7] = 'accessory',
    [8] = 't-shirt',
    [9] = 'vest',
    [10] = 'decals',
    [11] = 'torso2'
}

local propMap = {
    [0] = 'hat',
    [1] = 'glass',
    [2] = 'ear',
    [6] = 'watch',
    [7] = 'bracelet'
}

function JShop.ApplyClothing(outfit)
    local ped = PlayerPedId()

    if outfit.model then
        local model = joaat(outfit.model)
        if GetEntityModel(ped) ~= model then
            RequestModel(model)
            while not HasModelLoaded(model) do Wait(0) end
            SetPlayerModel(PlayerId(), model)
            SetModelAsNoLongerNeeded(model)
            Wait(150)
        end
    end

    local outfitData = {}

    if outfit.components then
        for i = 1, #outfit.components do
            local comp = outfit.components[i]
            local key = componentMap[comp.component_id]
            if key then
                outfitData[key] = { item = comp.drawable, texture = comp.texture or 0 }
            end
        end
    end

    if outfit.props then
        for i = 1, #outfit.props do
            local prop = outfit.props[i]
            local key = propMap[prop.prop_id]
            if key then
                outfitData[key] = { item = prop.drawable, texture = prop.texture or 0 }
            end
        end
    end

    TriggerEvent('qb-clothing:client:loadOutfit', { outfitData = outfitData })
end

function JShop.RefreshClothing()
    TriggerServerEvent('qb-clothes:loadPlayerSkin')
    TriggerServerEvent('qb-clothing:loadPlayerSkin')
end