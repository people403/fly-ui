local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local function bag() local ok,r=pcall(function() return P:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local function rp() local c=game.Players.LocalPlayer.Character local x=c and c:FindFirstChild("HumanoidRootPart") return x and x.Position or Vector3.new(0,0,0) end
S.FilterMode="All" S.Priority="Closest Egg" S.ReelMode="Safe" S.CustomIncome="" S.Enabled=false
local before=bag() local t0=os.clock() g.LoopXCode_ApplyAutoSteal(true)
local pos={} local maxD=0
for i=1,64 do task.wait(0.25) local p=rp() local d=Vector3.new(p.X-4,0,p.Z-29).Magnitude if d>maxD then maxD=d end if i%4==0 then pos[#pos+1]=math.floor(p.X)..","..math.floor(p.Z) end end
local after=bag() g.LoopXCode_ApplyAutoSteal(false) S.Enabled=false
local ep=rp() local elapsed=math.floor((os.clock()-t0)*10)/10
local ed=math.floor(Vector3.new(ep.X-4,0,ep.Z-29).Magnitude)
return "MODE=Safe before="..before.." after="..after.." gained="..(after-before).." elapsed="..elapsed.."s maxDist="..math.floor(maxD).." endDist="..ed.." path="..table.concat(pos," > ")