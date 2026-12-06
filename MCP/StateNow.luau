local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local out={mount=tostring(lp:GetAttribute("Mount")),root=tostring(lp.Character and lp.Character:FindFirstChild("HumanoidRootPart").Position),enabled=tostring(g.LoopXCode_StealCfg.Enabled),carrying=tostring(lp:GetAttribute("Carrying"))}
return H:JSONEncode(out)