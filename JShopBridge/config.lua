Config = {}

--=========================================================================--
-- ⚙️ 1. GENERAL SETTINGS
--=========================================================================--

Config.Debug        = false -- Enables debug prints and target zone debug outlines across the bridge
Config.CheckVersion = true  -- Automatically checks for updates on all installed JShop scripts

--=========================================================================--
-- 🌍 2. CORE SYSTEMS & AUTO-DETECTION
--=========================================================================--
-- Leave set to 'auto' for automatic resource detection.
-- Change to a specific value only if you want to force a manual override.

-- Framework
-- Options: 'auto', 'esx', 'qb', 'qbox'
Config.Framework  = 'esx'

-- Inventory System
-- Options: 'auto', 'ox_inventory', 'qs-inventory', 'qb-inventory', 'ps-inventory', 'framework'
Config.Inventory  = 'ox_inventory'

-- Appearance / Clothing System
-- Options: 'auto', 'illenium-appearance', 'fivem-appearance', 'qb-clothing', 'esx_skin'
Config.Appearance = 'illenium-appearance'

-- Target System
-- Options: 'auto', 'ox_target', 'qb-target', or false (falls back to TextUI where supported)
Config.Target     = 'ox_target'

--=========================================================================--
-- 👑 3. ADMIN PERMISSIONS
--=========================================================================--
-- Default admin groups used when a JShop script does not define its own overrides.

Config.AdminGroups = {
    esx = {
        'admin',
        'superadmin',
        'owner'
    },
    qb = {
        'admin',
        'god',
        'owner'
    },
    qbox = {
        'admin',
        'god',
        'owner'
    }
}

--=========================================================================--
-- 🔔 4. NOTIFICATIONS
--=========================================================================--

-- Notification system
-- Options: 'auto' (uses framework native or ox_lib fallback), 'esx', 'qb', 'qbox', 'ox', 'custom'
Config.Notify             = 'auto'
Config.DefaultNotifyTitle = 'Info' -- Fallback title when no explicit title is provided

-- Custom notification handler (used when Config.Notify = 'custom')
Config.CustomNotify = function(title, message, nType, method)
    -- Example:
    -- exports['my_notify']:Alert(title, message, 5000, nType)
end

--=========================================================================--
-- ⏳ 5. PROGRESS BAR
--=========================================================================--

-- Progress bar system
-- Options: 'ox', 'qb', 'esx', 'custom'
Config.ProgressBar     = 'ox'
Config.ProgressBarType = 'bar' -- Style when Config.ProgressBar = 'ox' ('bar' or 'circle')

-- Custom progress bar handler (used when Config.ProgressBar = 'custom')
-- Must return true when completed or false if cancelled.
Config.CustomProgressBar = function(data)
    return lib.progressBar(data)
end

--=========================================================================--
-- 💬 6. TEXT UI
--=========================================================================--

-- TextUI system
-- Options: 'ox', 'qb', 'esx', 'custom'
Config.TextUI = 'ox'

-- Custom TextUI handlers (used when Config.TextUI = 'custom')
Config.CustomShowTextUI = function(text, options)
    lib.showTextUI(text, options)
end

Config.CustomHideTextUI = function()
    lib.hideTextUI()
end

--=========================================================================--
-- 🔊 7. 3D AUDIO SYSTEM
--=========================================================================--

-- 3D positional audio system
-- 'auto' prioritizes 'xsound' and falls back to 'interact-sound'
-- Options: 'auto', 'xsound', 'interact-sound', false
Config.Audio = 'auto'