local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer local S=g.LoopXCode_StealCfg
local out={}
out.beforeMount=tostring(lp:GetAttribute("Mount"))
-- nyalain auto steal (rarity Mythic, priority Closest Egg) -> mount harus lepas
S.Rarity="Mythic" S.CustomIncome="" S.Priority="Closest Egg"
g.LoopXCode_ApplyAutoSteal(true) task.wait(0.6)
out.afterON={mount=tostring(lp:GetAttribute("Mount")),enabled=tostring(S.Enabled),busy=tostring(S.Busy)}
-- matiin -> mount pasang lagi
g.LoopXCode_ApplyAutoSteal(false) task.wait(0.8)
out.afterOFF={mount=tostring(lp:GetAttribute("Mount")),mountName=tostring(lp:GetAttribute("MountPetName")),enabled=tostring(S.Enabled)}
return H:JSONEncode(out)