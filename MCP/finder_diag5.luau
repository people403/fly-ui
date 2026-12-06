print("U1")
local hui=gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then print("U0none") return end
local seen = {}
local out = {}
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") then
    local t = tostring(d.Text)
    if #t>0 and #t<=22 and not seen[t] then seen[t]=true out[#out+1]=t end
  end
end
print("U2LABELS", table.concat(out, " | "):sub(1,1800))
local tabs = {}
for _,d in ipairs(root:GetDescendants()) do
  if d.Name == "Tab" or (d:IsA("Frame") and d.Parent and d.Parent.Name == "Tabs") then tabs[#tabs+1]=d.Name..":"..d.ClassName end
end
print("U3TABNODES", table.concat(tabs, ", "):sub(1,600))