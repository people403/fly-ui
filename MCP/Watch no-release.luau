local g=getgenv()
local lp=game.Players.LocalPlayer
local samples={}
local lastStatus=''; local lastLasso=''; local lastResult=''; local lastCarry=''; local lastDone=-1; local lastFail=''
for i=1,50 do
 if job.cancelled() then break end
 local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
 local pos=hrp and hrp.Position or Vector3.new()
 local st=g.LoopXCode_Status or {}; local stats=g.LoopXCode_StealStats or {}; local res=g.LoopXCode_LastLassoResult or {}
 local status=tostring(st.Text); local lasso=tostring(lp:GetAttribute('LassoState')); local result=tostring(res.event); local carry=tostring(lp:GetAttribute('IsCarryingEgg'))
 local reason=tostring(type(res.payload)=='table' and res.payload.Reason or '')
 local fail=tostring(g.LoopXCode_LastCatchFailReason or '')
 if status~=lastStatus or lasso~=lastLasso or result~=lastResult or carry~=lastCarry or stats.Done~=lastDone or fail~=lastFail or i%5==0 then
  samples[#samples+1]={t=i,pos=string.format('%.1f,%.1f,%.1f',pos.X,pos.Y,pos.Z),status=status,lasso=lasso,carry=carry,result=result,reason=reason,fail=fail,total=stats.Total,done=stats.Done,failed=stats.Failed,weak=stats.Weak,targets=#g.LoopXCode_TargetModels()}
  lastStatus,lastLasso,lastResult,lastCarry,lastDone,lastFail=status,lasso,result,carry,stats.Done,fail
 end
 job.progress(string.format('%d Z=%.0f %s %s/%s %s done=%s',i,pos.Z,lasso,result,reason,status,tostring(stats.Done)))
 task.wait(1)
end
return samples