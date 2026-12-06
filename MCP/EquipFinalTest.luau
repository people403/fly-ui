local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local ok,list=pcall(function() return P:InvokeServer("list") end)
local pig for _,p in ipairs(list.pen or {}) do if p.name=="Piglet" then pig=p break end end
local out="pig="..tostring(pig and pig.id or "none").." start="..tostring(lp:GetAttribute("MountPetName"))
-- nyalain flag DULU, baru mount piglet -> harus trigger event
g.LoopXCode_AutoEquipSpeed=true
if pig then P:InvokeServer("equipmount",pig.id) end
task.wait(0.8)
out=out.." | afterMountPig="..tostring(lp:GetAttribute("MountPetName"))
task.wait(1.5)
out=out.." | afterEvent="..tostring(lp:GetAttribute("MountPetName"))
-- test klik toggle GUI via Activated + InputBegan
g.LoopXCode_AutoEquipSpeed=false
local btn
for _,o in ipairs(gethui():GetDescendants()) do
 if o:IsA("TextLabel") and tostring(o.Text):find("Equip Best",1,true) then
  local node=o for _=1,4 do if node.Parent then node=node.Parent end end
  for _,d in ipairs(node:GetDescendants()) do if d.Name=="Hitbox" then btn=d break end end
  break
 end
end
if btn then
 pcall(function() btn.Activated:Fire() end)
 task.wait(0.3)
 out=out.." | afterActivated="..tostring(g.LoopXCode_AutoEquipSpeed)
 pcall(function() btn.InputBegan:Fire({UserInputType=Enum.UserInputType.MouseButton1, KeyCode=Enum.KeyCode.Unknown}) end)
 task.wait(0.3)
 out=out.." | afterInputBegan="..tostring(g.LoopXCode_AutoEquipSpeed)
end
g.LoopXCode_AutoEquipSpeed=false
return out