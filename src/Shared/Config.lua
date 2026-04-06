--[[
    Config.lua
    ----------
    Centralized configuration for the Fate.pw hub.
    Pure module — no dependencies.

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

return function()
    return {
        Hub = {
            Name = "Fate.pw",
            Version = "1.0.0",
            ToggleKey = Enum.KeyCode.RightControl,
            AnimSpeed = 0.35,
            BlurSize = 24,
        },
        UI = {
            DefaultTheme = "Default",
            NotificationDuration = 4,
            Font = Enum.Font.GothamBold,
            FontBody = Enum.Font.Gotham,
            WatermarkEnabled = true,
        },
        Categories = {
            "Movement",
            "Visual",
            "Combat",
            "Utility",
        },
    }
end
