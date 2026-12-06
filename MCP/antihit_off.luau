print("AR1")
local genv = getgenv()
pcall(function() genv.LoopXCode_HardenToggle("AntiHit", false) end)
task.wait(2)
local cs = game:GetService("CollectionService")
local list = cs:GetTagged("Guardian")
local onmap, visible = 0, 0
for _,m in ipairs(list) do
  local pos = m:GetPivot().Position
  if pos.Y > -1000 then onmap += 1 end
  for _,d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") and d.Transparency < 1 and d.LocalTransparencyModifier < 1 then visible += 1 break end
  end
end
print("AR2RES", #list, "onmap", onmap, "withVisiblePart", visible)
print("AR3FLAG", tostring(genv.LoopXCode_HardenCfg.AntiHit))