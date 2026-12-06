local g=getgenv()
local lp=game.Players.LocalPlayer
local samples={}
for i=1,75 do
    if job.cancelled() then break end
    local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
    local st=g.LoopXCode_Status or {}
    local stats=g.LoopXCode_StealStats or {}
    local res=g.LoopXCode_LastLassoResult or {}
    local cfg=g.LoopXCode_StealCfg or {}
    local pos=hrp and hrp.Position or Vector3.new()
    local area='?'
    local best=math.huge
    for name,center in pairs(g.LoopXCode_AreaCenters or {}) do local d=math.abs(center.Z-pos.Z) if d<best then best=d area=name end end
    local row={t=i,pos=string.format('%.1f,%.1f,%.1f',pos.X,pos.Y,pos.Z),area=area,status=tostring(st.Text),lasso=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg')),guard=tostring(lp:GetAttribute('GuardHit')),total=stats.Total,done=stats.Done,failed=stats.Failed,weak=stats.Weak,result=tostring(res.event),targets=#g.LoopXCode_TargetModels()}
    if i%5==0 or row.status~=(samples[#samples] and samples[#samples].status) or row.lasso~='Idle' or row.carry=='true' or row.result~='' then samples[#samples+1]=row end
    job.progress(string.format('%d Z=%.1f %s %s',i,pos.Z,area,tostring(st.Text)))
    task.wait(1)
end
return samples