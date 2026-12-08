-- FlyUI 1.9.2 - client-side fly / invis / god / ESP / noclip / walk speed / anti-AFK.
-- Loader: main.lua. Single file; the panel is the UI module in section 5.
-- Environment: executor, client context. Studio-only APIs are not used.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local StarterPlayer = game:GetService("StarterPlayer")

local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "FlyUI: client context required.")

-- 1. CONFIG ---------------------------------------------------------------

local CONFIG = {
    guiName = "FlyUI",
    version = "1.9.2",

    toggleKey = Enum.KeyCode.F,
    invisKey = Enum.KeyCode.I,
    godKey = Enum.KeyCode.G,
    espKey = Enum.KeyCode.V,
    noclipKey = Enum.KeyCode.N,
    speedKey = Enum.KeyCode.H,
    antiAfkKey = Enum.KeyCode.B,
    minimizeKey = Enum.KeyCode.M,
    saveKey = Enum.KeyCode.P,
    loadKey = Enum.KeyCode.L,

    minSpeed = 10,
    maxSpeed = 5000,
    defaultSpeed = 60,
    minWalkSpeed = 16,
    maxWalkSpeed = 5000,
    defaultWalkSpeed = 32,

    faceCamera = true,
    espMaxDistance = 1200,
    espRefresh = 0.1,
    invisRefresh = 0.1,
    -- A player closer than this shows a red alert stroke on the ESP card while
    -- you are invisible. It used to rewrite the other player's parts, which
    -- leaked state into their rig; marking it is reversible and visible.
    proximityRadius = 18,

    settingsFile = "FlyUI_settings.json",
    accent = Color3.fromRGB(124, 92, 255),
}

local THEME = {
    bg = Color3.fromRGB(14, 15, 19),
    panel = Color3.fromRGB(22, 24, 31),
    panelHover = Color3.fromRGB(28, 31, 41),
    rowOn = Color3.fromRGB(27, 24, 44),
    stroke = Color3.fromRGB(42, 45, 56),
    text = Color3.fromRGB(237, 238, 242),
    muted = Color3.fromRGB(138, 141, 152),
    dim = Color3.fromRGB(96, 100, 112),
    switchOff = Color3.fromRGB(46, 50, 61),
    ok = Color3.fromRGB(61, 220, 132),
    error = Color3.fromRGB(255, 92, 92),
    warn = Color3.fromRGB(255, 185, 90),
    accent = CONFIG.accent,
}

local FEATURE_COLOR = {
    fly = Color3.fromRGB(124, 92, 255),
    invis = Color3.fromRGB(120, 170, 255),
    god = Color3.fromRGB(255, 190, 90),
    esp = Color3.fromRGB(255, 110, 110),
    noclip = Color3.fromRGB(90, 210, 200),
    speed = Color3.fromRGB(90, 210, 140),
    afk = Color3.fromRGB(160, 160, 200),
}

-- 2. STATE ----------------------------------------------------------------

local ENV = (typeof(getgenv) == "function" and getgenv()) or _G
local previous = ENV.__FlyUI
if typeof(previous) == "table" and typeof(previous.destroy) == "function" then
    pcall(previous.destroy)
end

local S = {
    flying = false,
    invisible = false,
    god = false,
    esp = false,
    noclip = false,
    speedMode = false,
    antiAfk = false,
    collapsed = false,
    panelOpen = true,

    speed = CONFIG.defaultSpeed,
    walkSpeedValue = CONFIG.defaultWalkSpeed,
    originalWalkSpeed = nil,

    flyConn = nil,
    invisConn = nil,
    invisAdded = nil,
    invisTick = 0,
    invisSnapshot = setmetatable({}, { __mode = "k" }),
    invisApplied = setmetatable({}, { __mode = "k" }),

    humSnapshot = setmetatable({}, { __mode = "k" }),
    godConn = nil,
    godStateConn = nil,
    godDiedConn = nil,
    godTick = 0,

    noclipConn = nil,
    noclipSnapshot = setmetatable({}, { __mode = "k" }),
    noclipAdded = nil,

    speedConn = nil,
    speedTick = 0,

    antiAfkConn = nil,

    espConn = nil,
    espFolder = nil,
    espObjects = {},
    espCount = 0,
    espTick = 0,

    nearby = setmetatable({}, { __mode = "k" }),
}

local keys = {
    forward = false,
    back = false,
    left = false,
    right = false,
    up = false,
    down = false,
}

local KEYMAP = {
    [Enum.KeyCode.W] = "forward",
    [Enum.KeyCode.S] = "back",
    [Enum.KeyCode.A] = "left",
    [Enum.KeyCode.D] = "right",
    [Enum.KeyCode.Space] = "up",
    [Enum.KeyCode.LeftControl] = "down",
    [Enum.KeyCode.RightControl] = "down",
}

local connections = {}
local charConnections = {}
local gui
local UI
local M
local destroy
local refreshUI = function() end
local setCollapsed = function() end
local notify = function() end

-- 3. HELPERS --------------------------------------------------------------

