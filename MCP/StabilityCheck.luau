local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer local g=getgenv()
local out={t0={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId"))}}
-- panggil fungsi yang sedang aktif di genv
pcall(g.LoopXCode_EquipBestSpeed)
task.wait(1)
out.t1={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId"))}
task.wait(4)
out.t5={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId"))}
local info=debug.getinfo(g.LoopXCode_EquipBestSpeed)
out.func={source=tostring(info.source),linedefined=info.linedefined,currentline=info.currentline}
return H:JSONEncode(out)