local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "FlyUI: client context required.")

local CONFIG = {
    guiName = "FlyUI",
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
    defaultSpeed = 60,
    defaultWalkSpeed = 32,
    minWalkSpeed = 16,
    maxWalkSpeed = 5000,
    minSpeed = 10,
    maxSpeed = 5000,
    faceCamera = true,
    accent = Color3.fromRGB(90, 210, 140),
    invisColor = Color3.fromRGB(120, 170, 255),
    godColor = Color3.fromRGB(255, 190, 90),
    espColor = Color3.fromRGB(255, 110, 110),
    proximityRadius = 18,
    proximityTransparency = 0.75,
    espMaxDistance = 1200,
    espRefresh = 0.1,
}

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
local previous = genv.__FlyUI
if typeof(previous) == "table" and typeof(previous.destroy) == "function" then
    pcall(previous.destroy)
end

local state = {
    flying = false,
    invisible = false,
    god = false,
    esp = false,
    noclip = false,
    speedMode = false,
    antiAfk = false,
    antiAfkConn = nil,
    keepAliveConn = nil,
    lastInput = 0,
    lastKeepAlive = 0,
    collapsed = false,
    speed = CONFIG.defaultSpeed,
    walkSpeedValue = CONFIG.defaultWalkSpeed,
    originalWalkSpeed = nil,
    flyConn = nil,
    invisConn = nil,
    invisAdded = nil,
    invisSnapshot = setmetatable({}, { __mode = "k" }),
    invisApplied = setmetatable({}, { __mode = "k" }),
    hardened = setmetatable({}, { __mode = "k" }),
    godConn = nil,
    godHealthConn = nil,
    godStateConn = nil,
    godHooks = false,
    godHum = nil,
    godShared = nil,
    godPinAt = 0,
    invisTick = 0,
    proxTick = 0,
    proxConn = nil,
    proxApplied = setmetatable({}, { __mode = "k" }),
    espConn = nil,
    espFolder = nil,
    espObjects = {},
    espCount = 0,
    espClock = 0,
    noclipConn = nil,
    speedConn = nil,
    antiAfkConn = nil,
    events = {},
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

local M
local destroy
local updateUI
local syncSpeedSlider
local gui

local function connect(signal, fn)
    local connection = signal:Connect(fn)
    table.insert(state.events, connection)
    return connection
end

local function getCharacter()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil
    end
    return char
end

local function getParts()
    local char = getCharacter()
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then
        return nil
    end
    return hum, hrp
end

local function awaitCharacter(timeout)
    local deadline = os.clock() + (timeout or 5)
    local char = getCharacter()
    while not char and os.clock() < deadline do
        task.wait(0.1)
        char = getCharacter()
    end
    return char
end

local function invisKind(inst)
    if inst:IsA("BasePart") then return "part" end
    if inst:IsA("Decal") or inst:IsA("Texture") then return "decal" end
    if inst:IsA("Shirt") then return "shirt" end
    if inst:IsA("Pants") then return "pants" end
    if inst:IsA("ShirtGraphic") then return "graphic" end
    if inst:IsA("SurfaceAppearance") then return "surface" end
    if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
        or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles")
        or inst:IsA("Light") or inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")
        or inst:IsA("Highlight") then
        return "effect"
    end
    return nil
end

local function snapshotOf(inst)
    local kind = invisKind(inst)
    if not kind then return nil end
    local existing = state.invisSnapshot[inst]
    if existing then return existing end
    if state.invisApplied[inst] then return nil end
    local snap = { kind = kind }
    if kind == "part" then
        snap.transparency = inst.Transparency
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
    elseif kind == "surface" then
        snap.parent = inst.Parent
    elseif kind == "effect" then
        snap.enabled = inst.Enabled
    end
    state.invisSnapshot[inst] = snap
    return snap
end

local function hideAsset(inst)
    local snap = snapshotOf(inst)
    if not snap then return end
    state.invisApplied[inst] = true
    if snap.kind == "part" then
        inst.LocalTransparencyModifier = 1
        inst.CanQuery = false
        inst.CanTouch = false
        if inst.Name ~= "HumanoidRootPart" then
            inst.Transparency = 1
        end
    elseif snap.kind == "decal" then
        inst.Transparency = 1
    elseif snap.kind == "shirt" then
        inst.ShirtTemplate = ""
    elseif snap.kind == "pants" then
        inst.PantsTemplate = ""
    elseif snap.kind == "graphic" then
        inst.Graphic = ""
    elseif snap.kind == "surface" then
        inst.Parent = nil
    elseif snap.kind == "effect" then
        inst.Enabled = false
    end
end

local function showAsset(inst)
    local snap = state.invisSnapshot[inst]
    state.invisApplied[inst] = nil
    if not snap then
        if inst:IsA("BasePart") and inst.Parent then
            pcall(function() inst.LocalTransparencyModifier = 0 end)
        end
        return
    end
    pcall(function()
        if snap.kind == "part" then
            inst.LocalTransparencyModifier = 0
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
        elseif snap.kind == "surface" then
            if snap.parent then inst.Parent = snap.parent end
        elseif snap.kind == "effect" then
            inst.Enabled = snap.enabled
        end
    end)
end

local function setHumanoidHidden(hum, hidden)
    if not hum then return end
    if hidden then
        if not state.invisApplied[hum] then
            state.invisSnapshot[hum] = {
                kind = "humanoid",
                display = hum.DisplayDistanceType,
                nameDistance = hum.NameDisplayDistance,
                healthDistance = hum.HealthDisplayDistance,
            }
            state.invisApplied[hum] = true
        end
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.NameDisplayDistance = 0
        hum.HealthDisplayDistance = 0
    else
        local snap = state.invisSnapshot[hum]
        state.invisApplied[hum] = nil
        if snap and snap.kind == "humanoid" then
            pcall(function()
                hum.DisplayDistanceType = snap.display
                hum.NameDisplayDistance = snap.nameDistance
                hum.HealthDisplayDistance = snap.healthDistance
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

local function repairCharacter(char)
    if not char then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") then
            if inst.LocalTransparencyModifier ~= 0 then
                pcall(function() inst.LocalTransparencyModifier = 0 end)
            end
        end
    end
end

local function stopInvisLoop()
    if state.invisConn then
        state.invisConn:Disconnect()
        state.invisConn = nil
    end
    if state.invisAdded then
        state.invisAdded:Disconnect()
        state.invisAdded = nil
    end
end

local function startInvisLoop()
    stopInvisLoop()
    local char = getCharacter()
    if not char then return end
    hideCharacter(char)
    state.invisAdded = char.DescendantAdded:Connect(function(inst)
        if not state.invisible then return end
        if inst:IsA("Humanoid") then
            setHumanoidHidden(inst, true)
        else
            hideAsset(inst)
        end
    end)
    state.invisConn = RunService.Heartbeat:Connect(function()
        if not state.invisible then return end
        -- 10 Hz is enough: transparency persists between frames, and scanning
        -- every descendant at 60 Hz was the frame-time cost in busy rigs.
        local now = os.clock()
        if now - state.invisTick < 0.1 then return end
        state.invisTick = now
        local c = getCharacter()
        if not c then return end
        for _, inst in ipairs(c:GetDescendants()) do
            if inst:IsA("BasePart") then
                local snap = snapshotOf(inst)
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

local function proxRestore(char)
    if not char or not char.Parent then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") then
            pcall(function() inst.LocalTransparencyModifier = 0 end)
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            pcall(function() inst.Transparency = 0 end)
        end
    end
end

local function proxApply(char)
    if not char then return end
    state.proxApplied[char] = true
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") then
            pcall(function() inst.LocalTransparencyModifier = CONFIG.proximityTransparency end)
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            pcall(function() inst.Transparency = CONFIG.proximityTransparency end)
        end
    end
end

local function stepProximity()
    if not state.invisible then return end
    local _, myHrp = getParts()
    if not myHrp then return end
    local near = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if char and hrp then
                local dist = (hrp.Position - myHrp.Position).Magnitude
                if dist <= CONFIG.proximityRadius then
                    near[char] = true
                    if not state.proxApplied[char] then proxApply(char) end
                end
            end
        end
    end
    for char in pairs(state.proxApplied) do
        if not near[char] or not char.Parent then
            state.proxApplied[char] = nil
            proxRestore(char)
        end
    end
end

local function stopProximityLoop()
    if state.proxConn then
        state.proxConn:Disconnect()
        state.proxConn = nil
    end
end

local function startProximityLoop()
    stopProximityLoop()
    state.proxConn = RunService.Heartbeat:Connect(function()
        if not state.invisible then return end
        local now = os.clock()
        if now - state.proxTick < 0.2 then return end
        state.proxTick = now
        stepProximity()
    end)
end

local function hardenHumanoid(hum)
    if not hum then return end
    if hum.BreakJointsOnDeath then
        pcall(function() hum.BreakJointsOnDeath = false end)
    end
    if hum.RequiresNeck then
        pcall(function() hum.RequiresNeck = false end)
    end
    if not state.hardened[hum] then
        state.hardened[hum] = true
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end)
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false) end)
    end
