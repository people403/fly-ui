
local g=getgenv(); local lp=game.Players.LocalPlayer; local rem=game.ReplicatedStorage.Remotes
g.LoopXCode_StealCfg.Enabled=false; g.LoopXCode_StealCfg.Busy=false
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local cs=game:GetService('CollectionService'); local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart; if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 and tostring(m:GetAttribute('Biome'))=='EnchantedForest' then local d=(r.Position-hrp.Position).Magnitude; if d<bestD then best,bestD=m,d end end end
if not best then return {err='no egg'} end
local root0=best:FindFirstChild('Root') or best.PrimaryPart; local uid=best:GetAttribute('EggUid')
hrp.CFrame=CFrame.new(root0.Position.X+2,hrp.Position.Y,root0.Position.Z+2); task.wait(0.5)
local events={}
local function hook(r,label) pcall(function() r.OnClientEvent:Connect(function(a,b) events[#events+1]={remote=label,a=tostring(a),b=type(b)=='table' and b or tostring(b)} end) end) end
hook(rem.Lasso.Result,'Result'); hook(rem.Lasso.Fx,'Fx'); if rem.Game:FindFirstChild('EggSecured') then hook(rem.Game.EggSecured,'EggSecured') end
g.LoopXCode_LastLassoResult.event=''; g.LoopXCode_LastLassoResult.payload=nil
rem.Lasso.Throw:FireServer(uid)
local threw=false
for i=1,24 do task.wait(0.05); if tostring(lp:GetAttribute('LassoState'))=='Struggling' then threw=true; break end end
if not threw then return {err='no throw',events=events} end
local samples={}
for i=1,100 do
 local live=best:FindFirstChild('Root') or best.PrimaryPart
 if live then local p=hrp.Position; local d=(live.Position-p).Magnitude; if d>3 then local step=math.min(10,d-2.4); hrp.CFrame=CFrame.new(p.X+(live.Position.X-p.X)/d*step,p.Y,p.Z+(live.Position.Z-p.Z)/d*step) end end
 rem.Lasso.Reel:FireServer(); task.wait(0.11)
 local prog=tonumber(best:GetAttribute('LassoProgress')) or 0
 if i%10==0 or i>50 then samples[#samples+1]={i=i,prog=prog,st=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg'))} end
 if lp:GetAttribute('IsCarryingEgg')==true or tostring(lp:GetAttribute('LassoState'))=='Idle' then break end
end
task.wait(0.5)
return {uid=uid,threw=threw,samples=samples,events=events,after={prog=best:GetAttribute('LassoProgress'),st=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg'))}}
