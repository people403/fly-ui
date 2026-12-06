print("H5")
local s = getgenv().LoopXCode_HudStatus
print("H6", s and s.AbsolutePosition, s and s.AbsoluteSize, s and s.Active)
print("H7CFG", getgenv().LoopXCode_HudCfg and getgenv().LoopXCode_HudCfg.Y)