task.wait(2)
print("Q1")
local s = getgenv().LoopXCode_HudStatus
print("Q2POS", s and s.Position, s and s.AbsolutePosition, s and s.AbsoluteSize, s and s.Active)
print("Q3CFG", getgenv().LoopXCode_HudCfg and getgenv().LoopXCode_HudCfg.Y, getgenv().LoopXCode_HudCfg and getgenv().LoopXCode_HudCfg.Gap)