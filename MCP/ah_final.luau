print("AA1")
local genv=getgenv()
pcall(function() genv.LoopXCode_HardenToggle("AntiHit", true) end)
task.wait(1.5)
local cs=game:GetService("CollectionService")
local list=cs:GetTagged("Guardian")
local off,hid=0,0
for _,m in ipairs(list) do
  if m:GetPivot().Position.Y < -1000 then off+=1 end
  local all=true
  for _,d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") and d.LocalTransparencyModifier<1 then all=false break end end
  if all then hid+=1 end
end
print("AA2", #list, off, hid)
pcall(function() genv.LoopXCode_HardenToggle("AntiHit", false) end)
print("AA3", tostring(genv.LoopXCode_HardenCfg.AntiHit))