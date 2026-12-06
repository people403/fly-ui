-- LoopXCode - FlyUI loader (v1.4.1)
local PRIMARY  = "https://raw.githubusercontent.com/LoopXCodeReal/fly-ui-4k7d/refs/heads/main/Fly_WASD_AllMaps_UI.lua"
local FALLBACK = "https://cdn.jsdelivr.net/gh/LoopXCodeReal/fly-ui-4k7d@main/Fly_WASD_AllMaps_UI.lua"

-- 1000-byte floor rejects HTML error pages and truncated responses that would
-- otherwise blow up in loadstring with a useless syntax error.
local function download(url)
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and #body > 1000 then
        return body
    end
    if not ok then
        return nil, tostring(body)
    end
    return nil, string.format("short response (%d bytes)", type(body) == "string" and #body or 0)
end

local source, downloadErr = download(PRIMARY)
if not source then
    source, downloadErr = download(FALLBACK)
end

if not source then
    warn("[FlyUI] download failed: " .. tostring(downloadErr))
    return
end

local chunk, compileErr = loadstring(source)
if not chunk then
    warn("[FlyUI] compile failed: " .. tostring(compileErr))
    return
end

local ok, runErr = pcall(chunk)
if not ok then
    warn("[FlyUI] runtime error: " .. tostring(runErr))
    return
end

print("[FlyUI] v1.4.1 ready - F fly, I invis, G god, V esp")
