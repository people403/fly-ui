local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local function bag() local ok,r=pcall(function() return P:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local function rp() local c=game.Players.LocalPlayer.Character local x=c and c:FindFirstChild("HumanoidRootPart") return x and x.Position or Vector3.new(0,0,0) end
S.FilterMode="All" S.Priority="Closest Egg" S.ReelMode="Fast" S.CustomIncome="" S.Enabled=false
local before=bag() local sp=rp()
g.LoopXCode_ApplyAutoSteal(true)
local maxD=0
for i=1,30 do task.wait(0.5) local p=rp() local d=Vector3.new(p.X-4,0,p.Z-29).Magnitude if d>maxD then maxD=d end end
local after=bag() g.LoopXCode_ApplyAutoSteal(false) S.Enabled=false
local ep=rp()
return "before="..before.." after="..after.." gained="..(after-before).." start=("..math.floor(sp.X)..","..math.floor(sp.Z)..") end=("..math.floor(ep.X)..","..math.floor(ep.Z)..") maxDistFromSafe="..math.floor(maxD).." endDist="..math.floor(Vector3.new(ep.X-4,0,ep.Z-29).Magnitude).." enabled="..tostring(S.Enabled)