local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local c=lp.Character local h=c and c:FindFirstChildOfClass("Humanoid") local tr=0 local anchored=0
if c then for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then if p.Transparency>=1 then tr+=1 end if p.Anchored then anchored+=1 end end end end
local out={health=tostring(h and h.Health),max=tostring(h and h.MaxHealth),jump=tostring(h and h.JumpPower),height=tostring(h and h.JumpHeight),walk=tostring(h and h.WalkSpeed),transparent=tr,anchored=anchored}
out.screens=0 for _,o in ipairs(gethui():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then out.screens+=1 end end
return H:JSONEncode(out)