local function connect(signal, fn)
    local connection = signal:Connect(fn)
    connections[#connections + 1] = connection
    return connection
end

local function connectChar(signal, fn)
    local connection = signal:Connect(fn)
    charConnections[#charConnections + 1] = connection
    return connection
end

local function disconnectChar()
    for _, connection in ipairs(charConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(charConnections)
end

local function getCharacter()
    local char = LocalPlayer.Character
    if not char or not char.Parent then return nil end
    return char
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

-- The game's own default, not whatever is on the Humanoid right now. A speed
-- script that never restored WalkSpeed leaves the Humanoid 10-20x faster than
-- the game's movement controller was built for; restoring the residue value
-- (as the old code did) perpetuates the bounce across every reload.
local function baselineWalkSpeed(humanoid)
    local declared = StarterPlayer and StarterPlayer.CharacterWalkSpeed or 0
    if declared and declared > 0 then return declared end
    return humanoid and humanoid.WalkSpeed or CONFIG.defaultWalkSpeed
end

local function getParts()
    local char = getCharacter()
    if not char then return nil end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then return nil end
    return humanoid, root
end

local function viewport()
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

local function safeCall(label, fn)
    local ok, err = pcall(fn)
    if not ok then
        warn(string.format("[FlyUI] %s failed: %s", label, tostring(err)))
        notify(string.format("%s failed", label), "error")
        if UI then UI.status(string.sub(tostring(err), 1, 60), "error") end
    end
    return ok
end

local function new(className, props, parent)
    local inst = Instance.new(className)
    for prop, value in pairs(props) do
        inst[prop] = value
    end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(inst, radius)
    new("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end

-- 4. FEATURES -------------------------------------------------------------

local function faceYaw(root)
    if not CONFIG.faceCamera then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local look = camera.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.05 then return end
    local position = root.Position
    root.CFrame = CFrame.lookAt(position, position + flat.Unit)
end

local function computeMoveVector(cameraCFrame, input)
    local move = Vector3.zero
    if input.forward then move += cameraCFrame.LookVector end
    if input.back then move -= cameraCFrame.LookVector end
    if input.right then move += cameraCFrame.RightVector end
    if input.left then move -= cameraCFrame.RightVector end
    if input.up then move += Vector3.yAxis end
    if input.down then move -= Vector3.yAxis end
    if move.Magnitude > 1e-4 then
        return move.Unit
    end
    return Vector3.zero
end

local function flyStep()
    if not S.flying then return end
    local humanoid, root = getParts()
    if not humanoid or not root then
        S.flying = false
        if S.flyConn then
            S.flyConn:Disconnect()
            S.flyConn = nil
        end
        if humanoid then humanoid.PlatformStand = false end
        refreshUI()
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local move = computeMoveVector(camera.CFrame, keys)
    root.AssemblyAngularVelocity = Vector3.zero
    if move.Magnitude > 0 then
        root.AssemblyLinearVelocity = move * S.speed
        faceYaw(root)
    else
        root.AssemblyLinearVelocity = Vector3.zero
    end
end

local function stopFly()
    S.flying = false
    if S.flyConn then
        S.flyConn:Disconnect()
        S.flyConn = nil
    end
    local humanoid, root = getParts()
    if humanoid then
        pcall(function() humanoid.PlatformStand = false end)
    end
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    table.clear(keys)
    refreshUI()
    return true
end

local function startFly()
    if S.flying then return true end
    local humanoid = select(1, getParts())
    S.flying = true
    refreshUI()
    if humanoid then
        humanoid.PlatformStand = true
        S.flyConn = RunService.Heartbeat:Connect(flyStep)
    else
        task.spawn(function()
            local deadline = os.clock() + 8
            while os.clock() < deadline and S.flying and not getParts() do
                task.wait(0.1)
            end
            local hum = select(1, getParts())
            if S.flying and hum then
                hum.PlatformStand = true
                if not S.flyConn then
                    S.flyConn = RunService.Heartbeat:Connect(flyStep)
                end
            elseif S.flying then
                S.flying = false
            end
            refreshUI()
        end)
    end
    return true
end

local function toggleFly()
    if S.flying then return stopFly() end
    return startFly()
end

-- invisibility ------------------------------------------------------------

local function invisKind(inst)
    if inst:IsA("BasePart") then return "part" end
    if inst:IsA("Decal") or inst:IsA("Texture") then return "decal" end
    if inst:IsA("Shirt") then return "shirt" end
    if inst:IsA("Pants") then return "pants" end
    if inst:IsA("ShirtGraphic") then return "graphic" end
    if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
        or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles")
        or inst:IsA("Light") or inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")
        or inst:IsA("Highlight") then
        return "effect"
    end
    return nil
end

local function invisSnapshotOf(inst)
    local kind = invisKind(inst)
    if not kind then return nil end
    local existing = S.invisSnapshot[inst]
    if existing then return existing end
    local snap = { kind = kind }
    if kind == "part" then
        snap.transparency = inst.Transparency
        snap.ltm = inst.LocalTransparencyModifier
        snap.canQuery = inst.CanQuery
        snap.canTouch = inst.CanTouch
    elseif kind == "decal" then
        snap.transparency = inst.Transparency
    elseif kind == "shirt" then
        snap.template = inst.ShirtTemplate
    elseif kind == "pants" then
        snap.template = inst.PantsTemplate
    elseif kind == "graphic" then
        snap.template = inst.Graphic
    elseif kind == "effect" then
        snap.enabled = inst.Enabled
    end
    S.invisSnapshot[inst] = snap
    return snap
end

local function hideAsset(inst)
    local snap = invisSnapshotOf(inst)
    if not snap then return end
    S.invisApplied[inst] = true
    if snap.kind == "part" then
        inst.LocalTransparencyModifier = 1
        if inst.CanQuery then inst.CanQuery = false end
        if inst.CanTouch then inst.CanTouch = false end
        if inst.Name ~= "HumanoidRootPart" then inst.Transparency = 1 end
    elseif snap.kind == "decal" then
        inst.Transparency = 1
    elseif snap.kind == "shirt" then
        inst.ShirtTemplate = ""
    elseif snap.kind == "pants" then
        inst.PantsTemplate = ""
    elseif snap.kind == "graphic" then
        inst.Graphic = ""
    elseif snap.kind == "effect" then
        inst.Enabled = false
    end
end

local function showAsset(inst)
    local snap = S.invisSnapshot[inst]
    S.invisApplied[inst] = nil
    if not snap then return end
    pcall(function()
        if snap.kind == "part" then
            inst.LocalTransparencyModifier = snap.ltm or 0
            inst.CanQuery = snap.canQuery
            inst.CanTouch = snap.canTouch
            if inst.Name ~= "HumanoidRootPart" then
                inst.Transparency = snap.transparency
            end
        elseif snap.kind == "decal" then
            inst.Transparency = snap.transparency
        elseif snap.kind == "shirt" then
            inst.ShirtTemplate = snap.template
        elseif snap.kind == "pants" then
            inst.PantsTemplate = snap.template
        elseif snap.kind == "graphic" then
            inst.Graphic = snap.template
        elseif snap.kind == "effect" then
            inst.Enabled = snap.enabled
        end
    end)
end

local function setHumanoidHidden(humanoid, hidden)
    if not humanoid then return end
    if hidden then
        if not S.invisApplied[humanoid] then
            S.invisSnapshot[humanoid] = {
                kind = "humanoid",
                display = humanoid.DisplayDistanceType,
                nameDistance = humanoid.NameDisplayDistance,
                healthDistance = humanoid.HealthDisplayDistance,
            }
            S.invisApplied[humanoid] = true
        end
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        humanoid.NameDisplayDistance = 0
        humanoid.HealthDisplayDistance = 0
    else
        local snap = S.invisSnapshot[humanoid]
        S.invisApplied[humanoid] = nil
        if snap and snap.kind == "humanoid" then
            pcall(function()
                humanoid.DisplayDistanceType = snap.display
                humanoid.NameDisplayDistance = snap.nameDistance
                humanoid.HealthDisplayDistance = snap.healthDistance
            end)
        end
    end
end

local function hideCharacter(char)
    if not char then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("Humanoid") then
            setHumanoidHidden(inst, true)
        else
            hideAsset(inst)
        end
    end
end

local function revealCharacter(char)
    if not char then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("Humanoid") then
            setHumanoidHidden(inst, false)
        else
            showAsset(inst)
        end
    end
end

local function stopInvisLoop()
    if S.invisConn then
        S.invisConn:Disconnect()
        S.invisConn = nil
    end
    if S.invisAdded then
        S.invisAdded:Disconnect()
        S.invisAdded = nil
    end
end

local function startInvisLoop()
    stopInvisLoop()
    local char = getCharacter()
    if not char then return end
    hideCharacter(char)
    S.invisAdded = char.DescendantAdded:Connect(function(inst)
        if not S.invisible then return end
        if inst:IsA("Humanoid") then
            setHumanoidHidden(inst, true)
        else
            hideAsset(inst)
        end
    end)
    S.invisConn = RunService.Heartbeat:Connect(function()
        if not S.invisible then return end
        -- 10 Hz: transparency survives between frames, and a full descendant
        -- walk at frame rate was the cost in busy rigs.
        local now = os.clock()
        if now - S.invisTick < CONFIG.invisRefresh then return end
        S.invisTick = now
        local c = getCharacter()
        if not c then return end
        for _, inst in ipairs(c:GetDescendants()) do
            if inst:IsA("BasePart") then
                local snap = invisSnapshotOf(inst)
                if snap then
                    if inst.LocalTransparencyModifier ~= 1 then inst.LocalTransparencyModifier = 1 end
                    if inst.CanQuery then inst.CanQuery = false end
                    if inst.CanTouch then inst.CanTouch = false end
                    if inst.Name ~= "HumanoidRootPart" and inst.Transparency ~= 1 then
                        inst.Transparency = 1
                    end
                end
            elseif inst:IsA("Humanoid") then
                if inst.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
                    setHumanoidHidden(inst, true)
                end
            end
        end
    end)
end

local function setInvisible(on)
    on = not not on
    if on == S.invisible then return true end
    S.invisible = on
    refreshUI()
    if on then
        startInvisLoop()
        if not getCharacter() then
            task.spawn(function()
                local deadline = os.clock() + 8
                while os.clock() < deadline and S.invisible and not getCharacter() do
                    task.wait(0.1)
                end
                if S.invisible and getCharacter() then
                    startInvisLoop()
                end
            end)
        end
    else
        stopInvisLoop()
        local char = getCharacter()
        if char then revealCharacter(char) end
        task.defer(function()
            local c = getCharacter()
            if c and not S.invisible then revealCharacter(c) end
            table.clear(S.invisSnapshot)
            table.clear(S.invisApplied)
        end)
    end
    refreshUI()
    return true
end

local function toggleInvisible()
    return setInvisible(not S.invisible)
end

-- god mode ----------------------------------------------------------------

local function hardenHumanoid(humanoid)
    if not humanoid then return end
    local snap = S.humSnapshot[humanoid]
    if not snap then
        snap = {
            breakJoints = humanoid.BreakJointsOnDeath,
            requiresNeck = humanoid.RequiresNeck,
        }
        S.humSnapshot[humanoid] = snap
    end
    if humanoid.BreakJointsOnDeath then
        pcall(function() humanoid.BreakJointsOnDeath = false end)
    end
    if humanoid.RequiresNeck then
        pcall(function() humanoid.RequiresNeck = false end)
    end
    pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
    pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end)
    pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end)
end

local function relaxHumanoid(humanoid)
    if not humanoid then return end
    local snap = S.humSnapshot[humanoid]
    S.humSnapshot[humanoid] = nil
    if snap then
        pcall(function()
            humanoid.BreakJointsOnDeath = snap.breakJoints
            humanoid.RequiresNeck = snap.requiresNeck
        end)
    end
    pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
    pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true) end)
    pcall(function() humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true) end)
end

local function pinGod()
    if not S.god then return end
    local humanoid = getHumanoid()
    if not humanoid then return end
    hardenHumanoid(humanoid)
    if humanoid.Health < humanoid.MaxHealth then
        pcall(function() humanoid.Health = humanoid.MaxHealth end)
    end
    if humanoid:GetState() == Enum.HumanoidStateType.Dead then
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function stopGodLoop()
    if S.godConn then
        S.godConn:Disconnect()
        S.godConn = nil
    end
    if S.godStateConn then
        S.godStateConn:Disconnect()
        S.godStateConn = nil
    end
    if S.godDiedConn then
        S.godDiedConn:Disconnect()
        S.godDiedConn = nil
    end
end

local function startGodLoop()
    stopGodLoop()
    local humanoid = getHumanoid()
    if humanoid then
        hardenHumanoid(humanoid)
        pcall(function() humanoid.Health = humanoid.MaxHealth end)
        S.godStateConn = humanoid.StateChanged:Connect(function(_, newState)
            if not S.god then return end
            if newState == Enum.HumanoidStateType.Dead
                or newState == Enum.HumanoidStateType.Ragdoll
                or newState == Enum.HumanoidStateType.FallingDown then
                task.defer(pinGod)
            end
        end)
        S.godDiedConn = humanoid.Died:Connect(function()
            if S.god then task.defer(pinGod) end
        end)
    end
    S.godConn = RunService.Heartbeat:Connect(function()
        if not S.god then return end
        local now = os.clock()
        if now - S.godTick < 0.1 then return end
        S.godTick = now
        pinGod()
    end)
end

