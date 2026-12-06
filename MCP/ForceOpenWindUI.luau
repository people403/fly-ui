local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_WindUIWindow
if not w then return H:JSONEncode({err="no window"}) end
local r1=select(1,pcall(function() w:Open() end))
local r2=select(1,pcall(function() w:Toggle() w:Toggle() end))
task.wait(1)
local out={r1=r1,r2=r2,screens={}}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name:lower():find("wind") then out.screens[#out.screens+1]=o.Name end
end
return H:JSONEncode(out)