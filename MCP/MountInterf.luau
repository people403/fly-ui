local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer local S=getgenv().LoopXCode_StealCfg
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local hum=lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
local out={mount=tostring(lp:GetAttribute("Mount")),mountId=tostring(lp:GetAttribute("MountId")),mountPet=tostring(lp:GetAttribute("MountPetName")),autoEquip=tostring(getgenv().LoopXCode_AutoEquipSpeed),walkSpeed=hum and hum.WalkSpeed or -1,busy=tostring(S.Busy),carrying=tostring(lp:GetAttribute("Carrying")),priority=tostring(S.Priority),reel=tostring(S.ReelMode)}
if root then local p=root.Position root.CFrame=CFrame.new(p+Vector3.new(0,0,30)) task.wait(0.2) local q=root.Position out.testMove=(q-p).Magnitude out.afterPos=tostring(q) end
return H:JSONEncode(out)