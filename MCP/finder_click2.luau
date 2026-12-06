print("Y1")
local hui=gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then return end
local lbl
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text)=="Finder" then lbl=d break end
end
if not lbl then print("Y0") return end
local btn = lbl.Parent.Parent  -- ImageButton
print("Y2BTN", btn and btn.ClassName or "nil")
pcall(function() firesignal(btn.MouseButton1Click) end)
pcall(function() firesignal(btn.Activated) end)
task.wait(0.5)
local found, shown = 0, 0
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text):find("Crab",1,true) then
    found += 1
    local p, hidden = d, nil
    for i=1,12 do
      p = p.Parent
      if not p then break end
      if p:IsA("GuiObject") and p.Visible == false then hidden = p.Name break end
    end
    if not hidden then shown += 1 end
  end
end
print("Y3RES", found, shown, found > 0 and tostring(root:FindFirstChild("Main") ~= nil) or "")