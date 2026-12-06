local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer local S=getgenv().LoopXCode_StealCfg
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local p1=root and root.Position
task.wait(2)
local p2=root and root.Position
local moved=p1 and p2 and (p2-p1).Magnitude or -1
return H:JSONEncode({p1=tostring(p1),p2=tostring(p2),moved=moved,busy=tostring(S.Busy),carrying=tostring(lp:GetAttribute("Carrying")),capturing=tostring(lp:GetAttribute("Capturing"))})