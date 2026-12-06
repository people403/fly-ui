local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={}
out.win=nil
do local w=_G and _G.__LoopXCode_WindUI_Window or nil
 if w then out.win={Name=w.Name,Size=tostring(w.Size),Pos=tostring(w.Position),Visible=tostring(w.Visible),ToggleKey=tostring(w.ToggleKey)} end end
out.screens={}
for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end out.screens[#out.screens+1]={name=o.Name,visible=vis,size=tostring(o.Size),pos=tostring(o.Position)} end end
out.toggles={}
for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" and (function() local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end return vis>50 end)() then for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") and (d.Text=="Auto Steal" or d.Text=="Auto Equip Best Speed" or d.Text=="Auto Treadmill" or d.Text=="God Mode" or d.Text=="Fly" or d.Text=="Jump Infinity" or d.Text=="Invisible") then local p=d while p and p:IsA("GuiObject") and not p:IsA("ScreenGui") do p=p.Parent end out.toggles[#out.toggles+1]={Text=d.Text,Pos=tostring(d.AbsolutePosition),Size=tostring(d.AbsoluteSize),Parent=p and p.Name or "",Screen=o.Name} end end end end
return H:JSONEncode(out)