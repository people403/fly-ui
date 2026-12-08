-- FlyUI mirror loader - jsDelivr first, same tag and version gate as main.lua.
local TARGET_VERSION = "1.9.2"
local REF = "v" .. TARGET_VERSION
local SOURCES = {
    "https://cdn.jsdelivr.net/gh/people403/fly-ui@" .. REF .. "/Fly_WASD_AllMaps_UI.lua?v=" .. TARGET_VERSION,
    "https://raw.githubusercontent.com/people403/fly-ui/" .. REF .. "/Fly_WASD_AllMaps_UI.lua?v=" .. TARGET_VERSION,
}

local function httpGet(url)
    if type(url) ~= "string" or url == "" then return nil, "nil url" end
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and #res > 0 then return res end
    local err = tostring(res)
    ok, res = pcall(function() return game:HttpGetAsync(url) end)
    if ok and type(res) == "string" and #res > 0 then return res end
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if type(req) == "function" then
        ok, res = pcall(function()
            local r = req({ Url = url, Method = "GET" })
            return r and (r.Body or r.body)
        end)
        if ok and type(res) == "string" and #res > 0 then return res end
        err = tostring(res)
    end
    return nil, err
end

local function download(url)
    local body, err = httpGet(url)
    if type(body) == "string" and #body > 1000 then return body end
    if type(body) == "string" then return nil, string.format("short response (%d bytes)", #body) end
    return nil, err or "empty response"
end

local body, used, lastErr
for _, url in ipairs(SOURCES) do
    body, lastErr = download(url)
    if body and body:find('version = "' .. TARGET_VERSION .. '"', 1, true) then
        used = url
        break
    end
    if body then
        lastErr = "version mismatch from " .. url
        body = nil
    end
end

if not body then
    warn("[FlyUI] no source served v" .. TARGET_VERSION .. ": " .. tostring(lastErr))
    return
end

print("[FlyUI] loading v" .. TARGET_VERSION .. " from " .. used)
local chunk, err = loadstring(body, "FlyUI")
if not chunk then
    warn("[FlyUI] compile failed: " .. tostring(err))
    return
end
task.spawn(chunk)
