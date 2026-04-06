--[[
    Fate.pw — Loader
    -----------------
    This is the ONLY file you loadstring.
    It fetches all source modules from GitHub and wires them together.

    Usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Sethdsai/Fate.pw/main/loader.lua"))()

    @author Sethdsai
    @version 1.0.1
    @license MIT
]]

local BASE = "https://raw.githubusercontent.com/Sethdsai/Fate.pw/main/"

local FILES = {
    "src/Shared/Config.lua",
    "src/Shared/Theme.lua",
    "src/Modules/UIHelper.lua",
    "src/Modules/Network.lua",
    "src/Client/FateHub.client.lua",
}

-- =====================================================================
-- HTTP Fetch (multi-method fallback)
-- =====================================================================

local HttpService = game:GetService("HttpService")

local function fetch(path)
    local url = BASE .. path
    local ok, src

    -- Method 1: game:HttpGet (most executors)
    ok, src = pcall(function()
        if game and type(game.HttpGet) == "function" then
            return game:HttpGet(url)
        end
        return nil
    end)
    if ok and src and type(src) == "string" and src ~= "" then
        return src
    end

    -- Method 2: HttpService:GetAsync (standard Roblox API)
    ok, src = pcall(function()
        return HttpService:GetAsync(url)
    end)
    if ok and src and type(src) == "string" and src ~= "" then
        return src
    end

    -- Method 3: HttpService:RequestAsync (full control)
    ok, src = pcall(function()
        local response = HttpService:RequestAsync({
            Url = url,
            Method = "GET",
        })
        if response.Success then
            return response.Body
        end
        return nil
    end)
    if ok and src and type(src) == "string" and src ~= "" then
        return src
    end

    warn("[Fate.pw] Failed to fetch: " .. path)
    return nil
end

-- =====================================================================
-- Compile source into function
-- =====================================================================

local function compile(src)
    if type(src) ~= "string" or src == "" then
        return nil
    end
    local fn, err = loadstring(src)
    if not fn then
        warn("[Fate.pw] Compile error: " .. tostring(err))
        return nil
    end
    return fn
end

-- =====================================================================
-- Boot sequence (dependency order)
-- =====================================================================

local ok, err = pcall(function()
    -- 1. Config (no deps)
    local ConfigFn = compile(fetch(FILES[1]))
    if not ConfigFn then return end
    local Config = ConfigFn()

    -- 2. ThemeManager (no deps)
    local ThemeFn = compile(fetch(FILES[2]))
    if not ThemeFn then return end
    local ThemeManager = ThemeFn()

    -- 3. UIHelper (needs ThemeManager)
    local UIFn = compile(fetch(FILES[3]))
    if not UIFn then return end
    local UIHelper = UIFn(ThemeManager)

    -- 4. Network (no deps)
    local NetFn = compile(fetch(FILES[4]))
    if not NetFn then return end
    local Network = NetFn()

    -- 5. FateHub (needs everything)
    local HubFn = compile(fetch(FILES[5]))
    if not HubFn then return end
    HubFn(Config, ThemeManager, UIHelper, Network)
end)

if not ok then
    warn("[Fate.pw] Fatal error: " .. tostring(err))
end
