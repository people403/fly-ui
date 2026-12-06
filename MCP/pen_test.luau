print("Z1")
local genv = getgenv()
print("Z2FN", type(genv.LoopXCode_SetPenHidden))
pcall(function() genv.LoopXCode_SetPenHidden(true) end)
task.wait(0.5)
local lp = game:GetService("Players").LocalPlayer
local bases = workspace.PetsGame:FindFirstChild("Bases")
local mine
for _,b in ipairs(bases:GetChildren()) do
  local o = b:GetAttribute("Owner")
  if o ~= nil and tostring(o) == tostring(lp.UserId) then mine = b break end
end
if not mine then print("Z3NOBASE") return end
local n, hid = 0, 0
for _,d in ipairs(mine:GetDescendants()) do
  if d:IsA("BasePart") then n += 1 if d.LocalTransparencyModifier >= 1 then hid += 1 end end
end
print("Z4BASE", mine.Name, n, hid)
pcall(function() genv.LoopXCode_SetPenHidden(false) end)
task.wait(0.4)
local back = 0
for _,d in ipairs(mine:GetDescendants()) do
  if d:IsA("BasePart") and d.LocalTransparencyModifier < 1 then back += 1 end
end
print("Z5RESTORE", back, n)