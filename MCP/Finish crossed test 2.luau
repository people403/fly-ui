
local g=getgenv(); local s=g.LoopXCode_StealCfg
s.Enabled=false; s.Busy=false
pcall(function() g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Auto Catch'],false) end)
local lp=game.Players.LocalPlayer; local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local rs=game.ReplicatedStorage; local rem=rs.Remotes; local finish=rem.Game:FindFirstChild('EggFinishCrossed')
local cs=game:GetService('CollectionService')
task.wait(2)
local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do
 local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart
 if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 and tostring(m:GetAttribute('Biome'))=='EnchantedForest' then
  local d=(r.Position-hrp.Position).Magnitude
  if d<bestD then best,bestD=m,d end
 end
end
if not best then return {err='no egg'} end
local root=best:FindFirstChild('Root') or best.PrimaryPart; local uid=best:GetAttribute('EggUid')
local target=Vector3.new(root.Position.X+2,hrp.Position.Y,root.Position.Z+2); local guard=0
while (hrp.Position-target).Magnitude>8 and guard<160 do
 local p=hrp.Position; local d=(target-p).Magnitude; local step=math.min(18,d-6)
 hrp.CFrame=CFrame.new(p.X+(target.X-p.X)/d*step,p.Y,p.Z+(target.Z-p.Z)/d*step); task.wait(0.02); guard+=1
end
task.wait(0.2)
local events={}
table.insert(events, rem.Lasso.Result.OnClientEvent:Connect(function(ev,payload) events[#events+1]={ev=tostring(ev),payload=type(payload)=='table' and payload or tostring(payload)} end))
table.insert(events, rem.Game.EggSecured.OnClientEvent:Connect(function(payload) events[#events+1]={ev='EggSecured',payload=type(payload)=='table' and payload or tostring(payload)} end))
local threw=false
for attempt=1,3 do
 g.LoopXCode_LastLassoResult.event=''
 rem.Lasso.Throw:FireServer(uid)
 for i=1,24 do
  task.wait(0.05)
  local r=g.LoopXCode_LastLassoResult.event
  if r=='Rejected' then break end
  if tostring(lp:GetAttribute('LassoState'))=='Struggling' then threw=true; break end
 end
 if threw then break end
 task.wait(1.5)
end
if not threw then return {err='no throw',events=events,last=tostring(g.LoopXCode_LastLassoResult.event)} end
local reelSamples={}
for i=1,18 do
 rem.Lasso.Reel:FireServer(); task.wait(0.1)
 local r=g.LoopXCode_LastLassoResult
 if i%3==0 or r.event~='' then reelSamples[#reelSamples+1]={i=i,st=tostring(lp:GetAttribute('LassoState')),ev=tostring(r.event),reason=tostring(type(r.payload)=='table' and r.payload.Reason or '')} end
 if r.event~='' then break end
end
local dragged=workspace:FindFirstChild('DraggedEggs'); local dragInfo={}
if dragged then for _,m in ipairs(dragged:GetChildren()) do local r=m:GetModelRoot() or m.PrimaryPart; dragInfo[#dragInfo+1]={name=m.Name,uid=tostring(m:GetAttribute('EggUid')),pos=r and tostring(r.Position) or 'nil'} end end
local safe=g.LoopXCode_SafeCFrame(); local safePos=safe.Position
if dragged then for _,m in ipairs(dragged:GetChildren()) do if tostring(m:GetAttribute('EggUid'))==tostring(uid) then local r=m:GetModelRoot() or m.PrimaryPart if r then pcall(function() r.CFrame=safe end) end end end end
hrp.CFrame=safe; task.wait(0.05)
local fired=false; if finish then pcall(function() finish:FireServer(uid,safePos); fired=true end) end
task.wait(0.8)
return {uid=uid,steps=guard,threw=threw,dragInfo=dragInfo,reelSamples=reelSamples,events=events,fired=fired,after={carry=tostring(lp:GetAttribute('IsCarryingEgg')),lasso=tostring(lp:GetAttribute('LassoState')),bag=tostring(lp:GetAttribute('BagPets')),pos=tostring(hrp.Position),result=tostring(g.LoopXCode_LastLassoResult.event),reason=tostring(type(g.LoopXCode_LastLassoResult.payload)=='table' and g.LoopXCode_LastLassoResult.payload.Reason or '')}}
