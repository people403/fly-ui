
local cs = game:GetService("CollectionService")
local list = cs:GetTagged("Guardian")
print("count", #list)
for i, m in ipairs(list) do
  local attrs = {}
  for k,v in pairs(m:GetAttributes()) do attrs[#attrs+1] = k.."="..tostring(v) end
  local parts, trans, bill, high = 0, {}, 0, 0
  for _,d in ipairs(m:GetDescendants()) do
    if d:IsA("BasePart") then parts+=1 if #trans<3 then trans[#trans+1]=d.Name..":"..tostring(d.Transparency)..":anch="..tostring(d.Anchored) end
    elseif d:IsA("BillboardGui") then bill+=1
    elseif d:IsA("Highlight") then high+=1 end
  end
  print(i, m:GetFullName(), "parent", m.Parent and m.Parent:GetFullName() or "nil", "parts", parts, "bill", bill, "high", high, "attrs", table.concat(attrs,","):sub(1,260))
end
local cam = workspace:FindFirstChild("Camera")
local bsb = cam and cam:FindFirstChild("BossSleepBodies")
if bsb then
  local n, tr = 0, {}
  for _,d in ipairs(bsb:GetDescendants()) do if d:IsA("BasePart") then n+=1 if #tr<5 then tr[#tr+1]=d:GetFullName().." t="..tostring(d.Transparency) end end end
  print("BSB parts", n, table.concat(tr, " | "):sub(1,500))
end
