local g=getgenv() local S=g.LoopXCode_StealCfg
g.LoopXCode_ApplyAutoSteal(false)
task.wait(0.3)
return "steal="..tostring(S.Enabled).." autoEquip="..tostring(g.LoopXCode_AutoEquipSpeed).." mount="..tostring(game.Players.LocalPlayer:GetAttribute("MountPetName")).." reel="..tostring(S.ReelMode)