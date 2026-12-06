local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local S=g.LoopXCode_StealCfg g.LoopXCode_ApplyAutoSteal(false) g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(1) g.LoopXCode_AutoEquipSpeed=false
local char=lp.Character local root=char and char:FindFirstChild("HumanoidRootPart") local hum=char and char:FindFirstChildOfClass("Humanoid")
if not root or not hum then return H:JSONEncode({err="no char"}) end
local out={mount=tostring(lp:GetAttribute("Mount")),p0=tostring(root.Position),walkSpeed=hum.WalkSpeed}
-- tes Hum:Move() 1 detik ke arah -Z, speed dinaikin
hum.WalkSpeed=300
local dir=Vector3.new(0,0,-1)
for i=1,40 do hum:Move(dir,false) task.wait(0.025) end
out.p1=tostring(root.Position)
out.moved=(root.Position-Vector3.new(0,0,0)).Magnitude
out.mountEnd=tostring(lp:GetAttribute("Mount"))
return H:JSONEncode(out)