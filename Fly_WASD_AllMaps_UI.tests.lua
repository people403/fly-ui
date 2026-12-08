-- FlyUI external harness. Studio Play mode only; the canonical feature tests
-- live inside the script itself (M.runTests), so this stays a thin driver.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

if not RunService:IsStudio() then
    return
end

local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "tests: client context required")

local EXPECTED = "1.9.1"
local genv = (typeof(getgenv) == "function" and getgenv()) or _G

local M
do
    local deadline = os.clock() + 10
    repeat
        M = genv.__FlyUI
        if not M then task.wait(0.05) end
    until M or os.clock() > deadline
end

local pass, fail = 0, 0

local function check(name, fn)
    local ok, err = pcall(fn)
    if ok then
        pass += 1
        print(("[TEST] PASS  %s"):format(name))
    else
        fail += 1
        warn(("[TEST] FAIL  %s -> %s"):format(name, tostring(err)))
    end
end

local function expect(cond, fmt, ...)
    if not cond then error(string.format(fmt, ...), 2) end
end

check("api + version", function()
    expect(M ~= nil, "getgenv().__FlyUI missing; run main.lua first")
    expect(M.version == EXPECTED, "expected %s, got %s", EXPECTED, tostring(M.version))
    expect(typeof(M.runTests) == "function", "M.runTests missing")
end)

if M and M.version == EXPECTED then
    local builtInPass, builtInFail = M.runTests()
    pass += builtInPass
    fail += builtInFail
end

print(("[TEST] %d passed, %d failed"):format(pass, fail))
if fail > 0 then
    warn("[TEST] FAILURES PRESENT - do not ship until fixed")
end
