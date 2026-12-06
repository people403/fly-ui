local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local out={}
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end) return ok and v or nil
end
out.screens={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end out.screens[#out.screens+1]=vis end
end
out.win=nil
local w=getgenv().LoopXCode_WindUIWindow
if w then out.win={Visible=tostring(gp(w,"Visible")),Closed=tostring(gp(w,"Closed")),Size=tostring(gp(w,"Size")),Pos=tostring(gp(w,"Position"))} end
out.attr=game.ReplicatedStorage:GetAttribute("LoopXCodeExtendedCfg")
local char=lp.Character local hum=char and char:FindFirstChildOfClass("Humanoid")
out.phys={JumpPower=tostring(hum and hum.JumpPower),JumpHeight=tostring(hum and hum.JumpHeight),WalkSpeed=tostring(hum and hum.WalkSpeed),Health=tostring(hum and hum.Health),MaxHealth=tostring(hum and hum.MaxHealth)}
out.parts={n=0,anchored=0,transparent=0}
if char then for _,p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then out.parts.n+=1 if p.Anchored then out.parts.anchored+=1 end if p.Transparency>=1 then out.parts.transparent+=1 end end end end
out.remotes={}
for _,n in ipairs{"TrainTap","ClaimIndex","FreeReward","OfflineBoosted","OfflineEarnings","Claim_5","ClaimAll","UpgradeDummy","UpgradePen","Tutorial","PenPetAction"} do local r=game.ReplicatedStorage.Remotes:FindFirstChild(n) out.remotes[n]=r and r.ClassName or "missing" end
return H:JSONEncode(out)