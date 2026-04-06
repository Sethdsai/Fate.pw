--[[
    Config.lua
    ----------
    Centralized configuration for the Fate.pw hub.

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

return {
    -- Hub settings
    Hub = {
        Name = "Fate.pw",
        Version = "1.0.0",
        ToggleKey = Enum.KeyCode.RightControl,
        AnimSpeed = 0.35,
        BlurSize = 24,
        MinimapEnabled = false,
    },

    -- UI settings
    UI = {
        DefaultTheme = "Default",
        NotificationDuration = 4,
        MaxNotifications = 5,
        Font = Enum.Font.GothamBold,
        FontBody = Enum.Font.Gotham,
        WatermarkEnabled = true,
    },

    -- Network settings
    Network = {
        API_BASE = "https://api.fate.pw/v1",
        Timeout = 10,
        AutoUpdate = true,
    },

    -- Script categories (display order)
    Categories = {
        "Movement",
        "Visual",
        "Combat",
        "Utility",
    },

    -- Developer settings (Studio only)
    Debug = {
        Enabled = game:GetService("RunService"):IsStudio(),
        LogLevel = "INFO",
        ShowDebugUI = false,
    },
}
