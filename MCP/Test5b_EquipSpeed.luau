local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local w=getgenv().LoopXCode_WindUIWindow
local elem=nil
for _,t in pairs(w.TabModule and w.TabModule.Tabs or {}) do for _,e in ipairs(t.Elements or {}) do if e.Title=="Auto Equip Best Speed" then elem=e end end end
if not elem then return H:JSONEncode({err="no elem"}) end
local PC=require(game.ReplicatedStorage.Module.PetConfig)
local ok,list=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end)
local best,bestSpeed=nil,-1
if ok and type(list)=="table" then local function consider(p) if type(p)=="table" and p.name then local c=PC.Get(p.name) local s=c and tonumber(c.Speed) or 0 if s>bestSpeed then bestSpeed=s best=p.name end end end for _,p in ipairs(list.pen or {}) do consider(p) end for _,p in ipairs(list.bag or {}) do consider(p) end end
local before=tostring(lp:GetAttribute("Mount"))
pcall(function() elem.Callback(true) end) task.wait(2)
local after=tostring(lp:GetAttribute("Mount"))
pcall(function() elem.Callback(false) end)
return H:JSONEncode({best=best,bestSpeed=bestSpeed,before=before,after=after,rawType=type(list)})