-- No __namecall hook: on Real the saved "original" is a trampoline that
-- re-enters the hook and overflows the C stack, poisoning every namecall
-- (HttpGet, GUI writes, toggles). The state/joint/health layers below cover
-- what a client is able to cover; a server-authoritative kill still lands.
local function setGodMode(on)
    on = not not on
    if on == S.god then return true end
    S.god = on
    if on then
        startGodLoop()
        if not getHumanoid() then
            task.spawn(function()
                local deadline = os.clock() + 8
                while os.clock() < deadline and S.god and not getHumanoid() do
                    task.wait(0.1)
                end
                if S.god and getHumanoid() then startGodLoop() end
            end)
        end
    else
        stopGodLoop()
        local humanoid = getHumanoid()
        if humanoid then
            relaxHumanoid(humanoid)
            if humanoid.Health > humanoid.MaxHealth then
                pcall(function() humanoid.Health = humanoid.MaxHealth end)
            end
        end
    end
    refreshUI()
    return true
end

local function toggleGodMode()
    return setGodMode(not S.god)
end

-- noclip ------------------------------------------------------------------

local function stepNoclip()
    if not S.noclip then return end
    local char = getCharacter()
    if not char then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") then
            if S.noclipSnapshot[inst] == nil then
                S.noclipSnapshot[inst] = inst.CanCollide
            end
            if inst.CanCollide then inst.CanCollide = false end
        end
    end
end

local function restoreNoclip()
    for part, collide in pairs(S.noclipSnapshot) do
        if part.Parent and part.CanCollide ~= collide then
            pcall(function() part.CanCollide = collide end)
        end
    end
    table.clear(S.noclipSnapshot)
end

local function stopNoclip()
    if S.noclipConn then
        S.noclipConn:Disconnect()
        S.noclipConn = nil
    end
    if S.noclipAdded then
        S.noclipAdded:Disconnect()
        S.noclipAdded = nil
    end
    restoreNoclip()
end

local function startNoclip()
    stepNoclip()
    if S.noclipConn then return end
    S.noclipConn = RunService.Heartbeat:Connect(stepNoclip)
    local char = getCharacter()
    if char then
        S.noclipAdded = char.DescendantAdded:Connect(function(inst)
            if S.noclip and inst:IsA("BasePart") then
                S.noclipSnapshot[inst] = inst.CanCollide
                inst.CanCollide = false
            end
        end)
    end
end

local function setNoclip(on)
    on = not not on
    if on == S.noclip then return true end
    S.noclip = on
    if on then
        startNoclip()
    else
        stopNoclip()
    end
    refreshUI()
    return true
end

local function toggleNoclip()
    return setNoclip(not S.noclip)
end

-- walk speed --------------------------------------------------------------

local function applyWalkSpeed()
    local humanoid = getHumanoid()
    if not humanoid or not humanoid.Parent then return end
    local target = tonumber(S.walkSpeedValue) or CONFIG.defaultWalkSpeed
    if S.originalWalkSpeed == nil then
        local baseline = baselineWalkSpeed(humanoid)
        local current = humanoid.WalkSpeed or baseline
        -- Adopt the current speed only when it is plausible. A value an order
        -- of magnitude above the game's default is residue, so restore the
        -- default instead of saving the residue as the new "original".
        S.originalWalkSpeed = (current > baseline * 4 and current > 100) and baseline or current
    end
    if math.abs((humanoid.WalkSpeed or 16) - target) > 0.01 then
        humanoid.WalkSpeed = target
    end
end

local function stopSpeedLoop()
    if S.speedConn then
        S.speedConn:Disconnect()
        S.speedConn = nil
    end
    local humanoid = getHumanoid()
    if humanoid and S.originalWalkSpeed ~= nil then
        local baseline = baselineWalkSpeed(humanoid)
        local restore = S.originalWalkSpeed
        if restore > baseline * 4 and restore > 100 then restore = baseline end
        pcall(function() humanoid.WalkSpeed = restore end)
    end
    S.originalWalkSpeed = nil
end

-- One-shot cleanup for a Humanoid another script left at an unusable speed.
-- Only fires on an absurd value (4x the game default and over 100), so a game
-- that legitimately raises WalkSpeed to 30-60 is left alone.
local function sanitizeWalkSpeed()
    if S.speedMode then return false end
    local humanoid = getHumanoid()
    if not humanoid or not humanoid.Parent then return false end
    local baseline = baselineWalkSpeed(humanoid)
    local current = humanoid.WalkSpeed or baseline
    if current > baseline * 4 and current > 100 then
        humanoid.WalkSpeed = baseline
        S.originalWalkSpeed = nil
        notify(string.format("Walk speed residue cleared: %.0f -> %.0f", current, baseline), "ok")
        if UI then UI.status(string.format("walk speed reset to %.0f", baseline), "ok") end
        return true
    end
    return false
end

local function resetWalkSpeed()
    S.originalWalkSpeed = nil
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = baselineWalkSpeed(humanoid)
    end
end

local function startSpeedLoop()
    if S.speedConn then return end
    applyWalkSpeed()
    S.speedConn = RunService.Heartbeat:Connect(function()
        if not S.speedMode then return end
        local now = os.clock()
        if now - S.speedTick < 0.1 then return end
        S.speedTick = now
        applyWalkSpeed()
    end)
end

local function setSpeedMode(on)
    on = not not on
    if on == S.speedMode then return true end
    S.speedMode = on
    if on then
        startSpeedLoop()
    else
        stopSpeedLoop()
    end
    refreshUI()
    return true
end

local function toggleSpeedMode()
    return setSpeedMode(not S.speedMode)
end

local function setFlySpeed(value)
    local v = math.clamp(math.floor((tonumber(value) or S.speed) + 0.5), CONFIG.minSpeed, CONFIG.maxSpeed)
    S.speed = v
    if UI then UI.setSlider(UI.sliders.fly, v) end
    return v
end

local function setWalkSpeed(value)
    local v = math.clamp(math.floor((tonumber(value) or S.walkSpeedValue) + 0.5), CONFIG.minWalkSpeed, CONFIG.maxWalkSpeed)
    S.walkSpeedValue = v
    if UI then UI.setSlider(UI.sliders.walk, v) end
    if S.speedMode then applyWalkSpeed() end
    return v
end

-- anti-AFK ----------------------------------------------------------------

local function getVirtualUser()
    local ok, vu = pcall(function() return game:GetService("VirtualUser") end)
    if ok and vu then return vu end
    return nil
end

local function stopAntiAfk()
    if S.antiAfkConn then
        S.antiAfkConn:Disconnect()
        S.antiAfkConn = nil
    end
end

local function startAntiAfk()
    if S.antiAfkConn then return end
    S.antiAfkConn = LocalPlayer.Idled:Connect(function()
        if not S.antiAfk then return end
        local vu = getVirtualUser()
        if not vu then return end
        pcall(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.zero)
        end)
    end)
end

local function setAntiAfk(on)
    on = not not on
    if on == S.antiAfk then return true end
    S.antiAfk = on
    if on then
        startAntiAfk()
    else
        stopAntiAfk()
    end
    refreshUI()
    return true
end

local function toggleAntiAfk()
    return setAntiAfk(not S.antiAfk)
end

-- ESP ---------------------------------------------------------------------

local function espColor(plr)
    local ok, color = pcall(function() return plr.TeamColor.Color end)
    if ok and color then return color end
    return FEATURE_COLOR.esp
end

local function destroyEsp(plr)
    local obj = S.espObjects[plr]
    if not obj then return end
    S.espObjects[plr] = nil
    if obj.highlight then pcall(function() obj.highlight:Destroy() end) end
    if obj.billboard then pcall(function() obj.billboard:Destroy() end) end
end

local function clearEsp()
    for plr in pairs(S.espObjects) do
        destroyEsp(plr)
    end
    S.espCount = 0
end

local function createEsp(plr)
    local folder = S.espFolder
    if not folder or not folder.Parent then return nil end
    local existing = S.espObjects[plr]
    if existing and existing.highlight and existing.highlight.Parent
        and existing.billboard and existing.billboard.Parent then
        return existing
    end
    if existing then destroyEsp(plr) end

    local color = espColor(plr)

    local highlight = new("Highlight", {
        Name = "ESP_" .. plr.Name,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        FillColor = color,
        FillTransparency = 0.62,
        OutlineColor = Color3.fromRGB(255, 255, 255),
        OutlineTransparency = 0,
        Enabled = false,
    }, folder)

    local billboard = new("BillboardGui", {
        Name = "ESP_" .. plr.Name,
        Size = UDim2.fromOffset(210, 58),
        StudsOffset = Vector3.new(0, 3.6, 0),
        AlwaysOnTop = true,
        MaxDistance = CONFIG.espMaxDistance,
        LightInfluence = 0,
        Enabled = false,
    }, folder)

    local card = new("Frame", {
        Name = "Card",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.bg,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
    }, billboard)
    corner(card, 8)
    local stroke = new("UIStroke", {
        Color = color,
        Transparency = 0.28,
        Thickness = 1,
    }, card)

    new("Frame", {
        Name = "Accent",
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new(0, 3, 1, -16),
    }, card)
    corner(card.Accent, 2)

    new("TextLabel", {
        Name = "Name",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 5),
        Size = UDim2.new(1, -18, 0, 16),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = THEME.text,
        TextStrokeTransparency = 0.8,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = plr.Name,
    }, card)

    local infoLabel = new("TextLabel", {
        Name = "Info",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 21),
        Size = UDim2.new(1, -18, 0, 13),
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "HP --  |  -- studs",
    }, card)

    local barBg = new("Frame", {
        Name = "BarBackground",
        Size = UDim2.new(1, -20, 0, 6),
        Position = UDim2.fromOffset(10, 40),
        BackgroundColor3 = Color3.fromRGB(38, 42, 50),
        BorderSizePixel = 0,
    }, card)
    corner(barBg, 3)

    local barFill = new("Frame", {
        Name = "BarFill",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.ok,
        BorderSizePixel = 0,
    }, barBg)
    corner(barFill, 3)

    local obj = {
        highlight = highlight,
        billboard = billboard,
        nameLabel = card.Name,
        barFill = barFill,
        infoLabel = infoLabel,
        stroke = stroke,
        color = color,
    }
    S.espObjects[plr] = obj
    return obj
