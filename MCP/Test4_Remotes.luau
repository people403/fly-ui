local H=game:GetService("HttpService")
local R=game.ReplicatedStorage.Remotes
local out={}
local function test(name,args)
 local r=R:FindFirstChild(name)
 if not r then out[name]={err="missing"} return end
 local ok,res=pcall(function() return r:InvokeServer(unpack(args or {})) end)
 local o={ok=ok,type=type(res)}
 if type(res)=="table" then for k,v in pairs(res) do o[k]=tostring(v) end else o.value=tostring(res) end
 out[name]=o
end
test("ClaimIndex",{})
test("FreeReward",{})
test("OfflineEarnings",{})
test("UpgradeDummy",{})
test("UpgradePen",{"sign"})
test("Tutorial",{"skip"})
return H:JSONEncode(out)