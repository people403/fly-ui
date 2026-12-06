local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local w=_G.__LoopXCode_WindUI_Window
local elem
for _,e in ipairs(w.AllElements) do if e.__type=="Toggle" and e.Title=="Auto Equip Best Speed" then elem=e break end end
if not elem then return H:JSONEncode({err="no element"}) end
local PC=require(game.ReplicatedStorage.Module.PetConfig)
local ok,list=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end)
local best,bestSpeed=nil,-1
if ok and type(list)=="table" then local function consider(pet) if type(pet)=="table" and pet.name then local c=PC.Get(pet.name) local s=c and tonumber(c.Speed) or 0 if s>bestSpeed then bestSpeed=s best=pet.name end end end for _,p in ipairs(list.pen or {}) do consider(p) end for _,p in ipairs(list.bag or {}) do consider(p) end end
local before=tostring(lp:GetAttribute("Mount"))
pcall(function() elem.Callback(true) end)
task.wait(2)
return H:JSONEncode({best=best,bestSpeed=bestSpeed,before=before,after=tostring(lp:GetAttribute("Mount"))})