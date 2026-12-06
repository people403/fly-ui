--[[
  AntiDetect.luau - client hygiene module for Drag An Egg (u10770618194)
  LOCAL ONLY: no remotes, no namecall hooks, no server state writes.
  Telemetry in game: PhonePlan2ABTelemetry (frame histogram + focus),
  ExperimentTelemetry (input activity), FunnelDiagnostic/MemoryTelemetry.
]]

local AntiDetect = {}
AntiDetect.__index = AntiDetect

local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local GENV_KEY = "__ELENA_ANTIDETECT_V1"
local g = getgenv
local instance = g and g()[GENV_KEY]
if instance then return instance end

local DEFAULTS = {
    Enabled          = true,
    MinActionGap     = 0.22,
    MaxActionGap     = 0.55,
    HumanPresence    = true,
    PresenceInterval = 12,
    FocusAware       = true,
    FrameGuard       = true,
    MinFps           = 45,
}

local self = setmetatable({
    Config    = table.clone(DEFAULTS),
    Running   = false,
    Focused   = true,
    Actions   = 0,
    Guards    = 0,
    Fps       = 60,
    StartedAt = os.clock(),
    LastAction   = 0,
    LastPresence = 0,
}, AntiDetect)

if g then g()[GENV_KEY] = self end

local connections = {}

local function stopLoop()
    self.Running = false
    for i = #connections, 1, -1 do
        local conn = connections[i]
        if conn then
            pcall(function() conn:Disconnect() end)
        end
        connections[i] = nil
    end
end

local function safeConnect(signal, fn)
    local ok, conn = pcall(function() return signal:Connect(fn) end)
    if ok and conn then
        connections[#connections + 1] = conn
    end
    return ok and conn or nil
end

local function jitter()
    local c = self.Config
    return c.MinActionGap + math.random() * math.max(0, c.MaxActionGap - c.MinActionGap)
end

local function presenceNudge()
    if not self.Config.HumanPresence then return end
    if self.Config.FocusAware and not self.Focused then return end
    pcall(function()
        if typeof(mousemoverel) == "function" then
            mousemoverel(math.random(-3, 3), math.random(-2, 2))
        end
    end)
end

local function startLoop()
    if self.Running then return end
    self.Running = true
    local epoch = g and g().__ELENA_EPOCH or 0

    safeConnect(UIS.WindowFocused, function() self.Focused = true end)
    safeConnect(UIS.WindowFocusReleased, function() self.Focused = false end)

    safeConnect(RunService.Heartbeat, function(dt)
        if not self.Running then return end
        if g and (g().__ELENA_EPOCH or 0) ~= epoch then
            stopLoop()
            return
        end
        if not self.Config.Enabled then return end
        if dt > 0 then
            local instant = 1 / dt
            self.Fps = self.Fps + (instant - self.Fps) * 0.05
        end
        if self.Config.FrameGuard and self.Fps < self.Config.MinFps then
            self.Guards = self.Guards + 1
            if self.Guards % 600 == 0 then
                self.LastPresence = os.clock()
            end
        end
        if self.Config.HumanPresence
            and os.clock() - self.LastPresence >= self.Config.PresenceInterval then
            self.LastPresence = os.clock()
            presenceNudge()
        end
    end)
end

function AntiDetect:AllowAction()
    local c = self.Config
    if not c.Enabled then return false end
    if c.FocusAware and not self.Focused then return false end
    local now = os.clock()
    if now - self.LastAction < c.MinActionGap then return false end
    self.LastAction = now + jitter() * 0.15
    self.Actions = self.Actions + 1
    return true
end

function AntiDetect:NoteAction()
    self.LastAction = os.clock() + jitter() * 0.15
    self.Actions = self.Actions + 1
end

function AntiDetect:Enable(on)
    self.Config.Enabled = on and true or false
    if self.Config.Enabled then startLoop() else stopLoop() end
    return self.Config.Enabled
end

function AntiDetect:Status()
    local c = self.Config
    return {
        Enabled    = c.Enabled,
        Focused    = self.Focused,
        Actions    = self.Actions,
        Guards     = self.Guards,
        Fps        = math.floor(self.Fps + 0.5),
        Uptime     = math.floor(os.clock() - self.StartedAt),
        Human      = c.HumanPresence,
        FrameGuard = c.FrameGuard,
        Running    = self.Running,
    }
end

function AntiDetect:Destroy()
    stopLoop()
    if g then g()[GENV_KEY] = nil end
end

startLoop()
return self