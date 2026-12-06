local g=getgenv()
local lp=game.Players.LocalPlayer
local samples={}
local lastStatus=''; local lastLasso=''; local lastResult=''; local lastCarry=''
for i=1,45 do
 if job.cancelled() then break end
 local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
 local pos=hrp and hrp.Position or Vector3.new()
 local st=g.LoopXCode_Status or {}; local stats=g.LoopXCode_StealStats or {}; local res=g.LoopXCode_LastLassoResult or {}
 local status=tostring(st.Text); local lasso=tostring(lp:GetAttribute('LassoState')); local result=tostring(res.event); local carry=tostring(lp:GetAttribute('IsCarryingEgg'))
 if status~=lastStatus or lasso~=lastLasso or result~=lastResult or carry~=lastCarry or i%5==0 then
  samples[#samples+1]={t=i,pos=string.format('%.1f,%.1f,%.1f',pos.X,pos.Y,pos.Z),status=status,lasso=lasso,carry=carry,result=result,guard=tostring(lp:GetAttribute('GuardHit')),total=stats.Total,done=stats.Done,failed=stats.Failed,weak=stats.Weak,targets=#g.LoopXCode_TargetModels(),fail=g.LoopXCode_LastCatchFailReason}
  lastStatus,lastLasso,lastResult,lastCarry=status,lasso,result,carry
 end
 job.progress(string.format('%d Z=%.0f %s %s %s',i,pos.Z,lasso,status,result))
 task.wait(1)
end
return samples