end

local function refreshEsp()
    if not S.esp then return end
    local now = os.clock()
    if now - S.espTick < CONFIG.espRefresh then return end
    S.espTick = now

    local _, myRoot = getParts()
    local visibleCount = 0
    table.clear(S.nearby)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local obj = createEsp(plr)
            if obj then
                local dist = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or math.huge
                local visible = root ~= nil and humanoid ~= nil and humanoid.Health > 0
                    and dist <= CONFIG.espMaxDistance
                obj.highlight.Enabled = visible
                obj.billboard.Enabled = visible
                if visible then
                    visibleCount += 1
                    obj.highlight.Adornee = char
                    obj.billboard.Adornee = root
                    local alert = S.invisible and myRoot ~= nil and dist <= CONFIG.proximityRadius
                    if alert then
                        S.nearby[plr] = true
                        obj.stroke.Color = THEME.error
                    else
                        obj.stroke.Color = obj.color
                    end
                    local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                    obj.barFill.Size = UDim2.fromScale(ratio, 1)
                    obj.barFill.BackgroundColor3 = Color3.fromRGB(
                        math.floor(255 * (1 - ratio)),
                        math.floor(70 + 150 * ratio),
                        math.floor(90 + 40 * ratio)
                    )
                    obj.infoLabel.Text = string.format(
                        "%d / %d  |  %d studs",
                        math.floor(humanoid.Health + 0.5),
                        math.floor(humanoid.MaxHealth + 0.5),
                        math.floor(dist + 0.5)
                    )
                else
                    obj.highlight.Adornee = nil
                    obj.billboard.Adornee = nil
                end
            end
        end
    end
    if S.espCount ~= visibleCount then
        S.espCount = visibleCount
        refreshUI()
    end
    for plr in pairs(S.espObjects) do
        if not plr or not plr.Parent then destroyEsp(plr) end
    end
end

local function stopEspLoop()
    if S.espConn then
        S.espConn:Disconnect()
        S.espConn = nil
    end
end

local function startEspLoop()
    stopEspLoop()
    if not S.espFolder or not S.espFolder.Parent then
        S.espFolder = new("Folder", { Name = "ESP_Folder" }, gui)
    end
    clearEsp()
    refreshEsp()
    S.espConn = RunService.Heartbeat:Connect(refreshEsp)
end

local function setEsp(on)
    on = not not on
    if on == S.esp then return true end
    S.esp = on
    if on then
        startEspLoop()
    else
        stopEspLoop()
        clearEsp()
        table.clear(S.nearby)
    end
    refreshUI()
    return true
end

local function toggleEsp()
    return setEsp(not S.esp)
end

-- settings ----------------------------------------------------------------

local function saveSettings()
    if typeof(writefile) ~= "function" then return false, "writefile unavailable" end
    local payload = {
        speed = S.speed,
        walkSpeedValue = S.walkSpeedValue,
        invisible = S.invisible,
        god = S.god,
        esp = S.esp,
        noclip = S.noclip,
        speedMode = S.speedMode,
        antiAfk = S.antiAfk,
        collapsed = S.collapsed,
    }
    local ok, encoded = pcall(function()
        return game:GetService("HttpService"):JSONEncode(payload)
    end)
    if not ok then return false, "encode failed" end
    local wrote, err = pcall(writefile, CONFIG.settingsFile, encoded)
    if not wrote then return false, tostring(err) end
    return true
end

local function loadSettings()
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return false end
    if not isfile(CONFIG.settingsFile) then return false end
    local ok, raw = pcall(readfile, CONFIG.settingsFile)
    if not ok or type(raw) ~= "string" or #raw == 0 then return false end
    local decoded
    pcall(function() decoded = game:GetService("HttpService"):JSONDecode(raw) end)
    if type(decoded) ~= "table" then return false end
    if type(decoded.walkSpeedValue) == "number" then setWalkSpeed(decoded.walkSpeedValue) end
    if type(decoded.speed) == "number" then setFlySpeed(decoded.speed) end
    pcall(function()
        if decoded.speedMode then setSpeedMode(true) end
        if decoded.antiAfk then setAntiAfk(true) end
        if decoded.noclip then setNoclip(true) end
        if decoded.esp then setEsp(true) end
        if decoded.invisible then setInvisible(true) end
        if decoded.god then setGodMode(true) end
    end)
    if type(decoded.collapsed) == "boolean" then setCollapsed(decoded.collapsed) end
    refreshUI()
    return true
end

local function saveFromUI()
    local ok, err = saveSettings()
    if ok then
        notify("Settings saved", "ok")
        UI.status("saved to " .. CONFIG.settingsFile, "ok")
    else
        notify("Save failed: " .. tostring(err), "error")
    end
end

local function loadFromUI()
    if loadSettings() then
        notify("Settings loaded", "ok")
    else
        notify("No saved settings", "warn")
    end
end

local function allOff()
    stopFly()
    stopEspLoop()
    clearEsp()
    table.clear(S.nearby)
    setInvisible(false)
    setGodMode(false)
    setNoclip(false)
    setSpeedMode(false)
    sanitizeWalkSpeed()
    setAntiAfk(false)
    setCollapsed(false)
    refreshUI()
end

-- 5. UI MODULE ------------------------------------------------------------

local function makeCard(parent, height)
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = THEME.panel,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
    }, parent)
    corner(card, 10)
    new("UIStroke", {
        Color = THEME.stroke,
        Thickness = 1,
        Transparency = 0.4,
    }, card)
    return card
end

local function hoverButton(button, base, hover)
    button.MouseEnter:Connect(function()
        if button:GetAttribute("on") then return end
        TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = hover }):Play()
    end)
    button.MouseLeave:Connect(function()
        if button:GetAttribute("on") then return end
        TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = base }):Play()
    end)
end

local function makeToggle(parent, def)
    local button = new("TextButton", {
        Name = def.id,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = THEME.panel,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        Active = true,
    }, parent)
    corner(button, 10)
    new("UIStroke", { Color = THEME.stroke, Thickness = 1, Transparency = 0.4 }, button)

    local dot = new("Frame", {
        Name = "Dot",
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.fromOffset(12, 15),
        BackgroundColor3 = FEATURE_COLOR[def.id] or THEME.accent,
        BorderSizePixel = 0,
    }, button)
    corner(dot, 3)

    new("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 26, 0, 0),
        Size = UDim2.new(1, -120, 1, 0),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = def.label,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, button)

    local chip = new("TextLabel", {
        Name = "Key",
        BackgroundColor3 = Color3.fromRGB(29, 32, 41),
        BackgroundTransparency = 0.15,
        Position = UDim2.new(1, -80, 0, 10),
        Size = UDim2.fromOffset(26, 16),
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        TextColor3 = THEME.muted,
        Text = def.hint or "",
    }, button)
    corner(chip, 5)

    local switch = new("Frame", {
        Name = "Switch",
        Size = UDim2.fromOffset(34, 18),
        Position = UDim2.new(1, -46, 0, 9),
        BackgroundColor3 = THEME.switchOff,
        BorderSizePixel = 0,
    }, button)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, switch)
    local knob = new("Frame", {
        Name = "Knob",
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromOffset(2, 2),
        BackgroundColor3 = THEME.text,
        BorderSizePixel = 0,
    }, switch)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

    local row = {
        id = def.id,
        button = button,
        label = button.Label,
        dot = dot,
        switch = switch,
        knob = knob,
        chip = chip,
        get = def.get,
    }

    button.Activated:Connect(function()
        safeCall(def.label, def.run)
    end)

    button:SetAttribute("on", false)
    hoverButton(button, THEME.panel, THEME.panelHover)
    return row
end

local function makeAction(parent, def)
    local button = new("TextButton", {
        Name = def.id,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = THEME.panel,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        Active = true,
    }, parent)
    corner(button, 10)
    new("UIStroke", { Color = THEME.stroke, Thickness = 1, Transparency = 0.4 }, button)

    new("Frame", {
        Name = "Dot",
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.fromOffset(12, 14),
        BackgroundColor3 = def.color or THEME.dim,
        BorderSizePixel = 0,
    }, button)
    corner(button.Dot, 3)

    new("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 26, 0, 0),
        Size = UDim2.new(1, -86, 1, 0),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = THEME.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = def.label,
    }, button)

    new("TextLabel", {
        Name = "Key",
        BackgroundColor3 = Color3.fromRGB(29, 32, 41),
        BackgroundTransparency = 0.15,
        Position = UDim2.new(1, -44, 0, 9),
        Size = UDim2.fromOffset(26, 16),
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        TextColor3 = THEME.muted,
        Text = def.hint or "",
    }, button)
    corner(button.Key, 5)

    button.Activated:Connect(function()
        safeCall(def.label, def.run)
    end)
    hoverButton(button, THEME.panel, THEME.panelHover)
    return button
end

