local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage") local Remotes=RF:WaitForChild("Remotes")
local id="f36e312b-7f21-47f4-9dfd-df5a780ad7db"
local out={start={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),pet=tostring(lp:GetAttribute("MountPet"))}}
local ok1,r1=pcall(function() return Remotes.PenPetAction:InvokeServer("equipmount",id) end)
out.equipmount={ok=ok1,res=tostring(r1),pet=tostring(lp:GetAttribute("MountPet")),name=tostring(lp:GetAttribute("MountPetName"))}
task.wait(0.4)
local ok2,r2=pcall(function() return Remotes.Mount:InvokeServer(id,true) end)
task.wait(0.8)
out.mountInvoke={ok=ok2,res=tostring(r2)}
out.after={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),pet=tostring(lp:GetAttribute("MountPet")),size=tostring(lp:GetAttribute("MountSize"))}
return H:JSONEncode(out)