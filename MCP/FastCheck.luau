local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local function bag() local ok,r=pcall(function() return P:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local function rp() local c=game.Players.LocalPlayer.Character local x=c and c:FindFirstChild("HumanoidRootPart") return x and x.Position or Vector3.new(0,0,0) end
S.FilterMode="All" S.Priority="Closest Egg" S.ReelMode="Fast" S.CustomIncome="" S.Enabled=false
local before=bag() local jumps=0 local prev=rp() local hitSafe=0
g.LoopXCode_ApplyAutoSteal(true)
for i=1,60 do task.wait(0.25) local p=rp() local d=(p-prev).Magnitude if d>20 then jumps+=1 end prev=p if Vector3.new(p.X-4,0,p.Z-29).Magnitude<5 then hitSafe+=1 end end
local after=bag() g.LoopXCode_ApplyAutoSteal(false) S.Enabled=false
return "Fast before="..before.." after="..after.." gained="..(after-before).." bigJumps="..jumps.." hitSafeTicks="..hitSafe;