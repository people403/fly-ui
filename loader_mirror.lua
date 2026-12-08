-- LoopXCode - FlyUI loader (v1.8.8)
local SOURCES = {
    "https://api.pastes.dev/OLaIY3ACem",
    "https://paste.c-net.org/ToughestStacking",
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

print("[FlyUI] v1.8.8 ready - F fly, I invis, G god, V esp")
