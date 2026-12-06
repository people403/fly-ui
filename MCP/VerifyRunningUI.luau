local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={windui=0,old=0,hasToggle=false,hasFilter=false}
for _,o in ipairs(parent():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end if vis>50 then out.windui+=1 for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") then if d.Text=="Auto Steal" then out.hasToggle=true end if d.Text=="Steal Filter" then out.hasFilter=true end end end end end
 if o:IsA("ScreenGui") and o.Name=="LoopXCodeUI" then for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") and (d.Text=="Auto Steal" or d.Text=="Steal Filter") then out.old+=1 end end end
end
out.capturing=tostring(lp:GetAttribute("Capturing")) out.carrying=tostring(lp:GetAttribute("Carrying"))
return H:JSONEncode(out)