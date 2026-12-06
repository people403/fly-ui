print("V1")
local hui=gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then print("V0none") return end
local lbl
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text)=="Finder" then lbl=d break end
end
if not lbl then print("V9nolabel") return end
local p = lbl
local chain = {}
for i=1,6 do
  p = p.Parent
  if not p then break end
  chain[#chain+1] = p.Name.."("..p.ClassName..")"
end
print("V2CHAIN", table.concat(chain," < "))
-- tab content frames visibility
local btn = lbl.Parent
print("V3BTN", btn.ClassName, btn.AbsolutePosition, btn.AbsoluteSize)
-- list siblings named Content/TabFrame and visibility states
local parent = btn.Parent
for _,c in ipairs(parent:GetChildren()) do
  if c:IsA("Frame") or c:IsA("ScrollingFrame") then print("V4SIB", c.Name, c.ClassName, c.Visible) end
end