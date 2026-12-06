local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local gui=nil
local ok,res=pcall(function() return gethui and gethui() end)
if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end
if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
local out={before=tostring(lp:GetAttribute("MountPetName"))}
local btn=nil
for _,o in ipairs(gui:GetDescendants()) do
  if o:IsA("TextButton") then
    local parent=o.Parent
    if parent then for _,c in ipairs(parent:GetChildren()) do if c:IsA("TextLabel") and c.Text=="Auto Equip Best Speed" then btn=o end end end
  end
end
if btn then firesignal(btn.MouseButton1Click) out.fired=true end
task.wait(1.2)
out.after=tostring(lp:GetAttribute("MountPetName"))
return H:JSONEncode(out)