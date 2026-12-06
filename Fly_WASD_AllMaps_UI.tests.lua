local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local RUN_TESTS = RunService:IsStudio()

if not RUN_TESTS then
    return
end

local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "tests: client context required")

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

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
local M
do
    local deadline = os.clock() + 10
    repeat
        M = genv.__FlyUI
        if not M then task.wait(0.05) end
    until M or os.clock() > deadline
end

local function character()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return nil end
    return char, hum, hrp
end

local function waitForCharacter()
    local deadline = os.clock() + 15
    local char, hum, hrp
    repeat
        char, hum, hrp = character()
        if not (char and hum and hrp and hum.Health > 0) then task.wait(0.1) end
    until (char and hum and hrp and hum.Health > 0) or os.clock() > deadline
    return char, hum, hrp
end

check("API + version", function()
    expect(M ~= nil, "getgenv().__FlyUI missing; run the main script first")
    expect(M.version == "1.4.1", "expected 1.4.0, got %s", tostring(M.version))
    for _, key in ipairs({ "toggleEsp", "setEsp", "isEsp", "toggleGodMode", "setGodMode", "toggleInvisible" }) do
        expect(typeof(M[key]) == "function", "missing API %s", key)
    end
end)

check("character ready", function()
    local char = waitForCharacter()
    expect(char ~= nil, "no live character")
end)

check("ESP: objects + cleanup", function()
    expect(M.isEsp() == false, "ESP should start off")
    M.setEsp(true)
    expect(M.isEsp() == true, "ESP not on")
    local folder = M.getGui():FindFirstChild("ESP_Folder")
    expect(folder ~= nil and folder:IsA("Folder"), "ESP_Folder missing")
    M.setEsp(false)
    expect(M.isEsp() == false, "ESP not off")
    expect(next(M.state.espObjects) == nil, "ESP objects not cleared")
end)

check("ESP: nearby players ignored while invisible", function()
    local _, _, myHrp = waitForCharacter()
    M.setEsp(true)
    M.setInvisible(true)
    task.wait(0.15)
    local violations = 0
    for plr, obj in pairs(M.state.espObjects) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp and obj.highlight then
            local dist = (hrp.Position - myHrp.Position).Magnitude
            if dist <= M.config.proximityRadius and obj.highlight.Enabled then
                violations += 1
            end
        end
    end
    M.setInvisible(false)
    M.setEsp(false)
    task.wait(0.1)
    expect(violations == 0, "%d nearby player(s) still shown by ESP", violations)
end)

check("GOD: damage write neutralized", function()
    local _, hum = waitForCharacter()
    local maxHealth = hum.MaxHealth
    M.setGodMode(true)
    expect(hum.BreakJointsOnDeath == false, "BreakJointsOnDeath not disabled")
    hum.Health = 1
    task.wait(0.25)
    expect(hum.Health >= maxHealth - 1e-3, "health %s did not return to max %s", tostring(hum.Health), tostring(maxHealth))
    M.setGodMode(false)
    expect(hum.BreakJointsOnDeath == true, "BreakJointsOnDeath not restored")
end)

check("INVIS: 5x toggle restores every part", function()
    local char = waitForCharacter()
    local baseline = {}
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") and inst.Name ~= "HumanoidRootPart" then
            baseline[inst] = inst.Transparency
        end
    end
    for _ = 1, 5 do
        M.setInvisible(true)
        task.wait(0.08)
        M.setInvisible(false)
        task.wait(0.08)
    end
    local bad = 0
    local sample = nil
    for inst, value in pairs(baseline) do
        if inst.Parent then
            if math.abs(inst.Transparency - value) > 1e-4 or inst.LocalTransparencyModifier ~= 0 then
                bad += 1
                sample = string.format("%s: t=%.3f want %.3f ltm=%.3f", inst:GetFullName(), inst.Transparency, value, inst.LocalTransparencyModifier)
            end
        end
    end
    expect(bad == 0, "%d part(s) not restored; %s", bad, tostring(sample))
    expect(next(M.state.invisSnapshot) == nil, "invisSnapshot not cleared")
    expect(next(M.state.invisApplied) == nil, "invisApplied not cleared")
end)

M.setEsp(false)
M.setGodMode(false)
M.setInvisible(false)

print(("[TEST] %d passed, %d failed"):format(pass, fail))
if fail > 0 then
    warn("[TEST] FAILURES PRESENT - do not ship until fixed")
end
