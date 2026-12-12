JShop = exports['JShopBridge']:getSharedObject()

local function attachLocalHelpers()
    if IsDuplicityVersion() then
        local currentRes = GetCurrentResourceName()

        function JShop.loadJSON(filePath, defaultData)
            local file = LoadResourceFile(currentRes, filePath)
            if not file or file == '' then
                local data = defaultData or {}
                local encoded = json.encode(data, { indent = true })
                SaveResourceFile(currentRes, filePath, encoded, -1)
                return data
            end

            local ok, result = pcall(json.decode, file)
            return ok and result or (defaultData or {})
        end

        function JShop.saveJSON(filePath, data)
            local encoded = json.encode(data or {}, { indent = true })
            local saved = SaveResourceFile(currentRes, filePath, encoded, -1)
            if not saved then
                print(('^1[%s] Failed to save %s. Check that the folder exists and is writable.^0'):format(currentRes, filePath))
            end
            return saved
        end
    end
end

attachLocalHelpers()

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == 'JShopBridge' then
        JShop = exports['JShopBridge']:getSharedObject()
        attachLocalHelpers()
    end
end)

if not IsDuplicityVersion() then
    AddEventHandler('JShopBridge:playerLoaded', function(playerData)
        JShop.playerLoaded = true
        JShop.playerData = playerData or {}
    end)

    AddEventHandler('JShopBridge:onPlayerLogout', function()
        JShop.playerLoaded = false
        JShop.playerData = {}
    end)

    AddEventHandler('JShopBridge:setPlayerData', function(playerData)
        JShop.playerData = playerData or {}
    end)
end