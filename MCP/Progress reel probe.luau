
local g=getgenv(); local s=g.LoopXCode_StealCfg
s.Enabled=false; s.Busy=false
pcall(function() g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Auto Catch'],false) end)
local lp=game.Players.LocalPlayer; local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
if not hrp then return {err='no hrp'} end
local rem=game.ReplicatedStorage.Remotes
local cs=game:GetService('CollectionService')
task.wait(1.2)
local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do
 local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart
 if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 and tostring(m:GetAttribute('Biome'))=='EnchantedForest' then
  local d=(r.Position-hrp.Position).Magnitude
  if d<bestD then best,bestD=m,d end
 end
end
if not best then return {err='no egg'} end
local root0=best:FindFirstChild('Root') or best.PrimaryPart
local uid=best:GetAttribute('EggUid')
local target=Vector3.new(root0.Position.X+2,hrp.Position.Y,root0.Position.Z+2)
local guard=0
while (hrp.Position-target).Magnitude>7 and guard<160 do
 local p=hrp.Position; local d=(target-p).Magnitude; local step=math.min(18,d-5)
 hrp.CFrame=CFrame.new(p.X+(target.X-p.X)/d*step,p.Y,p.Z+(target.Z-p.Z)/d*step)
 task.wait(0.02); guard+=1
end
task.wait(0.25)
local events={}
local conn=rem.Lasso.Result.OnClientEvent:Connect(function(ev,payload)
 events[#events+1]={ev=tostring(ev),payload=type(payload)=='table' and payload or tostring(payload),clock=os.clock()}
end)
g.LoopXCode_LastLassoResult.event=''; g.LoopXCode_LastLassoResult.payload=nil; g.LoopXCode_LastLassoResult.at=0
local threw=false
for attempt=1,4 do
 rem.Lasso.Throw:FireServer(uid)
 for i=1,28 do
  task.wait(0.05)
  local st=tostring(lp:GetAttribute('LassoState'))
  local ev=tostring(g.LoopXCode_LastLassoResult.event)
  if ev=='Rejected' then break end
  if st=='Struggling' or st=='Throwing' or lp:GetAttribute('IsCarryingEgg')==true then threw=true; break end
 end
 if threw then break end
 task.wait(1.2)
end
if not threw then conn:Disconnect(); return {err='no throw',events=events,steps=guard} end
local samples={}
local started=os.clock()
for i=1,70 do
 local live=best:FindFirstChild('Root') or best.PrimaryPart
 if live then
  local p=hrp.Position; local d=(live.Position-p).Magnitude
  if d>3.2 then
   local step=math.min(12,d-2.5)
   hrp.CFrame=CFrame.new(p.X+(live.Position.X-p.X)/d*step,p.Y,p.Z+(live.Position.Z-p.Z)/d*step)
  end
 end
 rem.Lasso.Reel:FireServer()
 task.wait(0.11)
 local r=g.LoopXCode_LastLassoResult or {}
 local live2=best:FindFirstChild('Root') or best.PrimaryPart
 local prog=best:GetAttribute('LassoProgress')
 samples[#samples+1]={i=i,st=tostring(lp:GetAttribute('LassoState')),prog=tonumber(prog) or prog,carry=tostring(lp:GetAttribute('IsCarryingEgg')),ev=tostring(r.event),reason=tostring(type(r.payload)=='table' and r.payload.Reason or ''),d=live2 and math.floor((live2.Position-hrp.Position).Magnitude*10)/10 or -1,guard=tostring(lp:GetAttribute('GuardHit'))}
 if r.event~='' or lp:GetAttribute('IsCarryingEgg')==true or (tonumber(prog) or 0)>=0.99 or os.clock()-started>7 then break end
end
conn:Disconnect()
return {uid=uid,steps=guard,threw=threw,events=events,samples=samples,after={prog=best:GetAttribute('LassoProgress'),st=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg')),pos=tostring(hrp.Position)}}
