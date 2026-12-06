local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local screens={}
for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name:lower():find("wind",1,true) then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end table.insert(screens,{o=o,vis=vis}) end end
local keep=nil
for _,x in ipairs(screens) do if not keep then keep=x.o elseif x.o~=keep then pcall(function() x.o:Destroy() end) end end
return H:JSONEncode({screens=#screens,kept=keep and keep.Name or nil})