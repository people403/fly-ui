local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local screen for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then local n=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then n+=1 end end if n>50 then screen=o end end end
local btn for _,d in ipairs(screen:GetDescendants()) do if d:IsA("TextLabel") and d.Text=="Auto Steal" and d.Parent and d.Parent:IsA("TextButton") then local ok,cs=pcall(function() return getconnections(d.Parent.MouseButton1Click) end) if ok and #cs>0 then btn=d.Parent break end end end
if not btn then return H:JSONEncode({err="no toggle"}) end
local function desc() local s="" for _,d in ipairs(screen:GetDescendants()) do if d:IsA("TextLabel") then local t=tostring(d.Text) if t:find("Rarity:",1,true) or t:find("Target:",1,true) then s=t break end end end return s end
firesignal(btn.MouseButton1Click)
task.wait(2.5)
local out={desc=desc(),capturing=tostring(lp:GetAttribute("Capturing")),carrying=tostring(lp:GetAttribute("Carrying"))}
firesignal(btn.MouseButton1Click)
return H:JSONEncode(out)