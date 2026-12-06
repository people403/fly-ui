print("T1")
local hui = gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then print("T0none") return end
local names = {}
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextButton") then
    local t = tostring(d.Text)
    if t ~= "" then names[#names+1] = t.."@"..tostring(d.Visible) end
  end
end
print("T2TABS", table.concat(names, ", "):sub(1,1500))
-- find the pet finder paragraph label and walk up
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text):find("9 pet",1,true) then
    local p = d
    local chain = {}
    for i=1,10 do
      p = p.Parent
      if not p then break end
      chain[#chain+1] = p.Name.."("..p.ClassName..",vis="..tostring(p.Visible)..")"
    end
    print("T3CHAIN", table.concat(chain, " < "):sub(1,900))
    print("T4POS", d.AbsolutePosition, d.AbsoluteSize)
    break
  end
end