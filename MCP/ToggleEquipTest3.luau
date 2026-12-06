local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local ok,list=pcall(function() return P:InvokeServer("list") end)
local pig for _,p in ipairs(list.pen or {}) do if p.name=="Piglet" then pig=p break end end
if pig then P:InvokeServer("equipmount",pig.id) task.wait(0.4) end
local out="before="..tostring(lp:GetAttribute("MountPetName"))
local btn
for _,o in ipairs(gethui():GetDescendants()) do
 if o:IsA("TextLabel") and tostring(o.Text):find("Equip Best",1,true) then
  local node=o for _=1,4 do if node.Parent then node=node.Parent end end
  for _,d in ipairs(node:GetDescendants()) do if d.Name=="Hitbox" and d:IsA("TextButton") then btn=d break end end
  break
 end
end
-- klik 1 (OFF)
if btn then pcall(function() btn.MouseButton1Click:Fire() end) end task.wait(0.4)
out=out.." | afterClick1(OFF)="..tostring(lp:GetAttribute("MountPetName"))
-- klik 2 (ON) -> harus equip best
if btn then pcall(function() btn.MouseButton1Click:Fire() end) end task.wait(0.8)
out=out.." | afterClick2(ON)="..tostring(lp:GetAttribute("MountPetName"))
return out