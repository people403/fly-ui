local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local out={flags={legacy=tostring(g.LoopXCode_AutoEquipSpeed),v2=tostring(g.LoopXCode_AutoEquipV2)}}
-- tunggu list stabil
local RF=game:GetService("ReplicatedStorage") local Remotes=RF:WaitForChild("Remotes")
for i=1,8 do local ok,l=pcall(function() return Remotes.PenPetAction:InvokeServer("list") end) if ok and type(l)=="table" and (#(l.pen or {})+#(l.bag or {}))>0 then break end task.wait(0.3) end
pcall(g.LoopXCode_EquipBestSpeed) task.wait(1)
out.after={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),size=tostring(lp:GetAttribute("MountSize"))}
out.expected="f36e312b-7f21-47f4-9dfd-df5a780ad7db"
out.match=(out.after.id==out.expected)
task.wait(4)
out.stable={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),size=tostring(lp:GetAttribute("MountSize"))}
out.stableMatch=(out.stable.id==out.expected)
return H:JSONEncode(out)