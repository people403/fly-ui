print("R1")
local s = getgenv().LoopXCode_HudStatus
local g = s and s.Parent
print("R2GUI", g and g.Name, g and g.IgnoreGuiInset, g and g.AbsolutePosition, g and g.AbsoluteSize, g and g.Parent and g.Parent:GetFullName())
print("R3VP", workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize)
print("R4INSET", game:GetService("GuiService").GuiInset)