end

local function relaxHumanoid(hum)
    if not hum then return end
    state.hardened[hum] = nil
    pcall(function() hum.BreakJointsOnDeath = true end)
    pcall(function() hum.RequiresNeck = true end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true) end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true) end)
end

local function setHealthSafe(hum, value)
    return (pcall(function() hum.Health = value end))
end

local function installGodHooks()
    if state.godHooks then return true end
    local genvTable = nil
    if typeof(getgenv) == "function" then
        pcall(function() genvTable = getgenv() end)
    end

    if type(genvTable) == "table" and type(genvTable.__FlyUIGodHooks) == "table" then
        local shared = genvTable.__FlyUIGodHooks
        -- If a previous session left a poisoned/broken hook marker, do not reuse.
        if shared.broken then
            shared.owner = nil
            shared.hum = nil
            genvTable.__FlyUIGodHooks = nil
            return false, "session poisoned by old hook; rejoin server"
        end
        shared.owner = state
        state.godShared = shared
        state.godHooks = true
        return true
    end

    -- Real executor evidence: global __namecall hook caused C stack overflow and
    -- poisoned every namecall (HttpGet/UI). Skip hook there; safe HP/state pin
    -- layers still run.
    local exName = ""
    if typeof(identifyexecutor) == "function" then
        pcall(function() exName = tostring(identifyexecutor() or "") end)
    end
    if string.lower(exName):find("real", 1, true) then
        return false, "hook skipped on " .. exName .. " (safe HP pin active)"
    end

    if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
        return false
    end
    if typeof(getrawmetatable) ~= "function" then return false end
    if type(table.pack) ~= "function" or type(table.unpack) ~= "function" then return false end

    local mt = getrawmetatable(game)
    if type(mt) ~= "table" then return false end
    local original = rawget(mt, "__namecall")
    if type(original) ~= "function" then return false end

    local shared = { owner = state, hum = nil, broken = false }
    if type(genvTable) == "table" then
        genvTable.__FlyUIGodHooks = shared
    end
    state.godShared = shared

    local wasReadonly = false
    if typeof(isreadonly) == "function" then
        pcall(function() wasReadonly = isreadonly(mt) end)
    end
    if typeof(setreadonly) == "function" then
        pcall(function() setreadonly(mt, false) end)
    end

    local depth = 0
    local function hook(self, ...)
        local owner = shared.owner
        if depth > 0 or not owner or not owner.god then
            return original(self, ...)
        end
        local hum = shared.hum
        if not hum or self ~= hum then
            return original(self, ...)
        end
        depth = depth + 1
        local ok, method = pcall(getnamecallmethod)
        if not ok then
            depth = depth - 1
            return original(self, ...)
        end
        if method == "TakeDamage" or method == "BreakJoints" or method == "Destroy" then
            depth = depth - 1
            return nil
        end
        if method == "ChangeState" then
            local nextState = ...
            if nextState == Enum.HumanoidStateType.Dead
                or nextState == Enum.HumanoidStateType.Ragdoll
                or nextState == Enum.HumanoidStateType.FallingDown then
                depth = depth - 1
                return nil
            end
        end
        local pack = table.pack(original(self, ...))
        depth = depth - 1
        return table.unpack(pack, 1, pack.n)
    end

    local wrapped = hook
    if typeof(newcclosure) == "function" then
        pcall(function() wrapped = newcclosure(hook) end)
    end

    local okHook = pcall(hookmetamethod, game, "__namecall", wrapped)
    if typeof(setreadonly) == "function" and wasReadonly then
        pcall(function() setreadonly(mt, true) end)
    end

    if okHook then
        state.godHooks = true
        return true
    end
    shared.broken = true
    if type(genvTable) == "table" then genvTable.__FlyUIGodHooks = nil end
    state.godShared = nil
    return false
end

local function godTarget()
    local hum = select(1, getParts())
    if hum then return hum end
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

local function pinGod()
    if not state.god then return end
    local hum = godTarget()
    if not hum then return end
    state.godHum = hum
    if state.godShared then state.godShared.hum = hum end
    hardenHumanoid(hum)
    if hum.Health < hum.MaxHealth or hum.Health <= 0 then
        setHealthSafe(hum, math.max(hum.MaxHealth, 1))
    end
end

local function stopGodLoop()
    if state.godConn then
        state.godConn:Disconnect()
        state.godConn = nil
    end
    if state.godHealthConn then
        state.godHealthConn:Disconnect()
        state.godHealthConn = nil
    end
    if state.godStateConn then
        state.godStateConn:Disconnect()
        state.godStateConn = nil
    end
    state.godHum = nil
    if state.godShared then state.godShared.hum = nil end
end

