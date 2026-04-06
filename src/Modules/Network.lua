--[[
    Network.lua
    -----------
    Client-side network module for fetching scripts and updates from Fate.pw API.
    Handles remote script loading with proper error handling.

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

local HttpService = game:GetService("HttpService")

local Network = {}

-- =========================================================================
-- Configuration
-- =========================================================================

Network.API_BASE = "https://api.fate.pw/v1"
Network.TIMEOUT = 10

-- =========================================================================
-- HTTP Wrapper
-- =========================================================================

local function request(url: string, method: string?): {[string]: any}
    local success, response = pcall(function()
        return HttpService:RequestAsync({
            Url = url,
            Method = method or "GET",
            Headers = {
                ["User-Agent"] = "Fate.pw/1.0",
                ["Content-Type"] = "application/json",
            },
        })
    end)

    if not success then
        return { success = false, error = response }
    end

    if response.Success then
        local decoded = HttpService:JSONDecode(response.Body)
        return { success = true, data = decoded, status = response.StatusCode }
    else
        return { success = false, error = "HTTP " .. response.StatusCode, status = response.StatusCode }
    end
end

-- =========================================================================
-- Public Methods
-- =========================================================================

function Network.fetchScriptList(): {[string]: any}
    return request(Network.API_BASE .. "/scripts")
end

function Network.fetchScript(id: string): {[string]: any}
    return request(Network.API_BASE .. "/scripts/" .. id)
end

function Network.checkUpdates(): {[string]: any}
    return request(Network.API_BASE .. "/updates")
end

function Network.fetchThemes(): {[string]: any}
    return request(Network.API_BASE .. "/themes")
end

function Network.reportBug(data: {[string]: any}): {[string]: any}
    local success, response = pcall(function()
        return HttpService:PostAsync(
            Network.API_BASE .. "/bugs",
            HttpService:JSONEncode(data)
        )
    end)

    if not success then
        return { success = false, error = response }
    end

    return { success = true }
end

return Network
