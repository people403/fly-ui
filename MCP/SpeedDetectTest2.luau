local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local out={}
-- pastikan list stabil dulu (server kadang balas kosong)
local RF=game:GetService("ReplicatedStorage") local Remotes=RF:WaitForChild("Remotes")
local ready=false
for i=1,8 do local ok,list=pcall(function() return Remotes.PenPetAction:InvokeServer("list") end) if ok and type(list)=="table" and (#(list.pen or {})+#(list.bag or {}))>0 then ready=true break end task.wait(0.3) end
out.listReady=ready
pcall(g.LoopXCode_EquipBestSpeed) task.wait(1.2)
out.after={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),size=tostring(lp:GetAttribute("MountSize"))}
out.expectedId="f36e312b-7f21-47f4-9dfd-df5a780ad7db"
out.match=(out.after.id==out.expectedId)
-- tunggu satu siklus auto-equip buat mastiin nggak balik ke Pufferfish
task.wait(3.5)
out.stable={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),size=tostring(lp:GetAttribute("MountSize"))}
out.stillMatch=(out.stable.id==out.expectedId)
return H:JSONEncode(out)