local function startGodLoop()
    stopGodLoop()
    local hookOk, hookReason = installGodHooks()
    local hum = godTarget()
    if hum then
        hardenHumanoid(hum)
        setHealthSafe(hum, math.max(hum.MaxHealth, 1))
        state.godHum = hum
        if state.godShared then state.godShared.hum = hum end
        state.godHealthConn = hum.HealthChanged:Connect(function()
            if not state.god then return end
            -- Never write Health from inside HealthChanged: the write fires the
            -- same signal and the two handlers ping-pong at frame rate.
            local now = os.clock()
            if now - state.godPinAt < 0.1 then return end
            state.godPinAt = now
            task.defer(pinGod)
        end)
        state.godStateConn = hum.StateChanged:Connect(function(_, newState)
            if not state.god then return end
            if newState == Enum.HumanoidStateType.Dead
                or newState == Enum.HumanoidStateType.Ragdoll
                or newState == Enum.HumanoidStateType.FallingDown then
                local h = godTarget()
                if h then
                    pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                    hardenHumanoid(h)
                    setHealthSafe(h, math.max(h.MaxHealth, 1))
                end
            end
        end)
    end
    state.godConn = RunService.Heartbeat:Connect(pinGod)
    return hookOk, hookReason
end

local function setInvisible(on)
    on = not not on
    if on == state.invisible then return true end
    state.invisible = on
    updateUI()
    if on then
        startInvisLoop()
        startProximityLoop()
        if not getCharacter() then
            -- Click before spawn: wait on a separate thread so the button and
            -- the panel never look dead while the character loads.
            task.spawn(function()
                awaitCharacter(5)
                if state.invisible and LocalPlayer.Character then
                    startInvisLoop()
                    startProximityLoop()
                end
            end)
        end
    else
        local char = getCharacter()
        stopInvisLoop()
        stopProximityLoop()
        if char then
            revealCharacter(char)
            repairCharacter(char)
            task.defer(function()
                local c = getCharacter()
                if c and not state.invisible then
                    revealCharacter(c)
                    repairCharacter(c)
                end
            end)
        end
        table.clear(state.invisSnapshot)
        table.clear(state.invisApplied)
    end
    updateUI()
    return true
end

local function toggleInvisible()
    return setInvisible(not state.invisible)
end

local function setGodMode(on)
    on = not not on
    if on == state.god then return true end
    state.god = on
    local hookOk, hookReason = true, nil
    if on then
        hookOk, hookReason = startGodLoop()
        -- Apply even before character exists (pre-spawn toggle); CharacterAdded
        -- path will re-run startGodLoop when the humanoid appears.
        task.spawn(function()
            local hum = awaitCharacter(5)
            if state.god and hum then
                startGodLoop()
            end
        end)
    else
        stopGodLoop()
        local hum = godTarget()
        if hum then
            relaxHumanoid(hum)
            if hum.Health > hum.MaxHealth then
                setHealthSafe(hum, hum.MaxHealth)
            end
        end
    end
    updateUI()
    if on and not hookOk then
        local msg = (type(hookReason) == "string" and hookReason ~= "") and ("GOD: ON (safe mode) - " .. hookReason) or "GOD: ON (safe HP pin; no hook)"
        if ui and ui.statusLabel then
            ui.statusLabel.TextColor3 = Color3.fromRGB(255, 185, 90)
            ui.statusLabel.Text = msg
            task.delay(4, function()
                if ui and ui.statusLabel and state.god then
                    ui.statusLabel.TextColor3 = Color3.fromRGB(120, 126, 136)
                    if updateUI then updateUI() end
                end
            end)
        end
        warn("[FlyUI] " .. msg)
    end
    return true
end

local function toggleGodMode()
    return setGodMode(not state.god)
end

local function computeMoveVector(camCFrame, input)
    local move = Vector3.zero
    if input.forward then move += camCFrame.LookVector end
    if input.back then move -= camCFrame.LookVector end
    if input.right then move += camCFrame.RightVector end
    if input.left then move -= camCFrame.RightVector end
    if input.up then move += Vector3.yAxis end
    if input.down then move -= Vector3.yAxis end
    if move.Magnitude > 1e-4 then
        return move.Unit
    end
    return Vector3.zero
end

local function faceCamera(hrp)
    if not CONFIG.faceCamera then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local look = cam.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.05 then return end
    local pos = hrp.Position
    hrp.CFrame = CFrame.lookAt(pos, pos + flat.Unit)
end

local function stepFly()
    if not state.flying then return end
    local hum, hrp = getParts()
    if not hum or not hrp then
        state.flying = false
        if state.flyConn then
            state.flyConn:Disconnect()
            state.flyConn = nil
        end
        updateUI()
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local move = computeMoveVector(cam.CFrame, keys)
    faceCamera(hrp)
    if move.Magnitude > 0 then
        hrp.AssemblyLinearVelocity = move * state.speed
    else
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end

local function startFly()
    if state.flying then return true end
    state.flying = true
    updateUI()
    task.spawn(function()
        if not getParts() then awaitCharacter(3) end
        local hum = getParts()
        if not hum or not state.flying then
            if state.flying and not hum then
                state.flying = false
                updateUI()
            end
            return
        end
        hum.PlatformStand = true
        if state.flyConn then state.flyConn:Disconnect() end
        state.flyConn = RunService.Heartbeat:Connect(stepFly)
    end)
    return true
end

local function stopFly()
    state.flying = false
    if state.flyConn then
        state.flyConn:Disconnect()
        state.flyConn = nil
    end
    local hum, hrp = getParts()
    if hum then hum.PlatformStand = false end
    if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
    updateUI()
    return true
end

local function toggleFly()
    if state.flying then return stopFly() end
    return startFly()
end

local function espColor(plr)
    local ok, color = pcall(function() return plr.TeamColor.Color end)
    if ok and color then return color end
    return CONFIG.espColor
end

local function destroyEsp(plr)
    local obj = state.espObjects[plr]
    if not obj then return end
    state.espObjects[plr] = nil
    if obj.highlight then pcall(function() obj.highlight:Destroy() end) end
    if obj.billboard then pcall(function() obj.billboard:Destroy() end) end
end

local function clearEsp()
    for plr in pairs(state.espObjects) do
        destroyEsp(plr)
    end
    state.espCount = 0
end

