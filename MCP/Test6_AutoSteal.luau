local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local screen=nil for _,o in ipairs(gethui():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end if vis>50 then screen=o end end end
if not screen then return H:JSONEncode({err="no screen"}) end
local btn=nil for _,d in ipairs(screen:GetDescendants()) do if d:IsA("TextLabel") and d.Text=="Auto Steal" and d.Parent and d.Parent:IsA("GuiButton") then local ok,cs=pcall(function() return getconnections(d.Parent.MouseButton1Click) end) if ok and #cs>0 then btn=d.Parent break end end end
if not btn then return H:JSONEncode({err="no btn"}) end
local function bag() local ok,r=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local out={before=bag()}
firesignal(btn.MouseButton1Click)
task.wait(30)
out.after=bag() out.carrying=tostring(lp:GetAttribute("Carrying")) out.capturing=tostring(lp:GetAttribute("Capturing"))
firesignal(btn.MouseButton1Click)
task.wait(1)
out.afterOff=tostring(lp:GetAttribute("Capturing"))
return H:JSONEncode(out)