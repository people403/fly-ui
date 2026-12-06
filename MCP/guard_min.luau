
local cs = game:GetService("CollectionService")
local list = cs:GetTagged("Guardian")
print("GCOUNT", #list)
local m = list[1]
if m then
  print("G1", m:GetFullName(), "parent", m.Parent and m.Parent:GetFullName() or "nil")
  local n = 0
  for _,d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then n += 1 end
  end
  print("G1parts", n)
end
