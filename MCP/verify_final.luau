task.wait(1)
print("V1")
local hui=gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then print("V0") return end
local lbl
for _,d in ipairs(root:GetDescendants()) do if d:IsA("TextLabel") and tostring(d.Text)=="Finder" then lbl=d break end end
if lbl then pcall(function() firesignal(lbl.Parent.Parent.MouseButton1Click) end) end
task.wait(0.6)
local turkeys, minSize, names = 0, 99, {}
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") then
    if d.TextSize < minSize then minSize = d.TextSize end
    local t = tostring(d.Text)
    if t:find("Menunggu event",1,true) or t:find("LIVE TURKEY",1,true) then
      turkeys += 1
      names[#names+1] = t:sub(1,180):gsub("\n","/")
    end
  end
end
print("V2TURKEY", turkeys, "minFont", minSize)
if names[1] then print("V3TEXT", names[1]) end
local s = getgenv().LoopXCode_HudStatus
print("V4HUD", s and s.Active, s and s.AbsolutePosition)