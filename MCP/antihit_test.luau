print("AH1")
local genv = getgenv()
print("AH2CFG", type(genv.LoopXCode_HardenCfg), tostring(genv.LoopXCode_HardenCfg and genv.LoopXCode_HardenCfg.AntiHit))
pcall(function() genv.LoopXCode_HardenToggle("AntiHit", true) end)
task.wait(2)
local cs = game:GetService("CollectionService")
local list = cs:GetTagged("Guardian")
local offmap, hidden, frozen = 0, 0, 0
for _,m in ipairs(list) do
  local pos = m:GetPivot().Position
  if pos.Y < -1000 then offmap += 1 end
  local allHidden = true
  local anyAnchored = false
  for _,d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then
      if d.Transparency < 1 and d.LocalTransparencyModifier < 1 then allHidden = false end
      if d.Anchored then anyAnchored = true end
    end
  end
  if allHidden then hidden += 1 end
  if anyAnchored then frozen += 1 end
end
print("AH3RES", #list, "offmap", offmap, "hidden", hidden, "frozen", frozen)
local cam = workspace:FindFirstChild("Camera")
local bsb = cam and cam:FindFirstChild("BossSleepBodies")
if bsb then
  local n, hid = 0, 0
  for _,d in ipairs(bsb:GetDescendants()) do
    if d:IsA("BasePart") then n += 1 if d.Transparency >= 1 or d.LocalTransparencyModifier >= 1 then hid += 1 end end
  end
  print("AH4BSB", n, hid)
end