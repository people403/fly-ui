local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local screen=nil for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end if vis>50 then screen=o end end end
local out={}
if screen then for _,d in ipairs(screen:GetDescendants()) do if d:IsA("TextLabel") and d.Text=="Auto Steal" then local p=d.Parent local gp=p and p.Parent out[#out+1]={name=d.Name,text=d.Text,pos=tostring(d.Position),size=tostring(d.Size),parent=tostring(p and p.Name.."/"..p.ClassName.."/"..tostring(p.Position)),grand=tostring(gp and gp.Name.."/"..gp.ClassName.."/"..tostring(gp.Position)),visible=d.Visible} end end end
return H:JSONEncode(out)