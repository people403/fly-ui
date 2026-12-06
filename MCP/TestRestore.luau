local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_WindUIWindow
local lp=game.Players.LocalPlayer
local function elem(title) for _,e in ipairs(w.AllElements or {}) do if e.Title==title then return e end end end
local function snap()
 local c=lp.Character local h=c and c:FindFirstChildOfClass("Humanoid") local tr=0
 if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.Transparency>=1 then tr+=1 end end end
 return {jump=tostring(h and h.JumpPower),height=tostring(h and h.JumpHeight),health=tostring(h and h.Health),max=tostring(h and h.MaxHealth),tr=tr}
end
local out={screens=0}
for _,o in ipairs(gethui():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then out.screens+=1 end end
for _,title in ipairs{"God Mode","Fly","Jump Infinity","Invisible"} do
 local e=elem(title) if e then local before=snap() pcall(function() e.Callback(true) end) task.wait(0.5) local on=snap() pcall(function() e.Callback(false) end) task.wait(0.6) out[title]={before=before,on=on,after=snap()} end
end
return H:JSONEncode(out)