local function sliderAlpha(def, value)
    local raw = (value - def.min) / math.max(1, def.max - def.min)
    -- Quadratic: a linear track puts the 60 studs default at 1% of 5000 and
    -- makes low speeds untouchable. sqrt gives 60 about 10% of the track.
    return math.sqrt(math.clamp(raw, 0, 1))
end

local function renderSlider(def, value)
    local alpha = sliderAlpha(def, value)
    def.parts.fill.Size = UDim2.fromScale(alpha, 1)
    def.parts.knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    def.parts.value.Text = tostring(math.floor(value + 0.5))
end

local function makeSlider(parent, def)
    local card = makeCard(parent, 44)

    new("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -90, 0, 14),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = THEME.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = def.label,
    }, card)

    local value = new("TextLabel", {
        Name = "Value",
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -64, 0, 8),
        Size = UDim2.fromOffset(52, 14),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = THEME.accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = tostring(def.value),
    }, card)

    local track = new("Frame", {
        Name = "Track",
        Size = UDim2.new(1, -24, 0, 4),
        Position = UDim2.fromOffset(12, 30),
        BackgroundColor3 = THEME.switchOff,
        BorderSizePixel = 0,
    }, card)
    corner(track, 2)

    local fill = new("Frame", {
        Name = "Fill",
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = THEME.accent,
        BorderSizePixel = 0,
    }, track)
    corner(fill, 2)

    local knob = new("Frame", {
        Name = "Knob",
        Size = UDim2.fromOffset(10, 10),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = THEME.text,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, track)
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

    local hit = new("TextButton", {
        Name = "Hit",
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.fromOffset(0, 17),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, card)

    def.parts = { track = track, fill = fill, knob = knob, value = value }
    def.card = card
    def.row = hit

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            UI.activeSlider = def
            UI.applySlider(input.Position.X)
        end
    end)

    renderSlider(def, def.value)
    return def
end

local EXPANDED_SIZE = UDim2.fromOffset(340, 480)
local COLLAPSED_SIZE = UDim2.fromOffset(200, 46)

UI = (function()
    local api = {
        rows = {},
        sliders = {},
        controls = {},
        byId = {},
        activeSlider = nil,
    }

    gui = Instance.new("ScreenGui")
    gui.Name = CONFIG.guiName
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = true
    pcall(function()
        if typeof(protect_gui) == "function" then
            protect_gui(gui)
        elseif syn and typeof(syn.protect_gui) == "function" then
            syn.protect_gui(gui)
        end
    end)
    gui.Parent = (typeof(gethui) == "function" and gethui())
        or LocalPlayer:FindFirstChildOfClass("PlayerGui")
        or LocalPlayer:WaitForChild("PlayerGui", 5)

    local main = new("Frame", {
        Name = "Main",
        Size = EXPANDED_SIZE,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = THEME.bg,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Active = true,
    }, gui)
    -- The panel is the only opaque surface. Every band inside it is transparent:
    -- UICorner does not clip children, so a square fill flush with the edge
    -- paints a dark rectangle over the radius.
    local mainCorner = new("UICorner", { CornerRadius = UDim.new(0, 14) }, main)
    new("UIGradient", {
        Name = "Sheen",
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.panel),
            ColorSequenceKeypoint.new(0.16, THEME.bg),
            ColorSequenceKeypoint.new(0.84, THEME.bg),
            ColorSequenceKeypoint.new(1, THEME.panel),
        }),
    }, main)
    local mainStroke = new("UIStroke", {
        Color = THEME.stroke,
        Thickness = 1,
        Transparency = 0.15,
    }, main)

    local header = new("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, main)

    local drag = new("TextButton", {
        Name = "Drag",
        Size = UDim2.new(1, -76, 0, 46),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 3,
    }, header)

    new("Frame", {
        Name = "Brand",
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.fromOffset(16, 14),
        BackgroundColor3 = THEME.accent,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, header)
    corner(header.Brand, 4)

    local title = new("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(30, 8),
        Size = UDim2.new(1, -120, 0, 17),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = THEME.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "FlyUI",
        ZIndex = 4,
    }, header)

    new("TextLabel", {
        Name = "Subtitle",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(30, 26),
        Size = UDim2.new(1, -120, 0, 12),
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "v" .. CONFIG.version .. "  |  fly / invis / god / esp",
        ZIndex = 4,
    }, header)

    local minButton = new("TextButton", {
        Name = "Minimise",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -64, 0, 10),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.96,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = THEME.muted,
        Text = "-",
        ZIndex = 5,
    }, header)
    corner(minButton, 8)

    local closeButton = new("TextButton", {
        Name = "Close",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -34, 0, 10),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.96,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = THEME.muted,
        Text = "x",
        ZIndex = 5,
    }, header)
    corner(closeButton, 8)

    new("Frame", {
        Name = "Divider",
        Size = UDim2.new(1, -2, 0, 1),
        Position = UDim2.new(0, 1, 1, -1),
        BackgroundColor3 = THEME.stroke,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, header)

    local body = new("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 1, -46),
        Position = UDim2.fromOffset(0, 46),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, main)

    local tabRail = new("Frame", {
        Name = "Tabs",
        Size = UDim2.new(1, -24, 0, 28),
        Position = UDim2.fromOffset(12, 8),
        BackgroundTransparency = 1,
    }, body)

    local function makeTab(index, text, x)
        local button = new("TextButton", {
            Name = "Tab" .. index,
            Size = UDim2.fromOffset(154, 28),
            Position = UDim2.fromOffset(x, 0),
            BackgroundColor3 = THEME.panel,
            BackgroundTransparency = 0.3,
            AutoButtonColor = false,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = THEME.muted,
            Text = text,
        }, tabRail)
        corner(button, 8)
        button.Activated:Connect(function() api.setTab(index) end)
        return button
    end

    local tabs = {
        makeTab(1, "Movement", 0),
        makeTab(2, "Player", 162),
    }

    local search = new("TextBox", {
        Name = "Search",
        Size = UDim2.new(1, -24, 0, 28),
        Position = UDim2.fromOffset(12, 44),
        BackgroundColor3 = THEME.panel,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = THEME.text,
        PlaceholderText = "Search controls",
        PlaceholderColor3 = THEME.dim,
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, body)
    corner(search, 8)
    new("UIStroke", { Color = THEME.stroke, Thickness = 1, Transparency = 0.4 }, search)

    local content = new("ScrollingFrame", {
        Name = "Content",
        Size = UDim2.new(1, 0, 1, -126),
        Position = UDim2.fromOffset(0, 80),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.stroke,
        ScrollBarImageTransparency = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
    }, body)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 8),
    }, content)
    new("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Vertical,
    }, content)

    local footer = new("Frame", {
        Name = "Footer",
        Size = UDim2.new(1, 0, 0, 46),
        Position = UDim2.new(0, 0, 1, -46),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, body)
    new("Frame", {
        Name = "Divider",
        Size = UDim2.new(1, -2, 0, 1),
        Position = UDim2.fromOffset(1, 0),
        BackgroundColor3 = THEME.stroke,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
    }, footer)

    local statusDot = new("Frame", {
        Name = "StatusDot",
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.fromOffset(14, 20),
        BackgroundColor3 = THEME.dim,
        BorderSizePixel = 0,
    }, footer)
    corner(statusDot, 3)

    local statusLabel = new("TextLabel", {
        Name = "Status",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(26, 0),
        Size = UDim2.new(1, -38, 1, 0),
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "idle  |  M minimise",
    }, footer)

    -- UIScale keeps the panel usable on 720p without a second layout.
    local scale = new("UIScale", { Scale = 1 }, main)
    local function updateScale()
        local vp = viewport()
        scale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.8, 1.15)
    end
    updateScale()

    local mobile = new("TextButton", {
        Name = "MobileToggle",
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.fromOffset(12, 44),
        BackgroundColor3 = THEME.accent,
        BackgroundTransparency = 0.05,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Text = "F",
        Visible = UserInputService.TouchEnabled,
        ZIndex = 20,
    }, gui)
    corner(mobile, 12)
    mobile.Activated:Connect(function()
        S.panelOpen = not S.panelOpen
        main.Visible = S.panelOpen
    end)

    api.main = main
    api.corner = mainCorner
    api.body = body
    api.header = header
    api.title = title
    api.search = search
    api.content = content
    api.footer = footer
    api.tabs = tabs
    api.minButton = minButton
    api.closeButton = closeButton
    api.mobile = mobile
    api.scale = scale
    api.activeTab = 1

    -- Controls -------------------------------------------------------------

    local CONTROLS = {
        { kind = "section", tab = 1, section = "FLIGHT", label = "FLIGHT" },
        { kind = "toggle", tab = 1, section = "FLIGHT", id = "fly", label = "Fly", hint = "F",
          get = function() return S.flying end, run = toggleFly },
        { kind = "slider", tab = 1, section = "FLIGHT", id = "fly", label = "Fly speed",
          key = "speed", min = CONFIG.minSpeed, max = CONFIG.maxSpeed, value = S.speed },
        { kind = "section", tab = 1, section = "MOVEMENT", label = "MOVEMENT" },
        { kind = "toggle", tab = 1, section = "MOVEMENT", id = "speed", label = "Speed mode", hint = "H",
          get = function() return S.speedMode end, run = toggleSpeedMode },
        { kind = "slider", tab = 1, section = "MOVEMENT", id = "walk", label = "Walk speed",
          key = "walkSpeedValue", min = CONFIG.minWalkSpeed, max = CONFIG.maxWalkSpeed, value = S.walkSpeedValue },
        { kind = "toggle", tab = 1, section = "MOVEMENT", id = "noclip", label = "Noclip", hint = "N",
          get = function() return S.noclip end, run = toggleNoclip },
        { kind = "toggle", tab = 1, section = "MOVEMENT", id = "afk", label = "Anti-AFK", hint = "B",
          get = function() return S.antiAfk end, run = toggleAntiAfk },

        { kind = "section", tab = 2, section = "VISUALS", label = "VISUALS" },
        { kind = "toggle", tab = 2, section = "VISUALS", id = "invis", label = "Invisible", hint = "I",
          get = function() return S.invisible end, run = toggleInvisible },
        { kind = "toggle", tab = 2, section = "VISUALS", id = "god", label = "God mode", hint = "G",
          get = function() return S.god end, run = toggleGodMode },
        { kind = "toggle", tab = 2, section = "VISUALS", id = "esp", label = "ESP", hint = "V",
          get = function() return S.esp end, run = toggleEsp },

        { kind = "section", tab = 2, section = "SESSION", label = "SESSION" },
        { kind = "action", tab = 2, section = "SESSION", id = "save", label = "Save settings", hint = "P",
          run = saveFromUI },
        { kind = "action", tab = 2, section = "SESSION", id = "load", label = "Load settings", hint = "L",
          run = loadFromUI },
        { kind = "action", tab = 2, section = "SESSION", id = "unload", label = "Unload FlyUI",
          color = THEME.error, run = function() destroy() end },
    }

    local sectionFrames = {}
    local order = 0

    for _, def in ipairs(CONTROLS) do
        order += 1
        def.order = order
        if def.kind == "section" then
            local label = new("TextLabel", {
                Name = def.section,
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                TextColor3 = THEME.dim,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = def.label,
                LayoutOrder = order,
            }, content)
            def.frame = label
            sectionFrames[def.section] = label
        elseif def.kind == "toggle" then
            local row = makeToggle(content, def)
            row.button.LayoutOrder = order
            def.frame = row.button
            def.row = row
            api.rows[#api.rows + 1] = row
            api.byId[def.id] = def
        elseif def.kind == "slider" then
            local slider = makeSlider(content, def)
            slider.card.LayoutOrder = order
            def.frame = slider.card
            def.slider = slider
            api.sliders[def.id] = slider
            api.byId[def.id] = def
        else
            local button = makeAction(content, def)
            button.LayoutOrder = order
            def.frame = button
            api.byId[def.id] = def
        end
        api.controls[#api.controls + 1] = def
    end

    api.controlsById = api.byId

    -- Filtering ------------------------------------------------------------

    local function applyFilter()
        local query = string.lower(search.Text)
        local visibleSections = {}
        for _, def in ipairs(api.controls) do
            if def.kind ~= "section" then
                local tabOk = query ~= "" or def.tab == api.activeTab
                local textOk = query == "" or string.find(string.lower(def.label), query, 1, true) ~= nil
                local visible = tabOk and textOk
                def.frame.Visible = visible
                if visible then visibleSections[def.section] = true end
            end
        end
        for name, frame in pairs(sectionFrames) do
            frame.Visible = visibleSections[name] == true
        end
    end

    local function styleTabs()
        for index, button in ipairs(tabs) do
            local active = index == api.activeTab
            button.BackgroundColor3 = active and THEME.accent or THEME.panel
            button.BackgroundTransparency = active and 0.78 or 0.3
            button.TextColor3 = active and THEME.text or THEME.muted
        end
        applyFilter()
    end

    function api.setTab(index)
        api.activeTab = index
        styleTabs()
    end

    function api.setQuery(text)
        search.Text = text
        applyFilter()
    end

    search:GetPropertyChangedSignal("Text"):Connect(applyFilter)

    -- Rendering ------------------------------------------------------------

    function api.setRow(row, on)
        row.button:SetAttribute("on", on)
        row.label.TextColor3 = on and THEME.text or THEME.muted
        row.dot.BackgroundColor3 = on and (FEATURE_COLOR[row.id] or THEME.accent) or THEME.dim
        TweenService:Create(row.button, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = on and THEME.rowOn or THEME.panel,
            BackgroundTransparency = on and 0.18 or 0.3,
        }):Play()
        TweenService:Create(row.switch, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = on and THEME.accent or THEME.switchOff,
        }):Play()
        TweenService:Create(row.knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = on and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2),
        }):Play()
    end

    function api.setSlider(def, value)
        renderSlider(def, value)
    end

    local statusToken = 0
    function api.status(text, kind)
        statusToken += 1
        local token = statusToken
        statusLabel.Text = text
        statusLabel.TextColor3 = kind == "error" and THEME.error
            or kind == "warn" and THEME.warn
            or kind == "ok" and THEME.ok
            or THEME.muted
        statusDot.BackgroundColor3 = kind == "error" and THEME.error
            or kind == "warn" and THEME.warn
            or kind == "ok" and THEME.ok
            or THEME.dim
        if kind then
            task.delay(4, function()
                if token == statusToken then refreshUI() end
            end)
        end
    end

    local toastFrame
    function api.toast(text, kind)
        if not gui then return end
        if toastFrame then toastFrame:Destroy() end
        local color = kind == "error" and THEME.error or kind == "warn" and THEME.warn or THEME.ok
        local frame = new("Frame", {
            Name = "Toast",
            Size = UDim2.fromOffset(320, 34),
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -24),
            BackgroundColor3 = THEME.panel,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 50,
        }, gui)
        corner(frame, 10)
        local stroke = new("UIStroke", { Color = color, Transparency = 1, Thickness = 1 }, frame)
        new("Frame", {
            Name = "Dot",
            Size = UDim2.fromOffset(6, 6),
            Position = UDim2.fromOffset(14, 14),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
        }, frame)
        corner(frame.Dot, 3)
        new("TextLabel", {
            Name = "Text",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(28, 0),
            Size = UDim2.new(1, -40, 1, 0),
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = THEME.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = text,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, frame)
        toastFrame = frame
        TweenService:Create(frame, TweenInfo.new(0.15), { BackgroundTransparency = 0.06 }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.15), { Transparency = 0.35 }):Play()
        task.delay(2.4, function()
            if toastFrame ~= frame then return end
            TweenService:Create(frame, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
            task.delay(0.25, function()
                if toastFrame == frame then toastFrame = nil end
                frame:Destroy()
            end)
        end)
    end

    api.applySlider = function(x)
        local def = api.activeSlider
        if not def then return end
        local absolute = def.parts.track.AbsolutePosition
        local width = def.parts.track.AbsoluteSize.X
        if width <= 0 then return end
        local alpha = math.clamp((x - absolute.X) / width, 0, 1)
        local value = math.floor(def.min + (def.max - def.min) * alpha * alpha + 0.5)
        if def.id == "fly" then
            setFlySpeed(value)
        else
            setWalkSpeed(value)
        end
    end

    -- Tabs ----------------------------------------------------------------

    styleTabs()

    -- Window controls -----------------------------------------------------

    minButton.Activated:Connect(function() setCollapsed(not S.collapsed) end)
    closeButton.Activated:Connect(function()
        if not S.collapsed then destroy() return end
        setCollapsed(false)
    end)

    -- Drag ----------------------------------------------------------------

    local dragging = false
    local dragOffset = Vector2.new()
    local function panelCenter()
        local size = main.AbsoluteSize
        return Vector2.new(main.AbsolutePosition.X + size.X / 2, main.AbsolutePosition.Y + size.Y / 2)
    end
    local function movePanel(position)
        local vp = viewport()
        local size = main.AbsoluteSize
        local target = position + dragOffset
        local x = math.clamp(target.X, size.X / 2 + 8, vp.X - size.X / 2 - 8)
        local y = math.clamp(target.Y, size.Y / 2 + 8, vp.Y - size.Y / 2 - 8)
        main.Position = UDim2.fromOffset(x, y)
    end
    drag.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragOffset = panelCenter() - Vector2.new(input.Position.X, input.Position.Y)
        end
    end)
    api.stopDrag = function() dragging = false end
    api.isDragging = function() return dragging end
    api.movePanel = movePanel
    api.updateScale = updateScale

    api.unmount = function()
        if gui then
            gui:Destroy()
            gui = nil
        end
    end

    return api
