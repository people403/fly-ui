local g=getgenv()
local lp=game.Players.LocalPlayer
local samples={}
local lastStatus=''
local lastLasso=''
local lastResult=''
local lastCarry=''
for i=1,120 do
 if job.cancelled() then break end
 local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
 local pos=hrp and hrp.Position or Vector3.new()
 local area='?'; local best=math.huge
 for name,center in pairs(g.LoopXCode_AreaCenters or {}) do local d=math.abs(center.Z-pos.Z) if d<best then best=d area=name end end
 local st=g.LoopXCode_Status or {}
 local stats=g.LoopXCode_StealStats or {}
 local res=g.LoopXCode_LastLassoResult or {}
 local status=tostring(st.Text)
 local lasso=tostring(lp:GetAttribute('LassoState'))
 local result=tostring(res.event)
 local carry=tostring(lp:GetAttribute('IsCarryingEgg'))
 local changed = status~=lastStatus or lasso~=lastLasso or result~=lastResult or carry~=lastCarry or i%10==0
 if changed then
  samples[#samples+1]={t=i,pos=string.format('%.1f,%.1f,%.1f',pos.X,pos.Y,pos.Z),area=area,status=status,lasso=lasso,carry=carry,result=result,guard=tostring(lp:GetAttribute('GuardHit')),total=stats.Total,done=stats.Done,failed=stats.Failed,weak=stats.Weak,targets=#g.LoopXCode_TargetModels()}
  lastStatus,lastLasso,lastResult,lastCarry=status,lasso,result,carry
 end
 job.progress(string.format('%d Z=%.0f %s %s %s',i,pos.Z,area,lasso,status))
 task.wait(1)
end
return samples