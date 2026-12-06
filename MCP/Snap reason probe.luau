
local g=getgenv()
local s=g.LoopXCode_StealCfg
s.Enabled=false; s.Busy=false
pcall(function() g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Auto Catch'],false) end)
local lp=game.Players.LocalPlayer
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
if not hrp then return {err='no hrp'} end
local cs=game:GetService('CollectionService')
local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do
 local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart
 if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 and tostring(m:GetAttribute('Biome'))=='EnchantedForest' then
  local d=(r.Position-hrp.Position).Magnitude
  if d<bestD then best,bestD=m,d end
 end
end
if not best then return {err='no enchanted egg'} end
local root=best:FindFirstChild('Root') or best.PrimaryPart
local uid=best:GetAttribute('EggUid')
local target=Vector3.new(root.Position.X+2,hrp.Position.Y,root.Position.Z+2)
local guard=0
while (hrp.Position-target.Position).Magnitude>8 and guard<120 do
 local p=hrp.Position; local d=(target-p).Magnitude
 local step=math.min(18,d-6)
 hrp.CFrame=CFrame.new(p.X+(target.X-p.X)/d*step,p.Y,p.Z+(target.Z-p.Z)/d*step)
 task.wait(0.02); guard+=1
end
task.wait(0.2)
local events={}
local result=game.ReplicatedStorage.Remotes.Lasso.Result
local conn=result.OnClientEvent:Connect(function(ev,payload)
 events[#events+1]={ev=tostring(ev),payload=type(payload)=='table' and payload or tostring(payload)}
end)
g.LoopXCode_LastLassoResult.event=''
game.ReplicatedStorage.Remotes.Lasso.Throw:FireServer(uid)
local connectPayload=nil
for i=1,20 do
 task.wait(0.05)
 local st=tostring(lp:GetAttribute('LassoState'))
 if st=='Struggling' or st=='Throwing' then connectPayload=tostring(st) end
 if st=='Struggling' then break end
end
local samples={}
for i=1,50 do
 game.ReplicatedStorage.Remotes.Lasso.Reel:FireServer()
 task.wait(0.06)
 local r=g.LoopXCode_LastLassoResult
 local st=tostring(lp:GetAttribute('LassoState'))
 samples[#samples+1]={i=i,st=st,carry=tostring(lp:GetAttribute('IsCarryingEgg')),ev=tostring(r.event),reason=tostring(type(r.payload)=='table' and r.payload.Reason or ''),d=math.floor((root.Position-hrp.Position).Magnitude*10)/10,guard=tostring(lp:GetAttribute('GuardHit'))}
 if r.event~='' or st=='Idle' then break end
end
conn:Disconnect()
return {uid=uid,dist=bestD,steps=guard,pos=tostring(hrp.Position),eggPos=tostring(root.Position),connectPayload=connectPayload,events=events,samples=samples}