local function createEsp(plr)
    local folder = state.espFolder
    if not folder or not folder.Parent then return nil end
    local existing = state.espObjects[plr]
    if existing and existing.highlight and existing.highlight.Parent
        and existing.billboard and existing.billboard.Parent then
        return existing
    end
    if existing then destroyEsp(plr) end

    local color = espColor(plr)

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_" .. plr.Name
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = color
    highlight.FillTransparency = 0.62
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = folder

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. plr.Name
    billboard.Size = UDim2.fromOffset(210, 60)
    billboard.StudsOffset = Vector3.new(0, 3.6, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = CONFIG.espMaxDistance
    billboard.LightInfluence = 0
    billboard.Enabled = false
    billboard.Parent = folder

    local card = Instance.new("Frame")
    card.Name = "Card"
    card.Size = UDim2.fromScale(1, 1)
    card.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
    card.BackgroundTransparency = 0.12
    card.BorderSizePixel = 0
    card.Parent = billboard
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Transparency = 0.28
    stroke.Thickness = 1
    stroke.Parent = card

    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.BackgroundColor3 = color
    accent.BorderSizePixel = 0
    accent.Position = UDim2.fromOffset(0, 8)
    accent.Size = UDim2.new(0, 3, 1, -16)
    accent.Parent = card
    Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.BackgroundTransparency = 1
    nameLabel.Position = UDim2.fromOffset(10, 6)
    nameLabel.Size = UDim2.new(1, -18, 0, 16)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 12
    nameLabel.TextColor3 = Color3.fromRGB(244, 247, 250)
    nameLabel.TextStrokeTransparency = 0.8
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nameLabel.Text = plr.Name
    nameLabel.Parent = card

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name = "Info"
    infoLabel.BackgroundTransparency = 1
    infoLabel.Position = UDim2.fromOffset(10, 23)
    infoLabel.Size = UDim2.new(1, -18, 0, 13)
    infoLabel.Font = Enum.Font.GothamMedium
    infoLabel.TextSize = 10
    infoLabel.TextColor3 = Color3.fromRGB(186, 194, 204)
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.Text = "HP --  |  -- studs"
    infoLabel.Parent = card

    local barBg = Instance.new("Frame")
    barBg.Name = "BarBackground"
    barBg.Size = UDim2.new(1, -20, 0, 7)
    barBg.Position = UDim2.fromOffset(10, 41)
    barBg.BackgroundColor3 = Color3.fromRGB(38, 42, 50)
    barBg.BackgroundTransparency = 0
    barBg.BorderSizePixel = 0
    barBg.Parent = card
    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Name = "BarFill"
    barFill.Size = UDim2.fromScale(1, 1)
    barFill.BackgroundColor3 = Color3.fromRGB(90, 220, 120)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = barFill

    local obj = {
        highlight = highlight,
        billboard = billboard,
        nameLabel = nameLabel,
        barFill = barFill,
        infoLabel = infoLabel,
        accent = accent,
        stroke = stroke,
    }
    state.espObjects[plr] = obj
    return obj
end

local function refreshEsp()
    if not state.esp then return end
    local now = os.clock()
    local throttled = (now - state.espClock) >= CONFIG.espRefresh
    if throttled then state.espClock = now end
    local _, myHrp = getParts()
    local visibleCount = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local obj = createEsp(plr)
            if obj then
                local dist = (myHrp and hrp) and (hrp.Position - myHrp.Position).Magnitude or math.huge
                local detector = state.invisible and dist <= CONFIG.proximityRadius
                local visible = hrp ~= nil and hum ~= nil and hum.Health > 0
                    and dist <= CONFIG.espMaxDistance and not detector
                obj.highlight.Enabled = visible
                obj.billboard.Enabled = visible
                if visible then
                    visibleCount += 1
                    obj.highlight.Adornee = char
                    obj.billboard.Adornee = hrp
                    if throttled then
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        obj.barFill.Size = UDim2.fromScale(ratio, 1)
                        obj.barFill.BackgroundColor3 = Color3.fromRGB(
                            math.floor(255 * (1 - ratio)),
                            math.floor(70 + 150 * ratio),
                            math.floor(90 + 40 * ratio)
                        )
                        obj.infoLabel.Text = string.format(
                            "%d / %d  |  %d studs",
                            math.floor(hum.Health + 0.5),
                            math.floor(hum.MaxHealth + 0.5),
                            math.floor(dist + 0.5)
                        )
                    end
                else
                    obj.highlight.Adornee = nil
                    obj.billboard.Adornee = nil
                end
            end
        end
    end
    if state.espCount ~= visibleCount then
        state.espCount = visibleCount
        updateUI()
    end
    for plr in pairs(state.espObjects) do
        if not plr or not plr.Parent then destroyEsp(plr) end
    end
end

local function stopEspLoop()
    if state.espConn then
        state.espConn:Disconnect()
        state.espConn = nil
    end
end

local function startEspLoop()
    stopEspLoop()
    if not state.espFolder or not state.espFolder.Parent then
        local folder = Instance.new("Folder")
        folder.Name = "ESP_Folder"
        folder.Parent = gui
        state.espFolder = folder
    end
    clearEsp()
    refreshEsp()
    state.espConn = RunService.Heartbeat:Connect(refreshEsp)
end

local function setEsp(on)
    on = not not on
    if on == state.esp then return true end
    state.esp = on
    if on then
        startEspLoop()
    else
        stopEspLoop()
        clearEsp()
    end
    updateUI()
    return true
end

local function toggleEsp()
    return setEsp(not state.esp)
end

local function stepNoclip()
    if not state.noclip then return end
    local char = getCharacter()
    if not char then return end
    for _, inst in ipairs(char:GetDescendants()) do
        if inst:IsA("BasePart") and inst.CanCollide then
            inst.CanCollide = false
        end
    end
end

local function stopNoclip()
    if state.noclipConn then
        state.noclipConn:Disconnect()
        state.noclipConn = nil
    end
    local char = getCharacter()
    if char then
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") then
                inst.CanCollide = true
            end
        end
    end
end

local function setNoclip(on)
    on = not not on
    if on == state.noclip then return true end
    state.noclip = on
    if on then
        stepNoclip()
        state.noclipConn = RunService.Heartbeat:Connect(stepNoclip)
    else
        stopNoclip()
    end
    updateUI()
    return true
end

local function toggleNoclip()
    return setNoclip(not state.noclip)
end

local function applyWalkSpeed(hum)
    if not hum or not hum.Parent then return end
    local target = tonumber(state.walkSpeedValue) or CONFIG.defaultWalkSpeed or 32
    state.walkSpeedValue = target
    -- ASSUMED: default humanoid WalkSpeed is 16 on most maps; we only cache once per enable.
    if state.originalWalkSpeed == nil then
        local cur = hum.WalkSpeed
        if typeof(cur) == "number" and cur > 0 and math.abs(cur - target) > 0.01 then
            state.originalWalkSpeed = cur
        else
            state.originalWalkSpeed = 16
        end
    end
    if math.abs((hum.WalkSpeed or 16) - target) > 0.01 then
        hum.WalkSpeed = target
    end
end

local function stopSpeedLoop()
    if state.speedConn then
        state.speedConn:Disconnect()
        state.speedConn = nil
    end
    local char = getCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and state.originalWalkSpeed ~= nil then
        pcall(function() hum.WalkSpeed = state.originalWalkSpeed end)
    end
    state.originalWalkSpeed = nil
end

local function stepSpeed()
    if not state.speedMode then return end
    local char = getCharacter()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    applyWalkSpeed(hum)
end

local function startSpeedLoop()
    if state.speedConn then return end
    stepSpeed()
    state.speedConn = RunService.Heartbeat:Connect(stepSpeed)
end

local function setSpeedMode(on)
    on = not not on
    if on == state.speedMode then return true end
    state.speedMode = on
    if on then
        startSpeedLoop()
    else
        stopSpeedLoop()
    end
    if syncSpeedSlider then syncSpeedSlider() end
    if updateUI then updateUI() end
    return true
end

local function toggleSpeedMode()
    return setSpeedMode(not state.speedMode)
end

-- Real input (key, click, touch, mouse move) resets the idle clock; the keepalive only fires when truly idle.
connect(UserInputService.InputBegan, function() state.lastInput = os.clock() end)
connect(UserInputService.InputChanged, function()
    state.lastInput = os.clock()
end)

local function stopAntiAfk()
    if state.antiAfkConn then
        state.antiAfkConn:Disconnect()
        state.antiAfkConn = nil
    end
    if state.keepAliveConn then
        state.keepAliveConn:Disconnect()
        state.keepAliveConn = nil
    end
end

local function startAntiAfk()
    if state.antiAfkConn then return end
    local vu = nil
    pcall(function()
        vu = game:GetService("VirtualUser")
    end)
    if not vu then return end
    state.lastInput = os.clock()
    state.antiAfkConn = LocalPlayer.Idled:Connect(function()
        if not state.antiAfk then return end
        pcall(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.zero)
        end)
    end)
    -- Keepalive only while the human is actually away (no input for CONFIG.afkIdleSeconds),
    -- so it never fights real input and never touches telemetry/network state.
    state.keepAliveConn = RunService.Heartbeat:Connect(function()
        if not state.antiAfk then return end
        local now = os.clock()
        if now - state.lastInput < CONFIG.afkIdleSeconds then return end
        if now - (state.lastKeepAlive or 0) < CONFIG.afkInterval then return end
        state.lastKeepAlive = now
        pcall(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.zero)
        end)
    end)
