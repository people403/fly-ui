local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local screen=nil for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end if vis>50 then screen=o end end end
local out={}
if screen then for _,d in ipairs(screen:GetDescendants()) do if d:IsA("TextLabel") and d.Visible then local t=tostring(d.Text) if t:lower():find("autosteal") or t:lower():find("stealfilter") or t:lower():find("stealrarity") or t:lower():find("stealminweight") or t:lower():find("stealcustomname") or t:lower():find("autoequip") or t:lower():find("stealpriority") or t:lower():find("stealreel") then local p=d.Parent while p and not p:IsA("ScreenGui") do p=p.Parent end out[#out+1]={text=d.Text,pos=tostring(d.Position),size=tostring(d.Size),ancestor=p and p.Name or "",parent=d.Parent and d.Parent.Name or ""} end end end end
return H:JSONEncode(out)