local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={win=tostring(pcall(function() return tostring(_G.__LoopXCode_WindUI_Window.Parent and _G.__LoopXCode_WindUI_Window.Parent.Name or nil) end))}
for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name:lower():find("wind") then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end out[#out+1]={name=o.Name,visible=vis,isWinParent=(o==_G.__LoopXCode_WindUI_Window and true or false),size=tostring(o.Size),pos=tostring(o.Position),maxSize=tostring(type(o.MaxSize)=="userdata" and o.MaxSize or nil)} end end
return H:JSONEncode(out)