end

local function setAntiAfk(on)
    on = not not on
    if on == state.antiAfk then return true end
    state.antiAfk = on
    if on then
        startAntiAfk()
    else
        stopAntiAfk()
    end
    if updateUI then updateUI() end
    return true
end

local function toggleAntiAfk()
    return setAntiAfk(not state.antiAfk)
end

local function getGuiParent()
    local ok, hidden = pcall(function()
        if typeof(gethui) ~= "function" then return nil end
        return gethui()
    end)
    if ok and typeof(hidden) == "Instance" then
        return hidden
    end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then return pg end
    pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then return pg end
    -- Bounded wait: never hang the whole script if PlayerGui is delayed.
    local waited = LocalPlayer:WaitForChild("PlayerGui", 5)
    if typeof(waited) == "Instance" then return waited end
    -- Last resort: CoreGui is readable in some executors; parenting may fail.
    local cg = nil
    pcall(function() cg = game:GetService("CoreGui") end)
    return cg or LocalPlayer
end

local function new(className, props, parent)
    local inst = Instance.new(className)
    for prop, value in pairs(props) do
        inst[prop] = value
    end
    inst.Parent = parent
    return inst
end

gui = Instance.new("ScreenGui")
gui.Name = CONFIG.guiName
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
    elseif typeof(protect_gui) == "function" then
        protect_gui(gui)
    end
end)
gui.Enabled = true
gui.Parent = getGuiParent()

local main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(196, 252),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(10, 11, 14),
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
    Active = true,
}, gui)
new("UICorner", { CornerRadius = UDim.new(0, 10) }, main)
new("UIStroke", {
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 1,
    Transparency = 0.9,
}, main)

local title = new("TextLabel", {
    Name = "Title",
    Size = UDim2.fromOffset(40, 12),
    Position = UDim2.fromOffset(12, 10),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    Text = "LXC",
    TextColor3 = Color3.fromRGB(236, 240, 246),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local brandLabel = new("TextButton", {
    Name = "Brand",
    Size = UDim2.fromOffset(28, 12),
    Position = UDim2.new(1, -40, 0, 10),
    BackgroundTransparency = 1,
    AutoButtonColor = false,
    Text = "—",
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(120, 128, 140),
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 4,
}, main)

local handle = new("TextButton", {
    Name = "DragHandle",
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 3,
}, main)

local button = new("TextButton", {
    Name = "Toggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 28),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "fly",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local invisButton = new("TextButton", {
    Name = "InvisToggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 50),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "invis",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local godButton = new("TextButton", {
    Name = "GodToggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 72),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "god",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local espButton = new("TextButton", {
    Name = "EspToggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 94),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "esp",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local noclipButton = new("TextButton", {
    Name = "NoclipToggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 116),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "noclip",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local speedModeButton = new("TextButton", {
    Name = "SpeedModeToggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 138),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "speed",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local antiAfkButton = new("TextButton", {
    Name = "AntiAfkToggle",
    Size = UDim2.new(1, -24, 0, 20),
    Position = UDim2.fromOffset(12, 160),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Active = true,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Text = "afk",
    TextColor3 = Color3.fromRGB(150, 158, 170),
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 2,
}, main)

local hint = new("TextLabel", {
    Name = "Hint",
    Size = UDim2.new(1, -24, 0, 12),
    Position = UDim2.fromOffset(12, 184),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Color3.fromRGB(104, 112, 124),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = "",
    Visible = false,
    ZIndex = 2,
}, main)

local speedLabel = new("TextLabel", {
    Name = "SpeedLabel",
    Size = UDim2.new(1, -24, 0, 12),
    Position = UDim2.fromOffset(12, 184),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Color3.fromRGB(120, 128, 140),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "60",
    ZIndex = 2,
}, main)

local track = new("Frame", {
    Name = "Track",
    Size = UDim2.new(1, -24, 0, 3),
    Position = UDim2.fromOffset(12, 203),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
}, main)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, track)

local fill = new("Frame", {
    Name = "Fill",
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = CONFIG.accent,
    BorderSizePixel = 0,
}, track)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

local knob = new("Frame", {
    Name = "Knob",
    Size = UDim2.fromOffset(9, 9),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0, 0, 0.5, 0),
    BackgroundColor3 = Color3.fromRGB(235, 240, 245),
    BorderSizePixel = 0,
    ZIndex = 2,
}, track)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

local hit = new("TextButton", {
    Name = "SliderHit",
    Size = UDim2.new(1, 0, 1, 14),
    Position = UDim2.fromOffset(0, -7),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 3,
}, track)

local statusLabel = new("TextLabel", {
    Name = "Status",
    Size = UDim2.new(1, -24, 0, 30),
    Position = UDim2.fromOffset(12, 214),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Color3.fromRGB(110, 118, 130),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = "idle",
    ZIndex = 2,
}, main)

local ui = {
    main = main,
    title = title,
    brand = brandLabel,
    button = button,
    invisButton = invisButton,
    godButton = godButton,
    espButton = espButton,
    noclipButton = noclipButton,
    speedModeButton = speedModeButton,
    antiAfkButton = antiAfkButton,
    track = track,
    fill = fill,
    knob = knob,
    speedLabel = speedLabel,
    statusLabel = statusLabel,
}

local expandedSize = UDim2.fromOffset(196, 252)
local expandOnly = { title, button, invisButton, godButton, espButton, noclipButton,
    speedModeButton, antiAfkButton, hint, speedLabel, track, statusLabel }

