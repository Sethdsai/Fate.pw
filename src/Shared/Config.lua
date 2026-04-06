--[[
    Config.lua
    ----------
    Centralized configuration for the Fate.pw hub.
    Pure module — no dependencies, no type annotations.

    @author Sethdsai
    @version 1.0.1
    @license MIT
]]

return function()
    local RunService = game:GetService("RunService")
    local isStudio = false
    pcall(function()
        isStudio = RunService:IsStudio()
    end)

    return {
        Hub = {
            Name = "Fate.pw",
            Version = "1.0.1",
            ToggleKey = Enum.KeyCode.RightControl,
            AnimSpeed = 0.35,
            BlurSize = 20,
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

        Debug = {
            Enabled = isStudio,
            LogLevel = "INFO",
        },
    }
end
