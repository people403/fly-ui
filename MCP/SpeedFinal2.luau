local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local out={flags={legacy=tostring(g.LoopXCode_AutoEquipSpeed),v2=tostring(g.LoopXCode_AutoEquipV2)}}
pcall(g.LoopXCode_EquipBestSpeed) task.wait(1)
out.after={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),size=tostring(lp:GetAttribute("MountSize"))}
task.wait(4)
out.stable={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId"))}
out.expected="f36e312b-7f21-47f4-9dfd-df5a780ad7db"
out.ok=(out.after.id==out.expected and out.stable.id==out.expected and out.flags.legacy=="false" and out.flags.v2=="true")
return H:JSONEncode(out)