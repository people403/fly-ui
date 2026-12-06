local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local function bag() local ok,r=pcall(function() return P:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
S.FilterMode="All" S.Priority="Closest Egg" S.ReelMode="Fast" S.CustomIncome="" S.Enabled=false
local before=bag() g.LoopXCode_ApplyAutoSteal(true)
for i=1,80 do task.wait(0.25) end
local after=bag() g.LoopXCode_ApplyAutoSteal(false) S.Enabled=false
return "Fast4 before="..before.." after="..after.." gained="..(after-before);