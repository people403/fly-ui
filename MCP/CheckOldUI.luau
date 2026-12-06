local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={}
for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="LoopXCodeUI" then local ns={}
 for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") then local t=tostring(d.Text) if t:find("Auto Steal",1,true) or t:find("Steal Filter",1,true) or t:find("Auto Equip Best Speed",1,true) then ns[#ns+1]=t..":"..(d.Visible and "v" or "-") end end end out[#out+1]=ns end end
return H:JSONEncode(out)