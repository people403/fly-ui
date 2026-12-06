print("X1")
local hui=gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then return end
local found = 0
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text):find("Crab",1,true) then
    found += 1
    local p = d
    local chain = {}
    local hiddenAt = nil
    for i=1,12 do
      p = p.Parent
      if not p then break end
      if p:IsA("GuiObject") then chain[#chain+1] = p.Name.."="..tostring(p.Visible) if p.Visible == false and not hiddenAt then hiddenAt = p.Name end end
    end
    print("X2", d.AbsolutePosition, d.AbsoluteSize, "hiddenAt", tostring(hiddenAt), "chain", table.concat(chain, ","):sub(1,260))
    if found >= 2 then break end
  end
end
print("X3FOUND", found)