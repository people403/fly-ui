local g=getgenv() local lp=game.Players.LocalPlayer
g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(0.8)
return "flag="..tostring(g.LoopXCode_AutoEquipSpeed).." Mount="..tostring(lp:GetAttribute("Mount")).." MountId="..tostring(lp:GetAttribute("MountId")).." Name="..tostring(lp:GetAttribute("MountPetName"))