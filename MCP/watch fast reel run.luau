
local g = getgenv()
local lp = game.Players.LocalPlayer
local rs = game.ReplicatedStorage
local start = os.clock()
local lastSig = ""
local lastLog = 0
local function enabledCount(remote)
    if not remote then return "-" end
    local ok, cs = pcall(getconnections, remote.OnClientEvent)
    if not ok or type(cs) ~= "table" then return "-" end
    local on = 0
    for _, c in ipairs(cs) do
        local okEnabled, v = pcall(function() return c.Enabled end)
        if okEnabled and v ~= false then on += 1 end
    end
    return string.format("%d/%d", on, #cs)
end
while os.clock() - start < 52 and not job.cancelled() do
    local t = math.floor((os.clock() - start) * 10) / 10
    local st = g.LoopXCode_StealStats or {}
    local dbg = g.LoopXCode_ReelDebug or {}
    local ext = g.LoopXCode_LastExtraction or {}
    local lr = g.LoopXCode_LastLassoResult or {}
    local dv = g.LoopXCode_DeliveryVerify or {}
    local gb = g.LoopXCode_GuardianBlock or {}
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local gameRem = rs.Remotes:FindFirstChild("Game")
    local row = {
        t=t, z=hrp and math.floor(hrp.Position.Z) or 0,
        phase=tostring(rs:GetAttribute("DayNightPhase") or "Day"),
        total=tonumber(st.Total) or 0, done=tonumber(st.Done) or 0, failed=tonumber(st.Failed) or 0,
        state=tostring(lp:GetAttribute("LassoState") or "Idle"),
        prog=tonumber(lp:GetAttribute("LassoProgress")) or 0,
        carry=lp:GetAttribute("IsCarryingEgg") == true,
        slots=tonumber(lp:GetAttribute("EggSlotsFree")) or 0,
        guardHit=tonumber(lp:GetAttribute("GuardHit") or 0) or 0,
        result=tostring(lr.event or ""), reason=tostring(type(lr.payload)=='table' and (lr.payload.Reason or lr.payload.reason) or ''),
        taps=tonumber(dbg.taps) or 0, stopProg=tonumber(dbg.stopProgress) or 0,
        stopped=dbg.stopped == true, dashed=dbg.dashed == true, ran=dbg.run == true,
        escaped=dbg.escaped == true, reelResult=tostring(dbg.result or ''),
        extGuard=tonumber(ext.guard) or 0, extSpeed=tonumber(ext.speed) or 0,
        extStep=tonumber(ext.step) or 0, extFinal=tonumber(ext.finalStep) or 0,
        measured=tonumber(ext.measured) or 0,
        capturedAt=tonumber(g.LoopXCode_LastCapturedAt or 0) or 0,
        undeliveredUid=tostring(g.LoopXCode_LastUndeliveredUid or ''),
        finishUid=tostring(dv.finishUid or ''), securedUid=tostring(dv.securedUid or ''),
        block=tostring(gb.blocked == true), blockN=gb.conns and #gb.conns or 0,
        effectOn=enabledCount(gameRem and gameRem:FindFirstChild('GuardHitEffect')),
        ragdollOn=enabledCount(gameRem and gameRem:FindFirstChild('Ragdoll')),
        reelOn=enabledCount(rs.Remotes.Lasso:FindFirstChild('Reel')),
        releaseOn=enabledCount(rs.Remotes.Lasso:FindFirstChild('Release'))
    }
    local sig = table.concat({row.state,row.result,row.reason,tostring(row.carry),tostring(row.stopped),tostring(row.dashed),tostring(row.ran),tostring(row.escaped),tostring(row.done),tostring(row.failed),tostring(row.block),row.effectOn},'|')
    if sig ~= lastSig or t - lastLog >= 5 then
        lastSig = sig
        lastLog = t
        job.log(string.format('t=%.1f z=%d phase=%s st=%s p=%.4f carry=%s slots=%d gh=%d res=%s/%s taps=%d stop=%s/%s dash=%s run=%s esc=%s done=%d/%d fail=%d ext=%d/%d/%d->%d m=%d cap=%s undel=%s dv=%s/%s blk=%s(%d) eff=%s rag=%s reel=%s rel=%s',
            row.t,row.z,row.phase,row.state,row.prog,tostring(row.carry),row.slots,row.guardHit,row.result,row.reason,row.taps,tostring(row.stopProg),tostring(row.stopped),tostring(row.dashed),tostring(row.ran),tostring(row.escaped),row.done,row.total,row.failed,row.extGuard,row.extSpeed,row.extStep,row.extFinal,row.measured,tostring(row.capturedAt>0),row.undeliveredUid,row.finishUid,row.securedUid,row.block,row.blockN,row.effectOn,row.ragdollOn,row.reelOn,row.releaseOn))
        job.progress(row)
    end
    task.wait(0.25)
end
return {done=tonumber((g.LoopXCode_StealStats or {}).Done) or 0, failed=tonumber((g.LoopXCode_StealStats or {}).Failed) or 0}
