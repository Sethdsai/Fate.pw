--[[
    Network.lua
    -----------
    HTTP wrapper for the Fate.pw API.
    Pure module — no dependencies. No type annotations.

    @author Sethdsai
    @version 1.0.1
    @license MIT
]]

return function()
    local HttpService = game:GetService("HttpService")

    local Network = {}
    Network.API_BASE = "https://api.fate.pw/v1"

    local function request(url, method)
        local ok, res = pcall(function()
            return HttpService:RequestAsync({
                Url = url,
                Method = method or "GET",
                Headers = {
                    ["User-Agent"] = "Fate.pw/1.0",
                    ["Content-Type"] = "application/json",
                },
            })
        end)

        if not ok then
            return { success = false, error = tostring(res) }
        end

        if res.Success then
            local decoded = pcall(function()
                return HttpService:JSONDecode(res.Body)
            end)
            return { success = true, data = decoded, status = res.StatusCode }
        end

        return { success = false, error = "HTTP " .. tostring(res.StatusCode), status = res.StatusCode }
    end

    function Network.fetchScripts()
        return request(Network.API_BASE .. "/scripts")
    end

    function Network.fetchScript(id)
        return request(Network.API_BASE .. "/scripts/" .. tostring(id))
    end

    function Network.checkUpdates()
        return request(Network.API_BASE .. "/updates")
    end

    function Network.fetchThemes()
        return request(Network.API_BASE .. "/themes")
    end

    function Network.reportBug(data)
        local ok, res = pcall(function()
            return HttpService:PostAsync(
                Network.API_BASE .. "/bugs",
                HttpService:JSONEncode(data)
            )
        end)
        return { success = ok, error = not ok and tostring(res) or nil }
    end

    return Network
end
