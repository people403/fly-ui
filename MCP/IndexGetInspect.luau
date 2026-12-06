local H=game:GetService("HttpService") local out={}
local REM=game.ReplicatedStorage:FindFirstChild("Remotes")
local function call(name,args) local r=REM and REM:FindFirstChild(name) if not r then return "NO" end local ok,a,b,c=pcall(function() if r:IsA("RemoteFunction") then return r:InvokeServer(table.unpack(args)) else r:FireServer(table.unpack(args)) return "FIRED" end end) if not ok then return "ERR:"..tostring(a) end if type(a)=="table" then return a end return {a=a,b=b,c=c} end
out.get=call("IndexAction",{"get"})
return H:JSONEncode(out)