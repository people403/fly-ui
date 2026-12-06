local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local M=require(game:GetService("ReplicatedStorage"):WaitForChild("Module"):WaitForChild("PetConfig"))
local function spd(pet) local c=M.Get(pet.name) return c and tonumber(c.Speed) or 0 end
local ok,list=pcall(function() return P:InvokeServer("list") end)
local slow,fast,ss,fs=nil,nil,math.huge,-1
local function consider(p) if type(p)=="table" and p.id then local s=spd(p) if s<ss then ss=s slow=p end if s>fs then fs=s fast=p end end end
for _,p in ipairs(list.pen or {}) do consider(p) end
for _,p in ipairs(list.bag or {}) do consider(p) end
local out="slow="..slow.name.."("..ss..") fast="..fast.name.."("..fs..")"
-- 1. mount slow pet
P:InvokeServer("equipmount", slow.id)
task.wait(0.5)
out=out.." | afterMountSlow: "..tostring(lp:GetAttribute("MountPetName")).." id="..tostring(lp:GetAttribute("MountPet"))
-- 2. call function
g.LoopXCode_EquipBestSpeed()
task.wait(0.6)
out=out.." | afterBestSpeed: "..tostring(lp:GetAttribute("MountPetName")).." id="..tostring(lp:GetAttribute("MountPet"))
out=out.." | expectedFastId="..fast.id
return out