end)()

refreshUI = function()
    if not UI then return end
    for _, row in ipairs(UI.rows) do
        UI.setRow(row, row.get())
    end
    UI.setSlider(UI.sliders.fly, S.speed)
    UI.setSlider(UI.sliders.walk, S.walkSpeedValue)
    local active = 0
    for _, on in ipairs({ S.flying, S.invisible, S.god, S.esp, S.noclip, S.speedMode, S.antiAfk }) do
        if on then active += 1 end
    end
    local text
    if S.flying then
        text = string.format("flying at %d  |  M minimise", S.speed)
    elseif active > 0 then
        text = string.format("%d active  |  M minimise  |  P save", active)
    else
        text = "idle  |  M minimise  |  P save"
    end
    UI.status(text)
end

notify = function(text, kind)
    if UI then UI.toast(text, kind) end
end

setCollapsed = function(on)
    on = not not on
    if on == S.collapsed then return end
    S.collapsed = on
    UI.body.Visible = not on
    UI.minButton.Text = on and "+" or "-"
    local target = on and COLLAPSED_SIZE or EXPANDED_SIZE
    TweenService:Create(UI.main, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = target,
    }):Play()
    if UI.corner then
        -- 46px tall when collapsed: a half-height radius makes it a pill
        -- instead of a rounded rectangle with hard shoulders.
        TweenService:Create(UI.corner, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            CornerRadius = UDim.new(0, on and 23 or 14),
        }):Play()
    end
    task.delay(0.2, function()
        if not UI then return end
        local vp = viewport()
        local size = UI.main.AbsoluteSize
        local center = Vector2.new(UI.main.AbsolutePosition.X + size.X / 2, UI.main.AbsolutePosition.Y + size.Y / 2)
        local x = math.clamp(center.X, size.X / 2 + 8, vp.X - size.X / 2 - 8)
        local y = math.clamp(center.Y, size.Y / 2 + 8, vp.Y - size.Y / 2 - 8)
        UI.main.Position = UDim2.fromOffset(x, y)
    end)
    return true
