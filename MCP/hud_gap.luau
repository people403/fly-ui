print("G1")
local c = getgenv().LoopXCode_HudCfg
print("G2GAP", c and c.Gap, c and c.Y, c and c.X)
local s = getgenv().LoopXCode_HudStatus
print("G3POS", s and s.Position, s and s.AbsolutePosition)
pcall(function() getgenv().LoopXCode_ApplyHudLayout() end)
task.wait(0.2)
print("G4AFTER", s and s.Position, s and s.AbsolutePosition)