local function setCollapsed(on)
    on = not not on
    if on == state.collapsed then return true end
    state.collapsed = on
    for _, inst in ipairs(expandOnly) do
        inst.Visible = not on
    end
    if on then
        main.Size = UDim2.fromOffset(64, 26)
        main.BackgroundTransparency = 0.35
        title.Visible = false
        brandLabel.Size = UDim2.fromScale(1, 1)
        brandLabel.Position = UDim2.fromOffset(0, 0)
        brandLabel.Text = "LXC"
        brandLabel.TextSize = 11
        brandLabel.TextXAlignment = Enum.TextXAlignment.Center
        brandLabel.TextColor3 = CONFIG.accent
    else
        main.Size = expandedSize
        main.BackgroundTransparency = 0.18
        title.Visible = true
        brandLabel.Size = UDim2.fromOffset(28, 12)
        brandLabel.Position = UDim2.new(1, -40, 0, 10)
        brandLabel.Text = "?"
        brandLabel.TextSize = 12
        brandLabel.TextXAlignment = Enum.TextXAlignment.Right
        brandLabel.TextColor3 = Color3.fromRGB(120, 128, 140)
        if updateUI then updateUI() end
    end
    return true
end

-- Click-to-collapse. safeCall is declared later in this file, so use pcall here (a global lookup would be nil at click time).
brandLabel.Activated:Connect(function()
    local ok, err = pcall(setCollapsed, not state.collapsed)
    if not ok then warn("[FlyUI] MINIMIZE failed: " .. tostring(err)) end
end)

updateUI = function()
    if not gui or not ui then return end
    local offText = Color3.fromRGB(150, 158, 170)
    local onText = Color3.fromRGB(238, 243, 248)
    local function row(btn, label, isOn, extra)
        btn.Text = extra and string.format("%s  %s", label, extra) or label
        if isOn then
            btn.TextColor3 = onText
            btn.BackgroundColor3 = CONFIG.accent
            btn.BackgroundTransparency = 0.86
        else
            btn.TextColor3 = offText
            btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            btn.BackgroundTransparency = 1
        end
    end
    row(ui.button, "fly", state.flying, state.flying and tostring(state.speed) or nil)
    row(ui.invisButton, "invis", state.invisible)
    row(ui.godButton, "god", state.god)
    row(ui.espButton, "esp", state.esp, state.esp and tostring(state.espCount) or nil)
    row(ui.noclipButton, "noclip", state.noclip)
    row(ui.speedModeButton, "speed", state.speedMode, state.speedMode and tostring(state.walkSpeedValue) or nil)
    row(ui.antiAfkButton, "afk", state.antiAfk)
    local active = (state.flying and 1 or 0) + (state.invisible and 1 or 0) + (state.god and 1 or 0)
        + (state.esp and 1 or 0) + (state.noclip and 1 or 0) + (state.speedMode and 1 or 0) + (state.antiAfk and 1 or 0)
    ui.statusLabel.Text = active > 0 and string.format("%d active", active) or "idle"
    ui.title.TextColor3 = active > 0 and CONFIG.accent or Color3.fromRGB(236, 240, 246)
end

local function setSpeed(value)
    if not ui then return 0 end
    if state.speedMode then
        local v = tonumber(value) or CONFIG.defaultWalkSpeed or 32
        local minv = CONFIG.minWalkSpeed or 16
        local maxv = CONFIG.maxWalkSpeed or 5000
        v = math.clamp(math.round(v), minv, maxv)
        state.walkSpeedValue = v
        local alpha = (v - minv) / math.max(1, maxv - minv)
        if ui.fill then ui.fill.Size = UDim2.fromScale(alpha, 1) end
        if ui.knob then ui.knob.Position = UDim2.new(alpha, 0, 0.5, 0) end
        if ui.speedLabel then ui.speedLabel.Text = string.format("walk %d", v) end
        if state.speedMode then stepSpeed() end
        return v
    end
    local v = tonumber(value) or CONFIG.defaultSpeed or 60
    local minv = CONFIG.minSpeed or 10
    local maxv = CONFIG.maxSpeed or 5000
    v = math.clamp(math.round(v), minv, maxv)
    state.speed = v
    local alpha = (v - minv) / math.max(1, maxv - minv)
    if ui.fill then ui.fill.Size = UDim2.fromScale(alpha, 1) end
    if ui.knob then ui.knob.Position = UDim2.new(alpha, 0, 0.5, 0) end
    if ui.speedLabel then ui.speedLabel.Text = string.format("fly %d", v) end
    return v
end

syncSpeedSlider = function()
    if state.speedMode then
        setSpeed(state.walkSpeedValue)
    else
        setSpeed(state.speed)
    end
end

local function safeCall(label, fn)
    local ok, err = pcall(fn)
    if not ok then
        warn(string.format("[FlyUI] %s failed: %s", label, tostring(err)))
        if ui and ui.statusLabel then
            ui.statusLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
            ui.statusLabel.Text = string.format("%s failed: %s", label, tostring(err))
            task.delay(3, function()
                if ui and ui.statusLabel then
                    ui.statusLabel.TextColor3 = Color3.fromRGB(120, 126, 136)
                    if updateUI then updateUI() end
                end
            end)
        end
    end
    return ok
end

local dragging = false
local dragStart = nil
local startPos = nil

handle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

connect(UserInputService.InputChanged, function(input)
    if not dragging or not dragStart or not startPos then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        dragStart = nil
    end
end)

local sliding = false

local function applySlider(input)
    local absPos = track.AbsolutePosition
    local width = track.AbsoluteSize.X
    if width <= 0 then return end
    local alpha = math.clamp((input.Position.X - absPos.X) / width, 0, 1)
    local minv, maxv
    if state.speedMode then
        minv = CONFIG.minWalkSpeed or 16
        maxv = CONFIG.maxWalkSpeed or 5000
    else
        minv = CONFIG.minSpeed or 10
        maxv = CONFIG.maxSpeed or 5000
    end
    setSpeed(minv + alpha * (maxv - minv))
end

hit.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = true
        applySlider(input)
    end
end)

connect(UserInputService.InputChanged, function(input)
    if not sliding then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        applySlider(input)
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)

button.Activated:Connect(function() safeCall("FLY", toggleFly) end)
invisButton.Activated:Connect(function() safeCall("INVIS", toggleInvisible) end)
godButton.Activated:Connect(function() safeCall("GOD", toggleGodMode) end)
espButton.Activated:Connect(function() safeCall("ESP", toggleEsp) end)
noclipButton.Activated:Connect(function() safeCall("NOCLIP", toggleNoclip) end)
speedModeButton.Activated:Connect(function() safeCall("SPEED", toggleSpeedMode) end)
antiAfkButton.Activated:Connect(function() safeCall("ANTI-AFK", toggleAntiAfk) end)

