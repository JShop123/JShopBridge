function JShop.getAdminGroups(customGroups)
    if type(customGroups) == 'table' then
        if JShop.framework and customGroups[JShop.framework] then
            return customGroups[JShop.framework]
        elseif JShop.framework == 'qbox' and customGroups.qb then
            return customGroups.qb
        elseif #customGroups > 0 then
            return customGroups
        end
    end

    if Config.AdminGroups then
        if JShop.framework and Config.AdminGroups[JShop.framework] then
            return Config.AdminGroups[JShop.framework]
        elseif JShop.framework == 'qbox' and Config.AdminGroups.qb then
            return Config.AdminGroups.qb
        end
    end

    return { 'admin', 'superadmin', 'god', 'owner' }
end

function JShop.loadJSON(filePath, defaultData, resourceName)
    local res = resourceName or GetInvokingResource() or GetCurrentResourceName()
    local file = LoadResourceFile(res, filePath)

    if not file or file == '' then
        local data = defaultData or {}
        local encoded = json.encode(data, { indent = true })
        SaveResourceFile(res, filePath, encoded, #encoded)
        return data
    end

    local ok, result = pcall(json.decode, file)
    return ok and result or (defaultData or {})
end

function JShop.saveJSON(filePath, data, resourceName)
    local res = resourceName or GetInvokingResource() or GetCurrentResourceName()
    local encoded = json.encode(data or {}, { indent = true })
    SaveResourceFile(res, filePath, encoded, #encoded)
end