--[[
    Fate.pw — Loader
    -----------------
    This is the ONLY file you loadstring.
    It fetches all source modules from GitHub and wires them together.

    Usage:
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Sethdsai/Fate.pw/main/loader.lua"))()

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

local BASE = "https://raw.githubusercontent.com/Sethdsai/Fate.pw/main/"

-- Files to load (in dependency order)
local FILES = {
    "src/Shared/Config.lua",
    "src/Shared/Theme.lua",
    "src/Modules/UIHelper.lua",
    "src/Modules/Network.lua",
    "src/Client/FateHub.client.lua",
}

-- =====================================================================
-- Fetch & Execute
-- =====================================================================

local function fetch(path)
    local ok, src = pcall(game.HttpGet, game, BASE .. path)
    if not ok or not src or src == "" then
        warn("[Fate.pw] Failed to fetch: " .. path)
        return nil
    end
    return src
end

local function exec(src)
    local fn, err = loadstring(src)
    if not fn then
        warn("[Fate.pw] Compile error: " .. tostring(err))
        return nil
    end
    return fn
end

-- =====================================================================
-- Load all modules
-- =====================================================================

-- 1. Config (no deps)
local Config = exec(fetch(FILES[1]))
if Config then Config = Config() end

-- 2. ThemeManager (no deps)
local ThemeManager = exec(fetch(FILES[2]))
if ThemeManager then ThemeManager = ThemeManager() end

-- 3. UIHelper (needs ThemeManager)
local UIHelper = exec(fetch(FILES[3]))
if UIHelper then UIHelper = UIHelper(ThemeManager) end

-- 4. Network (no deps)
local Network = exec(fetch(FILES[4]))
if Network then Network = Network() end

-- 5. FateHub (needs everything)
local FateHub = exec(fetch(FILES[5]))
if FateHub then FateHub(Config, ThemeManager, UIHelper, Network) end