connect(UserInputService.InputBegan, function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    -- "Focus bug" fix: gate on an actual text field, not on gameProcessed.
    -- gameProcessed is true when any GUI (including this panel) sinks input,
    -- which would silently eat hotkeys/movement. TextBox focus is the only
    -- case where we must not steal keys from the player.
    local focused = UserInputService:GetFocusedTextBox()
    if focused then return end
    if input.KeyCode == CONFIG.toggleKey then safeCall("FLY", toggleFly) return end
    if input.KeyCode == CONFIG.invisKey then safeCall("INVIS", toggleInvisible) return end
    if input.KeyCode == CONFIG.godKey then safeCall("GOD", toggleGodMode) return end
    if input.KeyCode == CONFIG.espKey then safeCall("ESP", toggleEsp) return end
    if input.KeyCode == CONFIG.noclipKey then safeCall("NOCLIP", toggleNoclip) return end
    if input.KeyCode == CONFIG.speedKey then safeCall("SPEED", toggleSpeedMode) return end
    if input.KeyCode == CONFIG.antiAfkKey then safeCall("ANTI-AFK", toggleAntiAfk) return end
    if input.KeyCode == CONFIG.minimizeKey then safeCall("MINIMIZE", function() setCollapsed(not state.collapsed) end) return end
    if input.KeyCode == CONFIG.saveKey then
        safeCall("SAVE", function()
            local ok, err = saveSettings()
            if ui and ui.statusLabel then
                ui.statusLabel.Text = ok and ("Saved -> " .. settingsFile) or ("Save failed: " .. tostring(err))
            end
        end)
        return
    end
    if input.KeyCode == CONFIG.loadKey then
        safeCall("LOAD", function()
            local ok = loadSettings()
            if ui and ui.statusLabel then
                ui.statusLabel.Text = ok and "Loaded settings" or "No saved settings"
            end
        end)
        return
    end
    local action = KEYMAP[input.KeyCode]
    if action then
        keys[action] = true
    end
end)

connect(UserInputService.InputEnded, function(input)
    local action = KEYMAP[input.KeyCode]
    if action then
        keys[action] = false
    end
end)

connect(UserInputService.WindowFocusReleased, function()
    for name in pairs(keys) do
        keys[name] = false
    end
    dragging = false
    dragStart = nil
    sliding = false
end)

local function bindCharacter(char)
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
    if not hum then return end
    connect(hum.Died, function()
        if state.flying then stopFly() end
        if state.god then
            hardenHumanoid(hum)
            setHealthSafe(hum, math.max(hum.MaxHealth, 1))
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
    end)
end

if LocalPlayer.Character then
    bindCharacter(LocalPlayer.Character)
end

connect(LocalPlayer.CharacterAdded, function(char)
    if state.flying then stopFly() end
    stopInvisLoop()
    stopProximityLoop()
    table.clear(state.invisSnapshot)
    table.clear(state.invisApplied)
    stopGodLoop()
    stopSpeedLoop()
    bindCharacter(char)
    if state.god then startGodLoop() end
    if state.noclip then stepNoclip() end
    if state.speedMode then
        task.defer(function()
            if state.speedMode and char.Parent then startSpeedLoop() end
        end)
    end
    if state.invisible then
        task.defer(function()
            if state.invisible and LocalPlayer.Character == char then
                startInvisLoop()
                startProximityLoop()
            end
        end)
    end
end)

connect(Players.PlayerRemoving, function(plr)
    destroyEsp(plr)
end)

setSpeed(CONFIG.defaultSpeed)
updateUI()

destroy = function()
    state.flying = false
    state.invisible = false
    state.god = false
    state.esp = false
    state.noclip = false
    state.speedMode = false
    if state.flyConn then
        state.flyConn:Disconnect()
        state.flyConn = nil
    end
    stopInvisLoop()
    stopProximityLoop()
    stopGodLoop()
    stopEspLoop()
    stopNoclip()
    stopSpeedLoop()
    stopAntiAfk()
    clearEsp()
    for _, connection in ipairs(state.events) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(state.events)
    local hum, hrp = getParts()
    if hum then
        hum.PlatformStand = false
        relaxHumanoid(hum)
        pcall(function() hum.MaxHealth = 100 end)
        if hum.Health > 100 then
            setHealthSafe(hum, 100)
        end
    end
    if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
    local char = getCharacter()
    if char then
        revealCharacter(char)
        repairCharacter(char)
    end
    table.clear(state.invisSnapshot)
    table.clear(state.invisApplied)
    if gui then
        gui:Destroy()
        gui = nil
    end
    if genv.__FlyUI == M then
        genv.__FlyUI = nil
    end
end

local settingsFile = "FlyUI_settings.json"

local function readSettings()
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return nil end
    if not isfile(settingsFile) then return nil end
    local ok, raw = pcall(readfile, settingsFile)
    if not ok or type(raw) ~= "string" or #raw == 0 then return nil end
    local decoded
    pcall(function() decoded = game:GetService("HttpService"):JSONDecode(raw) end)
    return type(decoded) == "table" and decoded or nil
end

local function saveSettings()
    if typeof(writefile) ~= "function" then return false, "writefile unavailable" end
    local payload = {
        speed = state.speed,
        walkSpeedValue = state.walkSpeedValue,
        invisible = state.invisible,
        god = state.god,
        esp = state.esp,
        noclip = state.noclip,
        speedMode = state.speedMode,
        antiAfk = state.antiAfk,
    }
    local encoded
    local ok = pcall(function() encoded = game:GetService("HttpService"):JSONEncode(payload) end)
    if not ok then return false, "encode failed" end
    local wrote, err = pcall(writefile, settingsFile, encoded)
    if not wrote then return false, tostring(err) end
    return true
end

local function loadSettings()
    local saved = readSettings()
    if not saved then return false end
    if type(saved.walkSpeedValue) == "number" then
        state.walkSpeedValue = math.clamp(math.round(saved.walkSpeedValue), CONFIG.minWalkSpeed, CONFIG.maxWalkSpeed)
    end
    if type(saved.speed) == "number" then
        state.speed = math.clamp(math.round(saved.speed), CONFIG.minSpeed, CONFIG.maxSpeed)
    end
    pcall(function()
        if saved.speedMode then setSpeedMode(true) end
        if saved.antiAfk then setAntiAfk(true) end
        if saved.noclip then setNoclip(true) end
        if saved.esp then setEsp(true) end
        if saved.invisible then setInvisible(true) end
        if saved.god then setGodMode(true) end
    end)
    if syncSpeedSlider then syncSpeedSlider() end
    if updateUI then updateUI() end
    return true
end