end

-- 6. INPUT ----------------------------------------------------------------

local function handleKeyDown(keyCode)
    if UserInputService:GetFocusedTextBox() then return false end
    local actions = {
        [CONFIG.toggleKey] = { "FLY", toggleFly },
        [CONFIG.invisKey] = { "INVIS", toggleInvisible },
        [CONFIG.godKey] = { "GOD", toggleGodMode },
        [CONFIG.espKey] = { "ESP", toggleEsp },
        [CONFIG.noclipKey] = { "NOCLIP", toggleNoclip },
        [CONFIG.speedKey] = { "SPEED", toggleSpeedMode },
        [CONFIG.antiAfkKey] = { "ANTI-AFK", toggleAntiAfk },
        [CONFIG.minimizeKey] = { "MINIMISE", function() return setCollapsed(not S.collapsed) end },
        [CONFIG.saveKey] = { "SAVE", saveFromUI },
        [CONFIG.loadKey] = { "LOAD", loadFromUI },
    }
    local entry = actions[keyCode]
    if entry then
        safeCall(entry[1], entry[2])
        return true
    end
    local action = KEYMAP[keyCode]
    if action then
        keys[action] = true
        return true
    end
    return false
end

connect(UserInputService.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        handleKeyDown(input.KeyCode)
    end
end)

connect(UserInputService.InputEnded, function(input)
    local action = KEYMAP[input.KeyCode]
    if action then keys[action] = false end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        UI.stopDrag()
        UI.activeSlider = nil
    end
end)

connect(UserInputService.InputChanged, function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if UI.isDragging() then UI.movePanel(Vector2.new(input.Position.X, input.Position.Y)) end
        if UI.activeSlider then UI.applySlider(input.Position.X) end
    elseif input.UserInputType == Enum.UserInputType.Touch then
        if UI.isDragging() then UI.movePanel(Vector2.new(input.Position.X, input.Position.Y)) end
        if UI.activeSlider then UI.applySlider(input.Position.X) end
    end
end)

connect(UserInputService.WindowFocusReleased, function()
    table.clear(keys)
    UI.stopDrag()
    UI.activeSlider = nil
end)

connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    pcall(UI.updateScale)
end)

-- 7. CHARACTER LIFECYCLE --------------------------------------------------

local function bindCharacter(char)
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
    if not humanoid then return end
    connectChar(humanoid.Died, function()
        if S.flying then stopFly() end
        if S.god then task.defer(pinGod) end
    end)
end

if LocalPlayer.Character then
    bindCharacter(LocalPlayer.Character)
end

connect(LocalPlayer.CharacterAdded, function(char)
    if S.flying then stopFly() end
    disconnectChar()
    stopInvisLoop()
    stopGodLoop()
    stopSpeedLoop()
    if S.noclip then stopNoclip() end
    table.clear(S.invisSnapshot)
    table.clear(S.invisApplied)
    table.clear(S.noclipSnapshot)
    S.originalWalkSpeed = nil
    S.espTick = 0
    bindCharacter(char)
    -- The server has had a second to apply its own WalkSpeed by now; if it is
    -- still an order of magnitude above the declared default, it is residue.
    task.delay(1, sanitizeWalkSpeed)
    if S.god then startGodLoop() end
    if S.speedMode then
        task.defer(function()
            if S.speedMode and LocalPlayer.Character == char then startSpeedLoop() end
        end)
    end
    if S.invisible then
        task.defer(function()
            if S.invisible and LocalPlayer.Character == char then startInvisLoop() end
        end)
    end
    if S.noclip then
        task.defer(function()
            if S.noclip and LocalPlayer.Character == char then startNoclip() end
        end)
    end
end)

connect(Players.PlayerRemoving, function(plr)
    destroyEsp(plr)
    S.nearby[plr] = nil
end)

-- 8. DESTROY + API --------------------------------------------------------

destroy = function()
    stopFly()
    stopInvisLoop()
    stopGodLoop()
    stopEspLoop()
    stopNoclip()
    stopSpeedLoop()
    stopAntiAfk()
    clearEsp()
    disconnectChar()
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)
    local humanoid, root = getParts()
    if humanoid then
        humanoid.PlatformStand = false
        relaxHumanoid(humanoid)
        if humanoid.Health > humanoid.MaxHealth then
            pcall(function() humanoid.Health = humanoid.MaxHealth end)
        end
    end
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    local char = getCharacter()
    if char then revealCharacter(char) end
    table.clear(S.invisSnapshot)
    table.clear(S.invisApplied)
    table.clear(S.humSnapshot)
    table.clear(S.noclipSnapshot)
    table.clear(S.nearby)
    if UI then
        UI.unmount()
        UI = nil
    end
    gui = nil
    if ENV.__FlyUI == M then ENV.__FlyUI = nil end
end

M = {
    version = CONFIG.version,
    state = S,
    keys = keys,
    config = CONFIG,
    start = startFly,
    stop = stopFly,
    toggle = toggleFly,
    computeMoveVector = computeMoveVector,
    setFlySpeed = setFlySpeed,
    getSpeed = function() return S.speed end,
    isFlying = function() return S.flying end,
    setInvisible = setInvisible,
    toggleInvisible = toggleInvisible,
    isInvisible = function() return S.invisible end,
    setGodMode = setGodMode,
    toggleGodMode = toggleGodMode,
    isGodMode = function() return S.god end,
    setEsp = setEsp,
    toggleEsp = toggleEsp,
    isEsp = function() return S.esp end,
    setNoclip = setNoclip,
    toggleNoclip = toggleNoclip,
    isNoclip = function() return S.noclip end,
    setSpeedMode = setSpeedMode,
    toggleSpeedMode = toggleSpeedMode,
    isSpeedMode = function() return S.speedMode end,
    setWalkSpeed = setWalkSpeed,
    resetWalkSpeed = resetWalkSpeed,
    sanitizeWalkSpeed = sanitizeWalkSpeed,
    setAntiAfk = setAntiAfk,
    toggleAntiAfk = toggleAntiAfk,
    isAntiAfk = function() return S.antiAfk end,
    saveSettings = saveSettings,
    loadSettings = loadSettings,
    allOff = allOff,
    setCollapsed = function(on) return setCollapsed(on) end,
    toggleCollapsed = function() return setCollapsed(not S.collapsed) end,
    isCollapsed = function() return S.collapsed end,
    keypress = handleKeyDown,
    toast = function(text, kind) notify(text, kind) end,
    getGui = function() return gui end,
    ui = function() return UI end,
    destroy = destroy,
}

ENV.__FlyUI = M

-- 9. SELF-TEST ------------------------------------------------------------

local RUN_TESTS = false

