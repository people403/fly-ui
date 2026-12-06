local g=getgenv(); local lp=game.Players.LocalPlayer; local samples={}; local lastKey=''
for i=1,60 do
 if job.cancelled() then break end
 local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart'); local p=hrp and hrp.Position or Vector3.new()
 local s=g.LoopXCode_StealCfg or {}; local st=g.LoopXCode_Status or {}; local ss=g.LoopXCode_StealStats or {}; local r=g.LoopXCode_LastLassoResult or {}; local d=g.LoopXCode_ReelDebug or {}; local fg=g.LoopXCode_GuardianFreeze or {}
 local key=string.format('%s|%s|%s|%s|%s|%s|%s|%s',tostring(lp:GetAttribute('LassoState')),tostring(lp:GetAttribute('IsCarryingEgg')),tostring(r.event),tostring(d.taps),tostring(d.stopped),tostring(d.dashed),tostring(d.run),tostring(ss.Done))
 if key~=lastKey or i%8==0 then
  samples[#samples+1]={t=i,z=math.floor(p.Z),x=math.floor(p.X),lasso=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg')),ev=tostring(r.event),reason=tostring(type(r.payload)=='table' and r.payload.Reason or ''),taps=tonumber(d.taps) or -1,prog=tonumber(d.progress) or -1,stop=tostring(d.stopped),dash=tostring(d.dashed),run=tostring(d.run),guard=tonumber(fg.count) or 0,guardHit=tonumber(lp:GetAttribute('GuardHit') or 0),done=ss.Done,total=ss.Total,failed=ss.Failed,status=tostring(st.Text),fail=tostring(g.LoopXCode_LastCatchFailReason or '')}
  lastKey=key
 end
 job.progress(string.format('%d Z=%.0f %s %s taps=%s dash=%s run=%s done=%s',i,p.Z,tostring(lp:GetAttribute('LassoState')),tostring(r.event),tostring(d.taps),tostring(d.dashed),tostring(d.run),tostring(ss.Done)))
 task.wait(1)
end
return samples