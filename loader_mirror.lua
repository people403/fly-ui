-- LoopXCode - FlyUI loader (v1.8.4)
local SOURCES = {
    "https://api.pastes.dev/TLbe7dQiHo",
    "https://paste.c-net.org/RenderedHomeroom",
}

-- 1000-byte floor rejects HTML error pages and truncated responses that would
-- otherwise reach loadstring as a misleading syntax error.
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

local source, lastErr
for _, url in ipairs(SOURCES) do
    source, lastErr = download(url)
    if source then break end
end

if not source then
    warn("[FlyUI] download failed: " .. tostring(lastErr))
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

print("[FlyUI] v1.8.4 ready - F fly, I invis, G god, V esp")
