local H=game:GetService("HttpService")
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return game.Players.LocalPlayer:WaitForChild("PlayerGui") end
local out={}
for _,o in ipairs(parent():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end if vis>50 then out.windui+=1 end
 for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") and d.Visible then local t=tostring(d.Text) if t:find("Auto Claim",1,true) or t:find("God Mode",1,true) or t:find("Anti Ban",1,true) or t:find("Auto Treadmill",1,true) or t:find("Save History",1,true) or t:find("Upgrade Kandang",1,true) then out[#out+1]=t end end end
 end
end
out.winduiScreens=out.windui or 0
return H:JSONEncode(out)