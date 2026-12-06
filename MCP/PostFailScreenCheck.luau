local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={}
for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end out[#out+1]={name=o.Name,enabled=tostring(type(o.Enabled)=="table" and true or o.Enabled),visible=vis} end end
return H:JSONEncode(out)