-- CX ANTI HIT v2.0.0
-- cuts the game's GuardianHit OnClientEvent handler so the server hit packet cannot launch/stun/flash the player.
-- it does not hide, move, or change guardian visuals.

local CONFIG = {
    version = "2.0.0",
    fluentUrl = "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
    uiTitle = "CX ANTI HIT",
    uiSubTitle = "guardian hit signal blocker",
    theme = "Darker",
    acrylic = false,
    uiSize = UDim2.fromOffset(560, 420),
    panelKey = Enum.KeyCode.LeftAlt,
    minimizeKey = Enum.KeyCode.LeftControl,
    panelDefaultVisible = false,
    syncInterval = 0.4,
}

pcall(function()
    if typeof(setthreadidentity) == "function" then
        setthreadidentity(8)
    elseif typeof(set_thread_identity) == "function" then
        set_thread_identity(8)
    end
end)

local previousUnload = getgenv().CX_AntiHit_Unload
if typeof(previousUnload) == "function" then
    pcall(previousUnload)
end

local function cached(instance)
    if typeof(instance) == "Instance" and typeof(cloneref) == "function" then
        return cloneref(instance)
    end
    return instance
end

local Players = cached(game:GetService("Players"))
local ReplicatedStorage = cached(game:GetService("ReplicatedStorage"))
local UserInputService = cached(game:GetService("UserInputService"))
local CoreGui = cached(game:GetService("CoreGui"))
local LocalPlayer = Players.LocalPlayer

getgenv().CX_AntiHit_Epoch = (tonumber(getgenv().CX_AntiHit_Epoch) or 0) + 1

local state = {
    epoch = getgenv().CX_AntiHit_Epoch,
    uiEpoch = 0,
    alive = true,
    syncing = false,
    enabled = false,
    uiVisible = CONFIG.panelDefaultVisible,
    altSeen = 0,
    blocked = 0,
    total = 0,
    saved = {},
    connections = {},
    ui = nil,
    startedAt = os.clock(),
}

getgenv().CX_AntiHit = state

local function count(t)
    local n = 0
    for _ in pairs(t) do
        n += 1
    end
    return n
end

local function signalIsConnected(connection)
    local ok, connected = pcall(function()
        return connection.Connected
    end)
    return ok and connected == true
end

local function getGuardianHitSignal()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local remote = remotes and remotes:FindFirstChild("GuardianHit")
    return remote and remote.OnClientEvent or nil
end

local function restoreBlock()
    local restored = 0
    for _, entry in ipairs(state.saved) do
        if not signalIsConnected(entry.connection) then
            local ok = pcall(function()
                entry.signal:Connect(entry.fn)
            end)
            if ok then
                restored += 1
            end
        end
    end
    table.clear(state.saved)
    state.blocked = 0
    return restored
end

local function applyBlock()
    local signal = getGuardianHitSignal()
    if not signal then
        state.blocked = 0
        state.total = 0
        return 0, 0
    end
    if typeof(getconnections) ~= "function" then
        state.blocked = 0
        state.total = 0
        return 0, 0
    end

    local ok, connections = pcall(getconnections, signal)
    if not ok or typeof(connections) ~= "table" then
        state.blocked = 0
        state.total = 0
        return 0, 0
    end

    local blocked = 0
    local total = 0
    for _, connection in ipairs(connections) do
        local okFn, fn = pcall(function()
            return connection.Function
        end)
        if okFn and typeof(fn) == "function" then
            total += 1
            if signalIsConnected(connection) then
                state.saved[#state.saved + 1] = {
                    connection = connection,
                    fn = fn,
                    signal = signal,
                }
                local okDisconnect = pcall(function()
                    connection:Disconnect()
                end)
                if okDisconnect then
                    blocked += 1
                end
            end
        end
    end

    state.blocked = blocked
    state.total = total
    return blocked, total
end

local function status()
    return {
        version = CONFIG.version,
        epoch = state.epoch,
        uiEpoch = state.uiEpoch,
        alive = state.alive,
        enabled = state.enabled,
        panelVisible = state.uiVisible,
        altSeen = state.altSeen,
        blocked = state.blocked,
        total = state.total,
        saved = count(state.saved),
        mechanism = "GuardianHit OnClientEvent disconnected; visuals untouched",
        uptime = math.floor((os.clock() - state.startedAt) * 10) / 10,
    }
end

local function notify(title, content, duration)
    if state.ui and state.ui.fluent then
        pcall(function()
            state.ui.fluent:Notify({
                Title = title,
                Content = content,
                Duration = duration or 4,
            })
        end)
    end
end

local function syncToggle(value)
    if not state.ui or not state.ui.toggle then
        return
    end
    state.syncing = true
    pcall(function()
        state.ui.toggle:SetValue(value)
    end)
    state.syncing = false
end

local function setEnabled(value)
    if state.enabled == value then
        syncToggle(value)
        return
    end

    state.enabled = value
    if value then
        applyBlock()
    else
        restoreBlock()
    end
    syncToggle(value)
    notify(
        value and "anti hit on" or "anti hit off",
        value and ("guardian handler diputus: " .. tostring(state.blocked) .. "/" .. tostring(state.total))
            or "guardian handler dipulihkan",
        4
    )
end

