local versionUrl = 'https://raw.githubusercontent.com/JShop123/versions/refs/heads/main/versions.json'
local checkInterval = 60 * 60 * 1000

local function parseVersion(v)
    local clean = tostring(v or '0.0.0'):gsub('^v', '')
    local parts = {}
    for num in clean:gmatch('%d+') do
        parts[#parts + 1] = tonumber(num)
    end
    return parts, clean
end

local function isOutdated(localVer, remoteVer)
    local lParts = parseVersion(localVer)
    local rParts = parseVersion(remoteVer)
    local maxLen = math.max(#lParts, #rParts)

    for i = 1, maxLen do
        local l = lParts[i] or 0
        local r = rParts[i] or 0
        if r > l then return true end
        if r < l then return false end
    end

    return false
end

local function printOutdated(resourceName, localVersion, latestVersion, releaseNotes)
    print('^0')
    print('^1[UPDATE AVAILABLE]^0 ───────────────────────────────────────')
    print(('^0Resource:^3 %s^0'):format(resourceName))
    print(('^0Your Version:^1 %s^0'):format(localVersion))
    print(('^0Latest Version:^2 %s^0'):format(latestVersion))
    print('^0Release Notes:^0')
    print('^3------------------------------------------------------------^0')
    print(releaseNotes)
    print('^3------------------------------------------------------------^0')
    print('^1Get the latest version from Keymaster!^0')
    print('──────────────────────────────────────────────────────────────')
    print('^0')
end

function JShop.checkVersions()
    if Config.CheckVersion == false then return end

    PerformHttpRequest(versionUrl, function(code, data)
        if code ~= 200 or not data then
            print(('^3[JShopBridge] Version check skipped (HTTP %s).^0'):format(tostring(code)))
            return
        end

        local ok, versions = pcall(json.decode, data)
        if not ok or type(versions) ~= 'table' then return end

        local lowerMap = {}
        for repoName, info in pairs(versions) do
            lowerMap[string.lower(repoName)] = { name = repoName, info = info }
        end

        local checked = {}
        local totalResources = GetNumResources()

        for i = 0, totalResources - 1 do
            local resName = GetResourceByFindIndex(i)
            if resName and GetResourceState(resName) == 'started' then
                local metaName = GetResourceMetadata(resName, 'name', 0)
                local match = lowerMap[string.lower(resName)] or (metaName and lowerMap[string.lower(metaName)])

                if match and not checked[match.name] then
                    checked[match.name] = true

                    local rawLocal = GetResourceMetadata(resName, 'version', 0) or '0.0.0'
                    local _, localVersion = parseVersion(rawLocal)
                    local _, latestVersion = parseVersion(match.info.version)
                    local releaseNotes = match.info.notes or 'No release notes provided.'

                    if isOutdated(localVersion, latestVersion) then
                        printOutdated(match.name, localVersion, latestVersion, releaseNotes)
                    else
                        print(('^2[INFO]^0 [%s] is up to date (^2v%s^0)'):format(match.name, localVersion))
                    end
                end
            end
        end
    end, 'GET', '', { ['User-Agent'] = 'JShopVersionChecker' })
end

CreateThread(function()
    Wait(5000)
    JShop.checkVersions()
end)