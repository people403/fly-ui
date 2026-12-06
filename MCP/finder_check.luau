print("J1")
local hui = gethui()
local n=0
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("TextLabel") and tostring(d.Text):find("Crab",1,true) then n+=1 end end
print("J2CRABLABELS", n)
local lbl
for _,d in ipairs(hui:GetDescendants()) do if d:IsA("TextLabel") and tostring(d.Text)=="Finder" then lbl=d break end end
print("J3FINDER", lbl and "yes" or "no")
if lbl then pcall(function() firesignal(lbl.Parent.Parent.MouseButton1Click) end) end
task.wait(0.4)
local s=0
for _,d in ipairs(hui:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text):find("Crab",1,true) then
    local p, hid = d, false
    for i=1,12 do p=p.Parent if not p then break end if p:IsA("GuiObject") and p.Visible==false then hid=true break end end
    if not hid then s+=1 end
  end
end
print("J4SHOWN", s)