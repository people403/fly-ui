local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_WindUIWindow
local lp=game.Players.LocalPlayer
local function elem(title)
 for _,e in ipairs(w.AllElements or {}) do if e.Title==title then return e end end
end
local function hum()
 local c=lp.Character return c and c:FindFirstChildOfClass("Humanoid")
end
local out={}
local function snap()
 local h=hum() local c=lp.Character local parts=0 anchored=0 trans=0
 if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then parts+=1 if p.Anchored then anchored+=1 end if p.Transparency>=1 then trans+=1 end end end end
 return {jump=h and h.JumpPower or nil,height=h and h.JumpHeight or nil,walk=h and h.WalkSpeed or nil,health=h and h.Health or nil,max=h and h.MaxHealth or nil,parts=parts,anchored=anchored,trans=trans,offlineBoost=tostring(lp:GetAttribute("OfflineBoosted"))}
end
for _,title in ipairs{"God Mode","Fly","Jump Infinity","Invisible","Anti Ragdoll","Auto Anti Speed","Anti Ban"} do
 local e=elem(title)
 if e and type(e.Callback)=="function" then
  local before=snap()
  pcall(function() e.Callback(true) end) task.wait(0.6)
  local on=snap()
  pcall(function() e.Callback(false) end) task.wait(0.8)
  local after=snap()
  out[title]={before=before,on=on,after=after}
 else out[title]={err="no element"} end
end
return H:JSONEncode(out)