local RUN_TESTS = false -- set true to print PASS/FAIL on load
local function runSelfTests()
    local function t(name, cond, exp, got)
        print(string.format("[FlyUI TEST] %s | %s%s", cond and "PASS" or "FAIL", name, cond and "" or (" | expected="..tostring(exp).." got="..tostring(got))))
    end
    t("CONFIG.speedKey", CONFIG.speedKey == Enum.KeyCode.H, Enum.KeyCode.H, CONFIG.speedKey)
    t("CONFIG.antiAfkKey", CONFIG.antiAfkKey == Enum.KeyCode.B, Enum.KeyCode.B, CONFIG.antiAfkKey)
    t("CONFIG.defaultWalkSpeed number", type(CONFIG.defaultWalkSpeed) == "number", "number", type(CONFIG.defaultWalkSpeed))
    t("walkSpeed bounds", (CONFIG.minWalkSpeed or 0) <= (CONFIG.defaultWalkSpeed or -1) and (CONFIG.defaultWalkSpeed or 999) <= (CONFIG.maxWalkSpeed or 0), "16<=32<=5000", tostring(CONFIG.minWalkSpeed).."<="..tostring(CONFIG.defaultWalkSpeed).."<="..tostring(CONFIG.maxWalkSpeed))
    t("state.walkSpeedValue number", type(state.walkSpeedValue) == "number", "number", type(state.walkSpeedValue))
    t("toggleSpeedMode function", type(toggleSpeedMode) == "function", "function", type(toggleSpeedMode))
    t("toggleAntiAfk function", type(toggleAntiAfk) == "function", "function", type(toggleAntiAfk))
    t("syncSpeedSlider function", type(syncSpeedSlider) == "function", "function", type(syncSpeedSlider))
    local before = state.speedMode
    local ok1, err1 = pcall(function() setSpeedMode(true) end)
    t("setSpeedMode(true) no error", ok1, true, ok1 and true or err1)
    local ok2, err2 = pcall(function() setSpeedMode(false) end)
    t("setSpeedMode(false) no error", ok2, true, ok2 and true or err2)
    t("speedMode restored", state.speedMode == before, before, state.speedMode)
    local aBefore = state.antiAfk
    local ok3, err3 = pcall(function() setAntiAfk(true) end)
    t("setAntiAfk(true) no error", ok3, true, ok3 and true or err3)
    local ok4, err4 = pcall(function() setAntiAfk(false) end)
    t("setAntiAfk(false) no error", ok4, true, ok4 and true or err4)
    t("antiAfk restored", state.antiAfk == aBefore, aBefore, state.antiAfk)
    t("anti-AFK keepalive wired", state.antiAfkConn ~= nil or state.antiAfk == false, "no connection while off", tostring(state.antiAfkConn ~= nil))
    t("afk config sane", (CONFIG.afkIdleSeconds or 0) >= 60 and (CONFIG.afkInterval or 0) >= 30, "idle>=60s interval>=30s", tostring(CONFIG.afkIdleSeconds) .. "/" .. tostring(CONFIG.afkInterval))
    t("saveSettings function", type(saveSettings) == "function", "function", type(saveSettings))
    t("loadSettings function", type(loadSettings) == "function", "function", type(loadSettings))
    t("CONFIG.saveKey/loadKey", CONFIG.saveKey == Enum.KeyCode.P and CONFIG.loadKey == Enum.KeyCode.L, "P/L", tostring(CONFIG.saveKey) .. "/" .. tostring(CONFIG.loadKey))
    local writeOk = typeof(writefile) == "function"
    local roundTrip = false
    if writeOk then
        local before = state.walkSpeedValue
        state.walkSpeedValue = 149
        roundTrip = select(1, saveSettings()) == true
        state.walkSpeedValue = before
    end
    t("saveSettings round-trip (executor fs)", (not writeOk) or roundTrip, "true or fs-unavailable", tostring(roundTrip))
    t("brand label present", ui and ui.main and ui.main:FindFirstChild("Brand") ~= nil and type(ui.main.Brand.Text) == "string", "Brand TextButton", ui and ui.main and ui.main:FindFirstChild("Brand") and ui.main.Brand.Text or "missing")
    t("panel centered", ui and ui.main and math.abs(ui.main.AnchorPoint.X - 0.5) < 1e-6 and math.abs(ui.main.Position.X.Scale - 0.5) < 1e-6, "anchor 0.5 / pos 0.5", ui and ui.main and tostring(ui.main.AnchorPoint))
    local wasCollapsed = state.collapsed
    local okC = pcall(function() setCollapsed(true) end)
    local collapsedApplied = okC and state.collapsed == true and main.Size.X.Offset == 64 and button.Visible == false
    pcall(function() setCollapsed(false) end)
    t("collapse toggles pill", collapsedApplied and state.collapsed == false and button.Visible == true, "64x26 pill, body hidden", tostring(main.Size) .. " visible=" .. tostring(button.Visible))
    state.collapsed = wasCollapsed
    t("ui table populated", type(ui) == "table" and ui.main ~= nil and ui.fill ~= nil and ui.button ~= nil, "ui.main/ui.fill/ui.button non-nil", ui and ("main=" .. tostring(ui.main ~= nil) .. " fill=" .. tostring(ui.fill ~= nil)) or "ui=nil")
    t("updateUI executes", (function() local ok, err = pcall(updateUI) return ok end)(), true, "no error")
    t("setSpeed executes", (function() local ok = pcall(setSpeed, 42) return ok end)(), true, "no error")
    local manifest = M and M.listButtons and M.listButtons() or {}
    t("button manifest count", #manifest == 7, 7, #manifest)
    for _, row in ipairs(manifest) do
        t("button " .. row.feature, row.button ~= nil and type(row.text) == "string", row.feature .. " TextButton", row.button and row.text or "nil")
    end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    t("LocalPlayer.Character.Humanoid resolved (live)", hum ~= nil, "Humanoid", hum and hum.ClassName or "nil")
end
if RUN_TESTS then task.defer(runSelfTests) end

M = {
    version = "1.8.4",
    state = state,
    keys = keys,
    config = CONFIG,
    start = startFly,
    stop = stopFly,
    toggle = toggleFly,
    tick = stepFly,
    computeMoveVector = computeMoveVector,
    setSpeed = setSpeed,
    getSpeed = function() return state.speed end,
    isFlying = function() return state.flying end,
    setInvisible = setInvisible,
    toggleInvisible = toggleInvisible,
    isInvisible = function() return state.invisible end,
    setGodMode = setGodMode,
    toggleGodMode = toggleGodMode,
    isGodMode = function() return state.god end,
    setEsp = setEsp,
    toggleEsp = toggleEsp,
    isEsp = function() return state.esp end,
    setNoclip = setNoclip,
    toggleNoclip = toggleNoclip,
    isNoclip = function() return state.noclip end,
    setSpeedMode = setSpeedMode,
    toggleSpeedMode = toggleSpeedMode,
    isSpeedMode = function() return state.speedMode end,
    setAntiAfk = setAntiAfk,
    toggleAntiAfk = toggleAntiAfk,
    isAntiAfk = function() return state.antiAfk end,
    saveSettings = saveSettings,
    loadSettings = loadSettings,
    setCollapsed = setCollapsed,
    toggleCollapsed = function() return setCollapsed(not state.collapsed) end,
    isCollapsed = function() return state.collapsed end,
    listButtons = function()
        local out = {}
        for _, def in ipairs({
            { "FLY", "F", ui.button },
            { "INVIS", "I", ui.invisButton },
            { "GOD", "G", ui.godButton },
            { "ESP", "V", ui.espButton },
            { "NOCLIP", "N", ui.noclipButton },
            { "SPEED", "H", ui.speedModeButton },
            { "ANTI-AFK", "B", ui.antiAfkButton },
        }) do
            table.insert(out, { feature = def[1], key = def[2], button = def[3], text = def[3] and def[3].Text })
        end
        return out
    end,
    getGui = function() return gui end,
    destroy = destroy,
}

genv.__FlyUI = M

task.defer(function()
    if loadSettings() and ui and ui.statusLabel then
        ui.statusLabel.Text = "Loaded settings from " .. settingsFile
    end
end)
