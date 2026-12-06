print("W1")
local hui=gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then return end
local lbl
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text)=="Finder" then lbl=d break end
end
if not lbl then print("W0") return end
local btn = lbl.Parent
pcall(function() firesignal(btn.MouseButton1Click) end)
task.wait(0.4)
-- find paragraph labels inside now-visible finder content
local vis, hidden = 0, 0
local first
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text):find("pet/",1,true) then
    local p = d
    local show = true
    for i=1,12 do
      p = p.Parent
      if not p then break end
      if p:IsA("GuiObject") and p.Visible == false then show = false break end
    end
    if show then vis += 1 if not first then first = d end else hidden += 1 end
  end
end
print("W2SHOWN", vis, "hidden", hidden)
if first then print("W3FIRST", first.AbsolutePosition, first.AbsoluteSize, tostring(first.Text):sub(1,80)) end