local function runSelfTests()
    local pass, fail = 0, 0
    local function check(name, fn)
        local ok, err = pcall(fn)
        if ok then
            pass += 1
            print(string.format("[FlyUI] PASS  %s", name))
        else
            fail += 1
            warn(string.format("[FlyUI] FAIL  %s -> %s", name, tostring(err)))
        end
    end
    local function expect(cond, fmt, ...)
        if not cond then error(string.format(fmt, ...), 2) end
    end

    check("ui tree", function()
        expect(UI ~= nil and UI.main ~= nil, "UI missing")
        expect(UI.main:FindFirstChild("Header") ~= nil, "Header missing")
        expect(UI.main.Body ~= nil and UI.main.Body.Content ~= nil, "content missing")
        expect(#UI.rows == 7, "expected 7 toggle rows, got %d", #UI.rows)
        expect(UI.sliders.fly ~= nil and UI.sliders.walk ~= nil, "sliders missing")
        for _, row in ipairs(UI.rows) do
            expect(row.button.ClassName == "TextButton", "row %s is not a button", row.id)
        end
    end)

    check("collapse round trip", function()
        local before = S.collapsed
        setCollapsed(true)
        expect(S.collapsed == true, "not collapsed")
        expect(UI.body.Visible == false, "body still visible")
        setCollapsed(false)
        expect(S.collapsed == false, "not restored")
        expect(UI.body.Visible == true, "body still hidden")
        S.collapsed = before
    end)

    check("rounded shell", function()
        local radius = UI.main:FindFirstChildOfClass("UICorner")
        expect(radius ~= nil, "main has no UICorner")
        expect(radius.CornerRadius.Offset >= 14, "main radius %d", radius.CornerRadius.Offset)
        expect(UI.header.BackgroundTransparency >= 1, "header paints a square band")
        expect(UI.footer.BackgroundTransparency >= 1, "footer paints a square band")

        local bare = {}
        for _, inst in ipairs(UI.main:GetDescendants()) do
            local paints = inst:IsA("GuiObject") and inst.BackgroundTransparency < 1
            local hairline = inst:IsA("GuiObject")
                and (inst.AbsoluteSize.X < 3 or inst.AbsoluteSize.Y < 3)
            if paints and not hairline and inst:FindFirstChildOfClass("UICorner") == nil then
                bare[#bare + 1] = inst.Name
            end
        end
        expect(#bare == 0, "square fills: %s", table.concat(bare, ", "))

        local wasCollapsed = S.collapsed
        setCollapsed(true)
        task.wait(0.25)
        expect(radius.CornerRadius.Offset == 23, "collapsed radius %d", radius.CornerRadius.Offset)
        setCollapsed(false)
        task.wait(0.25)
        expect(radius.CornerRadius.Offset == 14, "expanded radius %d", radius.CornerRadius.Offset)
        S.collapsed = wasCollapsed
    end)

    check("tab and search filter", function()
        UI.setTab(2)
        expect(UI.byId.esp.frame.Visible == true, "esp hidden on Player tab")
        expect(UI.byId.fly.frame.Visible == false, "fly visible on Player tab")
        UI.setQuery("esp")
        expect(UI.byId.esp.frame.Visible == true, "esp filtered out")
        expect(UI.byId.god.frame.Visible == false, "god visible with query esp")
        UI.setQuery("")
        UI.setTab(1)
        expect(UI.byId.fly.frame.Visible == true, "fly hidden after reset")
    end)

    check("sliders update state", function()
        local oldFly, oldWalk = S.speed, S.walkSpeedValue
        setFlySpeed(123)
        setWalkSpeed(222)
        expect(S.speed == 123, "fly state %d", S.speed)
        expect(S.walkSpeedValue == 222, "walk state %d", S.walkSpeedValue)
        expect(UI.sliders.fly.parts.value.Text == "123", "fly label %s", UI.sliders.fly.parts.value.Text)
        expect(UI.sliders.walk.parts.value.Text == "222", "walk label %s", UI.sliders.walk.parts.value.Text)
        setFlySpeed(oldFly)
        setWalkSpeed(oldWalk)
    end)

    check("fly drives the root", function()
        local humanoid, root = getParts()
        expect(humanoid ~= nil and root ~= nil, "no live character")
        local oldSpeed = S.speed
        setFlySpeed(60)
        startFly()
        expect(S.flying == true and S.flyConn ~= nil, "fly not started")
        task.wait(0.1)
        keys.forward = true
        task.wait(0.2)
        local velocity = root.AssemblyLinearVelocity.Magnitude
        keys.forward = false
        expect(humanoid.PlatformStand == true, "PlatformStand not set")
        expect(velocity > 1, "velocity %.3f", velocity)
        stopFly()
        setFlySpeed(oldSpeed)
        expect(S.flying == false and S.flyConn == nil, "fly not stopped")
        expect(humanoid.PlatformStand == false, "PlatformStand not cleared")
    end)

    check("invis restores the rig", function()
        local char = getCharacter()
        expect(char ~= nil, "no live character")
        local base = {}
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") then
                base[inst] = {
                    transparency = inst.Transparency,
                    ltm = inst.LocalTransparencyModifier,
                    canQuery = inst.CanQuery,
                }
            end
        end
        for _ = 1, 3 do
            setInvisible(true)
            task.wait(0.08)
            setInvisible(false)
            task.wait(0.08)
        end
        local bad = 0
        for inst, want in pairs(base) do
            if inst.Parent then
                if math.abs(inst.Transparency - want.transparency) > 1e-3
                    or math.abs(inst.LocalTransparencyModifier - want.ltm) > 1e-3
                    or inst.CanQuery ~= want.canQuery then
                    bad += 1
                end
            end
        end
        expect(bad == 0, "%d part(s) not restored", bad)
        expect(next(S.invisSnapshot) == nil, "invisSnapshot not cleared")
        expect(next(S.invisApplied) == nil, "invisApplied not cleared")
    end)

    check("god pins health and restores flags", function()
        local humanoid = getHumanoid()
        expect(humanoid ~= nil, "no humanoid")
        local breakJoints = humanoid.BreakJointsOnDeath
        setGodMode(true)
        expect(humanoid.BreakJointsOnDeath == false, "BreakJointsOnDeath not disabled")
        humanoid.Health = math.max(1, humanoid.MaxHealth * 0.5)
        task.wait(0.35)
        expect(humanoid.Health >= humanoid.MaxHealth - 0.01,
            "health %.1f / %.1f", humanoid.Health, humanoid.MaxHealth)
        setGodMode(false)
        expect(humanoid.BreakJointsOnDeath == breakJoints, "BreakJointsOnDeath not restored")
        expect(next(S.humSnapshot) == nil, "humSnapshot not cleared")
    end)

    check("noclip restores collisions", function()
        local char = getCharacter()
        expect(char ~= nil, "no live character")
        local base = {}
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") then base[inst] = inst.CanCollide end
        end
        setNoclip(true)
        task.wait(0.12)
        local blocked = 0
        for part in pairs(base) do
            if part.Parent and part.CanCollide then blocked += 1 end
        end
        setNoclip(false)
        task.wait(0.05)
        local wrong = 0
        for part, collide in pairs(base) do
            if part.Parent and part.CanCollide ~= collide then wrong += 1 end
        end
        expect(blocked == 0, "%d part(s) still colliding while noclip", blocked)
        expect(wrong == 0, "%d part(s) kept the noclip value", wrong)
        expect(next(S.noclipSnapshot) == nil, "noclipSnapshot not cleared")
    end)

    check("esp lifecycle", function()
        setEsp(false)
        expect(S.esp == false, "ESP not off")
        setEsp(true)
        expect(S.esp == true, "ESP not on")
        expect(S.espFolder ~= nil and S.espFolder.Parent ~= nil, "ESP_Folder missing")
        task.wait(0.2)
        setEsp(false)
        expect(S.esp == false, "ESP not off")
        expect(next(S.espObjects) == nil, "ESP objects not cleared")
    end)

    check("walk speed applies and restores", function()
        local humanoid = getHumanoid()
        expect(humanoid ~= nil, "no humanoid")
        if S.speedMode then setSpeedMode(false) end
        task.wait(0.05)
        local before = humanoid.WalkSpeed
        setWalkSpeed(77)
        setSpeedMode(true)
        task.wait(0.15)
        expect(math.abs(humanoid.WalkSpeed - 77) < 0.5, "WalkSpeed %.1f", humanoid.WalkSpeed)
        setSpeedMode(false)
        task.wait(0.05)
        expect(math.abs(humanoid.WalkSpeed - before) < 1,
            "WalkSpeed %.1f, wanted %.1f", humanoid.WalkSpeed, before)
    end)

    check("walk speed residue cleared", function()
        local humanoid = getHumanoid()
        expect(humanoid ~= nil, "no humanoid")
        if S.speedMode then setSpeedMode(false) end
        local baseline = baselineWalkSpeed(humanoid)
        local before = humanoid.WalkSpeed
        humanoid.WalkSpeed = baseline * 20 + 100
        expect(sanitizeWalkSpeed() == true, "sanitizer did not fire")
        expect(math.abs(humanoid.WalkSpeed - baseline) < 1,
            "residue left %.1f, wanted %.1f", humanoid.WalkSpeed, baseline)
        humanoid.WalkSpeed = before
    end)

    check("anti-afk on and off", function()
        setAntiAfk(true)
        expect(S.antiAfk == true and S.antiAfkConn ~= nil, "Idled not connected")
        setAntiAfk(false)
        expect(S.antiAfkConn == nil, "Idled connection leaked")
    end)

    check("settings round trip", function()
        if typeof(writefile) ~= "function" or typeof(isfile) ~= "function" then
            return
        end
        local oldFly, oldWalk = S.speed, S.walkSpeedValue
        setFlySpeed(321)
        setWalkSpeed(222)
        expect(saveSettings() == true, "save failed")
        setFlySpeed(60)
        setWalkSpeed(32)
        expect(loadSettings() == true, "load failed")
        expect(S.speed == 321, "loaded fly %d", S.speed)
        expect(S.walkSpeedValue == 222, "loaded walk %d", S.walkSpeedValue)
        setFlySpeed(oldFly)
        setWalkSpeed(oldWalk)
        pcall(saveSettings)
    end)

    check("keypress routes", function()
        local collapsed = S.collapsed
        expect(M.keypress(Enum.KeyCode.M) == true, "M not handled")
        expect(S.collapsed ~= collapsed, "M did not toggle collapse")
        M.keypress(Enum.KeyCode.M)
        expect(S.collapsed == collapsed, "M did not restore")
        expect(M.keypress(Enum.KeyCode.F) == true, "F not handled")
        expect(S.flying == true, "F did not start fly")
        M.keypress(Enum.KeyCode.F)
        expect(S.flying == false, "F did not stop fly")
    end)

    allOff()
    print(string.format("[FlyUI] tests: %d passed, %d failed", pass, fail))
    return pass, fail
end

M.runTests = runSelfTests

-- 10. STARTUP -------------------------------------------------------------

setFlySpeed(S.speed)
setWalkSpeed(S.walkSpeedValue)
refreshUI()

task.defer(function()
    if RUN_TESTS then runSelfTests() end
    if loadSettings() then
        notify("Loaded " .. CONFIG.settingsFile, "ok")
    end
    -- Saved settings may enable speed mode, in which case the guard steps
    -- aside; otherwise this clears a residue WalkSpeed on the first load.
    task.delay(0.5, sanitizeWalkSpeed)
end)
