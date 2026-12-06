local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer local out={}
local tg=g.LoopXCode_HardenToggle local cfg=g.LoopXCode_HardenCfg
local function hum() local c=lp.Character return c and c:FindFirstChildOfClass("Humanoid") end
local h=hum() out.base={max=h and h.MaxHealth or -1,jump=h and h.JumpPower or -1,walk=h and h.WalkSpeed or -1}
-- god
tg("GodMode",true) task.wait(0.5) local h1=hum() out.godOn={max=h1 and h1.MaxHealth or -1,health=h1 and h1.Health or -1}
tg("GodMode",false) task.wait(0.4) local h2=hum() out.godOff={max=h2 and h2.MaxHealth or -1,health=h2 and h2.Health or -1}
-- jump via VirtualInputManager
out.jump={base=h2 and h2.JumpPower or -1}
tg("JumpInfinity",true) task.wait(0.2)
local vim=game:GetService("VirtualInputManager") out.jump.vim=vim~=nil
if vim then for i=1,2 do pcall(function() vim:SendKeyEvent(true,Enum.KeyCode.Space,false,game) vim:SendKeyEvent(false,Enum.KeyCode.Space,false,game) end) task.wait(0.2) end end
local h3=hum() out.jump.after=h3 and h3.JumpPower or -1
tg("JumpInfinity",false) task.wait(0.3) local h4=hum() out.jump.restored=h4 and h4.JumpPower or -1
-- anti knockdown / ragdoll
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") if h4 and root then pcall(function() h4:ChangeState(Enum.HumanoidStateType.FallingDown) root.AssemblyLinearVelocity=Vector3.new(0,135,0) end) task.wait(0.4) out.anti={state=tostring(h4:GetState()),vy=root.AssemblyLinearVelocity.Y} end
-- invisible
local parts={} if lp.Character then for _,o in ipairs(lp.Character:GetDescendants()) do if o:IsA("BasePart") then parts[#parts+1]=o end end end
tg("Invisible",true) task.wait(0.4) local hidden=0 for _,o in ipairs(parts) do if o.Parent and o.Transparency>=1 then hidden=hidden+1 end end out.invisOn={hidden=hidden,total=#parts}
tg("Invisible",false) task.wait(0.4) local shown=0 for _,o in ipairs(parts) do if o.Parent and o.Transparency<1 then shown=shown+1 end end out.invisOff={shown=shown,total=#parts}
-- fly
tg("Fly",true) task.wait(0.5) local h5=hum() out.flyOn={platform=h5 and h5.PlatformStand or nil} tg("Fly",false) task.wait(0.4) local h6=hum() out.flyOff={platform=h6 and h6.PlatformStand or nil}
-- antiban toggle
out.banOn=tostring(lp:GetAttribute("OfflineBoosted")) tg("AntiBan",false) task.wait(0.3) out.banOff=tostring(lp:GetAttribute("OfflineBoosted")) tg("AntiBan",true) task.wait(0.3) out.banBack=tostring(lp:GetAttribute("OfflineBoosted"))
-- treadmill (valid remote fire; server may ignore because not at station)
tg("AutoTreadmill",true) lp:SetAttribute("Training",true) lp:SetAttribute("TutorialStep",0) lp:SetAttribute("TrainTapId",987654) lp:SetAttribute("TrainTapUntil",workspace:GetServerTimeNow()+8) task.wait(0.8) out.tread={cfg=tostring(cfg.AutoTreadmill),id=tostring(lp:GetAttribute("TrainTapId")),combo=tostring(lp:GetAttribute("TrainCombo"))}
tg("AutoTreadmill",false) lp:SetAttribute("Training",false) task.wait(0.2)
return H:JSONEncode(out)