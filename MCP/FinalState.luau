local g=getgenv() local S=g.LoopXCode_StealCfg local lp=game.Players.LocalPlayer
local out="autoEquip="..tostring(g.LoopXCode_AutoEquipSpeed).." steal="..tostring(S and S.Enabled).." reel="..tostring(S and S.ReelMode)
out=out.." | Mount="..tostring(lp:GetAttribute("Mount")).." MountId="..tostring(lp:GetAttribute("MountId")).." Name="..tostring(lp:GetAttribute("MountPetName"))
local wind=0 local btn=0
for _,o in ipairs(gethui():GetDescendants()) do if o.Name=="WindUI" then wind+=1 end if o:IsA("TextButton") and tostring(o.Text):find("LOOPXCODE",1,true) then btn+=1 end end
out=out.." | wind="..wind.." btn="..btn
return out