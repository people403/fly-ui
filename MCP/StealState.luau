local g=getgenv() local S=g.LoopXCode_StealCfg local lp=game.Players.LocalPlayer
local out="enabled="..tostring(S and S.Enabled).." reel="..tostring(S and S.ReelMode).." rarity="..tostring(S and S.Rarity).." income="..tostring(S and S.CustomIncome).." busy="..tostring(S and S.Busy)
out=out.." | pos="..tostring(lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") and lp.Character.HumanoidRootPart.Position)
return out