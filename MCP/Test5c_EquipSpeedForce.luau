local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local w=getgenv().LoopXCode_WindUIWindow
local elem=nil for _,t in pairs(w.TabModule and w.TabModule.Tabs or {}) do for _,e in ipairs(t.Elements or {}) do if e.Title=="Auto Equip Best Speed" then elem=e end end end
local PC=require(game.ReplicatedStorage.Module.PetConfig)
local ok,list=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end)
local best,slow,bestSpeed,slowSpeed=nil,nil,-1,math.huge,bestId,slowId
if ok and type(list)=="table" then local function consider(p) if type(p)=="table" and p.name then local c=PC.Get(p.name) local s=c and tonumber(c.Speed) or 0 if s>bestSpeed then bestSpeed=s best=p.name bestId=p.id end if s<slowSpeed then slowSpeed=s slow=p.name slowId=p.id end end end for _,p in ipairs(list.pen or {}) do consider(p) end for _,p in ipairs(list.bag or {}) do consider(p) end end
local before="unset"
if slowId then local o=pcall(function() game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("equipmount",slowId) end) task.wait(1) before=tostring(lp:GetAttribute("Mount")) end
pcall(function() elem.Callback(true) end) task.wait(2)
local after=tostring(lp:GetAttribute("Mount"))
pcall(function() elem.Callback(false) end)
return H:JSONEncode({slow=slow,slowSpeed=slowSpeed,best=best,bestSpeed=bestSpeed,before=before,after=after})