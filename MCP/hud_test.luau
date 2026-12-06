print("H1")
local s = getgenv().LoopXCode_HudStatus
print("H2", s and s.Active, s and s.Visible, s and s.AbsolutePosition, s and s.AbsoluteSize, s and s.TextSize)
local cfg = getgenv().LoopXCode_HudCfg
print("H3CFG", cfg and cfg.Width, cfg and cfg.Height, cfg and cfg.TextSize)
local gui = s and s.Parent
print("H4GUI", gui and gui.Name, gui and gui.Enabled, gui and gui.DisplayOrder)