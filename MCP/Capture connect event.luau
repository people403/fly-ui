
local g=getgenv(); local lp=game.Players.LocalPlayer; local rem=game.ReplicatedStorage.Remotes.Lasso
g.LoopXCode_StealCfg.Enabled=false; g.LoopXCode_StealCfg.Busy=false
local logs={}
local function hook(name)
 local r=rem:FindFirstChild(name)
 if not r then return end
 pcall(function() r.OnClientEvent:Connect(function(a,b) logs[#logs+1]={remote=name,a=tostring(a),b=type(b)=='table' and b or tostring(b)} end) end)
end
for _,n in ipairs({'Result','Fx','State','Throw','Reel','Release'}) do hook(n) end
task.wait(0.3)
local cs=game:GetService('CollectionService'); local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart; if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 and tostring(m:GetAttribute('Biome'))=='EnchantedForest' then local d=(r.Position-hrp.Position).Magnitude; if d<bestD then best,bestD=m,d end end end
if not best then return {err='no egg',logs=logs} end
local root=best:FindFirstChild('Root') or best.PrimaryPart; local uid=best:GetAttribute('EggUid')
hrp.CFrame=CFrame.new(root.Position.X+2,hrp.Position.Y,root.Position.Z+2); task.wait(0.4)
game.ReplicatedStorage.Remotes.Lasso.Throw:FireServer(uid)
task.wait(1.2)
return {uid=uid,logs=logs,lasso=tostring(lp:GetAttribute('LassoState')),prog=best:GetAttribute('LassoProgress')}
