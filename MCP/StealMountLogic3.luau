local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer local S=g.LoopXCode_StealCfg
local out={beforeMount=tostring(lp:GetAttribute("Mount")),beforeAutoEquip=tostring(g.LoopXCode_AutoEquipSpeed)}
g.LoopXCode_ApplyAutoSteal(true) task.wait(0.8)
out.afterON={mount=tostring(lp:GetAttribute("Mount")),autoEquip=tostring(g.LoopXCode_AutoEquipSpeed),enabled=tostring(S.Enabled)}
g.LoopXCode_ApplyAutoSteal(false) task.wait(0.9)
out.afterOFF={mount=tostring(lp:GetAttribute("Mount")),mountName=tostring(lp:GetAttribute("MountPetName")),autoEquip=tostring(g.LoopXCode_AutoEquipSpeed),enabled=tostring(S.Enabled)}
return H:JSONEncode(out)