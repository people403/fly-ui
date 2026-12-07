-- LoopXCode FlyUI loader (v1.8.4)
-- Mirror-first: pastes.dev updates instantly; GitHub raw CDN can serve a stale build for minutes.
local TARGET_VERSION = "1.8.4"

local SOURCES = {
    "https://api.pastes.dev/TLbe7dQiHo",                                        -- refreshed by the build step
    "https://raw.githubusercontent.com/people403/fly-ui/main/Fly_WASD_AllMaps_UI.lua?v=" .. TARGET_VERSION,
    "https://paste.c-net.org/RenderedHomeroom",
}

local function download(url)
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and #body > 1000 then
        return body
    end
    return nil
end

local body, used
for _, url in ipairs(SOURCES) do
    body = download(url)
    if body and body:find('version = "' .. TARGET_VERSION .. '"', 1, true) then
        used = url
        break
    end
    body = nil
end

if not body then
    warn("[FlyUI] no source served v" .. TARGET_VERSION .. " - refusing to load a stale build")
    return
end

print("[FlyUI] loading v" .. TARGET_VERSION .. " from " .. used)
local chunk, err = loadstring(body, "FlyUI")
if not chunk then
    warn("[FlyUI] compile failed: " .. tostring(err))
    return
end
task.spawn(chunk)
