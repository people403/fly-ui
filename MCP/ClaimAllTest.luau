local H=game:GetService("HttpService") local out={}
local REM=game.ReplicatedStorage:FindFirstChild("Remotes")
local function inv(name,args) local r=REM and REM:FindFirstChild(name) if not r then return "NO" end local ok,a,b=pcall(function() return r:InvokeServer(table.unpack(args)) end) if not ok then return "ERR:"..tostring(a) end if type(a)=="table" then return a end return {a=a,b=b} end
out.before=inv("IndexAction",{"get"})
out.all=inv("IndexAction",{"claimall"})
task.wait(1)
out.after=inv("IndexAction",{"get"})
local function count(t) if type(t)~="table" then return -1 end local n=0 for _ in pairs(t) do n=n+1 end return n end
out.summary={beforeClaims=out.before.state and #out.before.state.Claims or -1,afterClaims=out.after.state and #out.after.state.Claims or -1,allOk=(out.all and out.all.ok==true),count=(out.all and out.all.count or -1)}
return H:JSONEncode(out)