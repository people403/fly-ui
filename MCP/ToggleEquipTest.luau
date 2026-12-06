local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local ok,list=pcall(function() return P:InvokeServer("list") end)
local pig
for _,p in ipairs(list.pen or {}) do if p.name=="Piglet" then pig=p break end end
if not pig then for _,p in ipairs(list.bag or {}) do if p.name=="Piglet" then pig=p break end end end
local out="pig="..tostring(pig and pig.id or "none")
if pig then P:InvokeServer("equipmount",pig.id) task.wait(0.4) end
out=out.." | beforeClick="..tostring(lp:GetAttribute("MountPetName"))
-- klik toggle GUI Auto Equip Best Speed
local clicked=0
for _,o in ipairs(gethui():GetDescendants()) do
 if o:IsA("TextLabel") and tostring(o.Text):find("Equip Best",1,true) then
  local frame=o.Parent local btn=frame and frame.Parent
  if btn and btn:IsA("ImageButton") then pcall(function() btn.MouseButton1Click:Fire() end) clicked+=1 end
 end
end
task.wait(0.8)
out=out.." | clicked="..clicked.." afterClick="..tostring(lp:GetAttribute("MountPetName"))
return out