local textUIOpen = false
local currentText = nil

function JShop.showTextUI(text, options)
    if not text then return end
    local pref = Config.TextUI or 'ox'
    currentText = text
    textUIOpen = true

    if pref == 'custom' and type(Config.CustomShowTextUI) == 'function' then
        Config.CustomShowTextUI(text, options)
        return
    end

    if pref == 'qb' and GetResourceState('qb-core') == 'started' then
        local pos = (options and options.position == 'right-center') and 'right' or 'left'
        exports['qb-core']:DrawText(text, pos)
        return
    end

    if pref == 'esx' and GetResourceState('esx_textui') == 'started' then
        exports['esx_textui']:TextUI(text)
        return
    end

    lib.showTextUI(text, options)
end

function JShop.hideTextUI()
    local pref = Config.TextUI or 'ox'
    textUIOpen = false
    currentText = nil

    if pref == 'custom' and type(Config.CustomHideTextUI) == 'function' then
        Config.CustomHideTextUI()
        return
    end

    if pref == 'qb' and GetResourceState('qb-core') == 'started' then
        exports['qb-core']:HideText()
        return
    end

    if pref == 'esx' and GetResourceState('esx_textui') == 'started' then
        exports['esx_textui']:HideUI()
        return
    end

    lib.hideTextUI()
end

function JShop.isTextUIOpen()
    if (Config.TextUI or 'ox') == 'ox' then
        return lib.isTextUIOpen()
    end
    return textUIOpen, currentText
end