local function refresh()
    restoreBlock()
    if state.enabled then
        applyBlock()
    end
    notify("refresh", ("guardian handler: " .. tostring(state.blocked) .. "/" .. tostring(state.total)), 4)
    return state.blocked, state.total
end

local function togglePanel(force)
    if not state.ui or not state.ui.fluent then
        return state.uiVisible
    end
    state.uiVisible = if typeof(force) == "boolean" then force else not state.uiVisible
    pcall(function()
        state.ui.fluent.GUI.Enabled = state.uiVisible
    end)
    return state.uiVisible
end

local function buildUI()
    local ok, Fluent = pcall(function()
        return loadstring(game:HttpGet(CONFIG.fluentUrl))()
    end)
    if not ok or typeof(Fluent) ~= "table" then
        return nil, ok and "fluent load returned non-table" or tostring(Fluent)
    end

    pcall(function()
        Fluent:SetTheme(CONFIG.theme)
        Fluent:ToggleAcrylic(CONFIG.acrylic)
    end)

    local Window = Fluent:CreateWindow({
        Title = CONFIG.uiTitle,
        SubTitle = CONFIG.uiSubTitle,
        TabWidth = 160,
        Size = CONFIG.uiSize,
        Acrylic = CONFIG.acrylic,
        Theme = CONFIG.theme,
        MinimizeKey = CONFIG.minimizeKey,
    })

    local tab = Window:AddTab({ Title = "Anti Hit", Icon = "shield" })

    tab:AddParagraph({
        Title = "CX ANTI HIT " .. CONFIG.version,
        Content = "Memutus GuardianHit OnClientEvent milik game. Knockback, FallingDown, alert, dan suara hit tidak jalan. Model guardian tidak disembunyikan dan CFrame-nya tidak diubah.",
    })

    tab:AddParagraph({
        Title = "hotkey",
        Content = "LeftAlt = tampilkan/sembunyikan panel. LeftControl = minimize Fluent. Toggle Anti Hit ada di bawah.",
    })

    local toggle = tab:AddToggle("CX_AntiHit_Enabled", {
        Title = "Anti Hit",
        Description = "Blokir efek hit guardian saat server mengirim GuardianHit",
        Default = false,
        Callback = function(value)
            if state.syncing then
                return
            end
            setEnabled(value)
        end,
    })

    tab:AddButton({
        Title = "refresh handler",
        Description = "Pasang ulang pemblokiran GuardianHit",
        Callback = function()
            refresh()
        end,
    })

    tab:AddButton({
        Title = "status",
        Description = "Tampilkan jumlah handler yang diputus",
        Callback = function()
            local s = status()
            notify("status", ("epoch " .. tostring(s.epoch) .. " | handler " .. tostring(s.blocked) .. "/" .. tostring(s.total)), 6)
        end,
    })

    tab:AddButton({
        Title = "unload",
        Description = "Pulihkan handler guardian dan tutup UI",
        Callback = function()
            unload()
        end,
    })

    pcall(function()
        Fluent.GUI.Enabled = state.uiVisible
    end)

    state.uiEpoch += 1
    return {
        fluent = Fluent,
        window = Window,
        toggle = toggle,
        tab = tab,
    }
end

function unload()
    if not state.alive then
        return
    end
    state.alive = false
    state.enabled = false

    for _, connection in pairs(state.connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(state.connections)

    restoreBlock()

    if state.ui and state.ui.fluent then
        pcall(function()
            state.ui.fluent:Destroy()
        end)
    end

    table.clear(state.saved)
    state.ui = nil

    getgenv().CX_AntiHit = nil
    getgenv().CX_AntiHit_UI = nil
    getgenv().CX_AntiHit_On = nil
    getgenv().CX_AntiHit_Off = nil
    getgenv().CX_AntiHit_Toggle = nil
    getgenv().CX_AntiHit_Refresh = nil
    getgenv().CX_AntiHit_Panel = nil
    getgenv().CX_AntiHit_Unload = nil
    getgenv().CX_AntiHit_Status = nil
end

local ui, uiError = buildUI()
state.ui = ui
getgenv().CX_AntiHit_UI = ui

if ui then
    state.connections.altPanel = UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode ~= CONFIG.panelKey then
            return
        end
        state.altSeen += 1
        togglePanel()
    end)
end

getgenv().CX_AntiHit_On = function()
    setEnabled(true)
    return status()
end

getgenv().CX_AntiHit_Off = function()
    setEnabled(false)
    return status()
end

getgenv().CX_AntiHit_Toggle = function()
    setEnabled(not state.enabled)
    return status()
end

getgenv().CX_AntiHit_Refresh = function()
    refresh()
    return status()
end

getgenv().CX_AntiHit_Panel = function(force)
    return togglePanel(force)
end

getgenv().CX_AntiHit_Unload = unload
getgenv().CX_AntiHit_Status = status

setEnabled(true)

task.spawn(function()
    local epoch = state.epoch
    while state.alive and epoch == getgenv().CX_AntiHit_Epoch do
        if state.ui and state.ui.fluent and state.ui.fluent.Unloaded then
            break
        end
        task.wait(CONFIG.syncInterval)
    end
end)

print("[CX_AntiHit] loaded epoch=" .. tostring(state.epoch) .. " handler=" .. tostring(state.blocked) .. "/" .. tostring(state.total) .. " ui=" .. tostring(state.uiEpoch) .. (uiError and (" err=" .. uiError) or ""))
