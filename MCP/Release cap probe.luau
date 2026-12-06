
local g=getgenv(); local s=g.LoopXCode_StealCfg; local lp=game.Players.LocalPlayer; local rem=game.ReplicatedStorage.Remotes
s.Enabled=false; s.Busy=false
pcall(function() g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Auto Catch'],false) end)
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
if not hrp then return {err='no hrp'} end
local cs=game:GetService('CollectionService'); local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do
 local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart
 if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 and tostring(m:GetAttribute('Biome'))=='EnchantedForest' then
  local d=(r.Position-hrp.Position).Magnitude; if d<bestD then best,bestD=m,d end
 end
end
if not best then return {err='no egg'} end
local root0=best:FindFirstChild('Root') or best.PrimaryPart; local uid=best:GetAttribute('EggUid')
hrp.CFrame=CFrame.new(root0.Position.X+2,hrp.Position.Y,root0.Position.Z+2)
task.wait(0.5)
local events={}; local conn=rem.Lasso.Result.OnClientEvent:Connect(function(ev,payload) events[#events+1]={ev=tostring(ev),payload=type(payload)=='table' and payload or tostring(payload)} end)
g.LoopXCode_LastLassoResult.event=''; g.LoopXCode_LastLassoResult.payload=nil
local threw=false
for attempt=1,4 do
 rem.Lasso.Throw:FireServer(uid)
 for i=1,24 do
  task.wait(0.05); local st=tostring(lp:GetAttribute('LassoState')); local ev=tostring(g.LoopXCode_LastLassoResult.event)
  if st=='Struggling' or st=='Throwing' or lp:GetAttribute('IsCarryingEgg')==true then threw=true; break end
  if ev=='Rejected' then break end
 end
 if threw then break end
 task.wait(1.4)
end
if not threw then conn:Disconnect(); return {err='no throw',events=events,uid=uid} end
local reelSamples={}
for i=1,70 do
 local live=best:FindFirstChild('Root') or best.PrimaryPart
 if live then local p=hrp.Position; local d=(live.Position-p).Magnitude; if d>3 then local step=math.min(10,d-2.4); hrp.CFrame=CFrame.new(p.X+(live.Position.X-p.X)/d*step,p.Y,p.Z+(live.Position.Z-p.Z)/d*step) end end
 rem.Lasso.Reel:FireServer(); task.wait(0.11)
 local prog=tonumber(best:GetAttribute('LassoProgress')) or 0
 if i%5==0 or prog>=0.97 then reelSamples[#reelSamples+1]={i=i,prog=prog,st=tostring(lp:GetAttribute('LassoState')),ev=tostring(g.LoopXCode_LastLassoResult.event)} end
 if prog>=0.97 or g.LoopXCode_LastLassoResult.event~='' then break end
end
local before={prog=best:GetAttribute('LassoProgress'),st=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg')),ev=tostring(g.LoopXCode_LastLassoResult.event)}
rem.Lasso.Release:FireServer()
local after={}
for _,delay in ipairs({0.05,0.15,0.3,0.6,1.0}) do
 task.wait(delay); local r=g.LoopXCode_LastLassoResult or {}
 after[#after+1]={wait=delay,prog=best:GetAttribute('LassoProgress'),st=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg')),ev=tostring(r.event),reason=tostring(type(r.payload)=='table' and r.payload.Reason or '')}
 if lp:GetAttribute('IsCarryingEgg')==true or r.event=='Captured' then break end
end
conn:Disconnect()
return {uid=uid,threw=threw,before=before,reelSamples=reelSamples,after=after,events=events}
