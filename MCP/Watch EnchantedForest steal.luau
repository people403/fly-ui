local g=getgenv()
local lp=game.Players.LocalPlayer
local samples={}
for i=1,25 do
    if job.cancelled() then break end
    local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
    local st=g.LoopXCode_Status or {}
    local stats=g.LoopXCode_StealStats or {}
    local res=g.LoopXCode_LastLassoResult or {}
    local cfg=g.LoopXCode_StealCfg or {}
    local pos=hrp and hrp.Position or Vector3.new()
    local row={t=i, pos=string.format('%.1f,%.1f,%.1f',pos.X,pos.Y,pos.Z), zone=cfg.Zone, enabled=cfg.Enabled, status=tostring(st.Text), lasso=tostring(lp:GetAttribute('LassoState')), carry=tostring(lp:GetAttribute('IsCarryingEgg')), guard=tostring(lp:GetAttribute('GuardHit')), danger=tostring(lp:GetAttribute('InDangerZone')), total=stats.Total, done=stats.Done, failed=stats.Failed, weak=stats.Weak, result=tostring(res.event), targets=#g.LoopXCode_TargetModels()}
    samples[#samples+1]=row
    job.progress(string.format('%d Z=%.1f %s',i,pos.Z,tostring(st.Text)))
    task.wait(1)
end
return samples