--[[
    Theme.lua
    ---------
    Theme definitions and color schemes for the Fate.pw hub UI.
    Supports multiple themes that can be switched at runtime.

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

-- =========================================================================
-- Base Theme
-- =========================================================================

local Themes = {
    Default = {
        Name = "Default",
        Background = Color3.fromRGB(12, 12, 18),
        Primary = Color3.fromRGB(139, 92, 246),
        Secondary = Color3.fromRGB(6, 182, 212),
        Accent = Color3.fromRGB(168, 85, 247),
        Surface = Color3.fromRGB(20, 20, 32),
        SurfaceLight = Color3.fromRGB(30, 30, 48),
        TextPrimary = Color3.fromRGB(240, 240, 255),
        TextSecondary = Color3.fromRGB(160, 160, 190),
        Border = Color3.fromRGB(50, 50, 80),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(250, 204, 21),
        Error = Color3.fromRGB(239, 68, 68),
        CornerRadius = UDim.new(0, 8),
    },
    Midnight = {
        Name = "Midnight",
        Background = Color3.fromRGB(8, 8, 14),
        Primary = Color3.fromRGB(99, 102, 241),
        Secondary = Color3.fromRGB(139, 92, 246),
        Accent = Color3.fromRGB(59, 130, 246),
        Surface = Color3.fromRGB(15, 15, 25),
        SurfaceLight = Color3.fromRGB(22, 22, 38),
        TextPrimary = Color3.fromRGB(230, 230, 255),
        TextSecondary = Color3.fromRGB(140, 140, 175),
        Border = Color3.fromRGB(40, 40, 65),
        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Error = Color3.fromRGB(248, 113, 113),
        CornerRadius = UDim.new(0, 8),
    },
    Crimson = {
        Name = "Crimson",
        Background = Color3.fromRGB(14, 8, 10),
        Primary = Color3.fromRGB(239, 68, 68),
        Secondary = Color3.fromRGB(249, 115, 22),
        Accent = Color3.fromRGB(220, 38, 38),
        Surface = Color3.fromRGB(25, 15, 18),
        SurfaceLight = Color3.fromRGB(38, 22, 26),
        TextPrimary = Color3.fromRGB(255, 235, 235),
        TextSecondary = Color3.fromRGB(190, 150, 150),
        Border = Color3.fromRGB(80, 40, 45),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(250, 204, 21),
        Error = Color3.fromRGB(239, 68, 68),
        CornerRadius = UDim.new(0, 8),
    },
    Ocean = {
        Name = "Ocean",
        Background = Color3.fromRGB(8, 12, 18),
        Primary = Color3.fromRGB(6, 182, 212),
        Secondary = Color3.fromRGB(59, 130, 246),
        Accent = Color3.fromRGB(14, 165, 233),
        Surface = Color3.fromRGB(15, 22, 32),
        SurfaceLight = Color3.fromRGB(22, 32, 48),
        TextPrimary = Color3.fromRGB(230, 245, 255),
        TextSecondary = Color3.fromRGB(140, 170, 190),
        Border = Color3.fromRGB(35, 55, 75),
        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Error = Color3.fromRGB(248, 113, 113),
        CornerRadius = UDim.new(0, 8),
    },
}

-- =========================================================================
-- Theme Manager
-- =========================================================================

local ThemeManager = {
    currentTheme = "Default",
}

function ThemeManager.getTheme(name: string?): {[string]: any}
    return Themes[name or ThemeManager.currentTheme] or Themes.Default
end

function ThemeManager.setTheme(name: string): boolean
    if Themes[name] then
        ThemeManager.currentTheme = name
        return true
    end
    return false
end

function ThemeManager.listThemes(): {string}
    local list = {}
    for name, _ in Themes do
        table.insert(list, name)
    end
    return list
end

function ThemeManager.getAllThemes(): {[string]: {[string]: any}}
    return Themes
end

return ThemeManager
