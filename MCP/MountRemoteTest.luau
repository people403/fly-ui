
local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local P=RF:WaitForChild("PenPetAction")
local Mount=RF:FindFirstChild("Mount")
local out={hasMountRemote=(Mount~=nil)}
local function snap(t)
 out[t]={Mount=tostring(lp:GetAttribute("Mount")),MountId=tostring(lp:GetAttribute("MountId")),MountPet=tostring(lp:GetAttribute("MountPet")),MountPetName=tostring(lp:GetAttribute("MountPetName"))}
end
snap("initial")
local ok,list=pcall(function() return P:InvokeServer("list") end)
local best,bestS=nil,-1
local M=require(game:GetService("ReplicatedStorage"):WaitForChild("Module"):WaitForChild("PetConfig"))
if ok and type(list)=="table" then
 for _,p in ipairs(list.pen or {}) do local c=M.Get(p.name) local s=c and tonumber(c.Speed) or 0 if s>bestS then bestS=s best=p end end
 for _,p in ipairs(list.bag or {}) do local c=M.Get(p.name) local s=c and tonumber(c.Speed) or 0 if s>bestS then bestS=s best=p end end
end
out.best=best and (best.name.."("..bestS..") id="..best.id) or "none"
if Mount and best then
 local ok1,r1=pcall(function() return Mount:InvokeServer(best.id,true) end)
 task.wait(0.5)
 snap("afterMountRemote")
 out.mountResp=ok1 and tostring(r1):sub(1,80) or "ERR"
end
return H:JSONEncode(out)