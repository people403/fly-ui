-- FlyUI loader for Real (%LOCALAPPDATA%\Real\scripts). Pinned to the release tag.
local CFG = {
    GH_USER = "people403",
    GH_REPO = "fly-ui",
    REF = "v1.9.2",
    VERSION = "1.9.2",
}

local RAW = ("https://raw.githubusercontent.com/%s/%s/%s"):format(CFG.GH_USER, CFG.GH_REPO, CFG.REF)
local CDN = ("https://cdn.jsdelivr.net/gh/%s/%s@%s"):format(CFG.GH_USER, CFG.GH_REPO, CFG.REF)

local function fetch(path)
    local url = RAW .. path .. "?v=" .. CFG.VERSION
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    return game:HttpGet(CDN .. path .. "?v=" .. CFG.VERSION)
end

local ok, err = pcall(function()
    local body = fetch("/main.lua")
    assert(body:find('TARGET_VERSION = "' .. CFG.VERSION .. '"', 1, true),
        "loader served a different version than " .. CFG.VERSION)
    local fn = assert(loadstring(body, "FlyUI.loader"))
    fn()
end)

if not ok then
    warn("[FlyUI] loader failed: " .. tostring(err))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "FlyUI",
            Text = "Loader failed: " .. tostring(err),
            Duration = 6,
        })
    end)
end
