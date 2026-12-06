task.wait(1)
print("F1")
local hui = gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("ScreenGui") and d.Name=="WindUI" then root=d break end end
if not root then print("F0") return end
-- select Finder
local lbl
for _,d in ipairs(root:GetDescendants()) do if d:IsA("TextLabel") and tostring(d.Text)=="Finder" then lbl=d break end end
if lbl then pcall(function() firesignal(lbl.Parent.Parent.MouseButton1Click) end) end
task.wait(0.5)
local shown, hidden = 0, 0
local names = {}
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and (tostring(d.Text):find(" pet\n",1,true) or tostring(d.Text):find("LIVE TURKEY",1,true) or tostring(d.Text):find("Menunggu event",1,true)) then
    local p, hid = d, false
    for i=1,12 do p=p.Parent if not p then break end if p:IsA("GuiObject") and p.Visible==false then hid=true break end end
    if hid then hidden += 1 else shown += 1 names[#names+1]=tostring(d.Text):sub(1,26):gsub("\n","/") end
  end
end
print("F2SHOWN", shown, "hidden", hidden)
print("F3NAMES", table.concat(names, " | "):sub(1,900))