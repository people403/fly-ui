
local g = getgenv()
local lp = game.Players.LocalPlayer
local startDone = g.LoopXCode_StealStats and tonumber(g.LoopXCode_StealStats.Done) or 0
local samples = {}
local lastSig = ""
local deadline = os.clock() + 42
while os.clock() < deadline and not job.cancelled() do
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local st = g.LoopXCode_StealStats or {}
    local dbg = g.LoopXCode_ReelDebug or {}
    local ext = g.LoopXCode_LastExtraction or {}
    local result = g.LoopXCode_LastLassoResult or {}
    local carryModels = 0
    for _, m in ipairs(game:GetService("CollectionService"):GetTagged("LassoEgg")) do
        local by = m:GetAttribute("CapturedBy") or m:GetAttribute("DraggedBy")
        if by == lp.UserId or by == lp.Name then carryModels += 1 end
    end
    local eggFx = workspace:FindFirstChild("EggDragFx")
    local row = {
        t = math.floor((os.clock() - (deadline - 42)) * 10) / 10,
        total = tonumber(st.Total) or 0,
        done = tonumber(st.Done) or 0,
        failed = tonumber(st.Failed) or 0,
        state = tostring(lp:GetAttribute("LassoState") or "Idle"),
        prog = tonumber(lp:GetAttribute("LassoProgress")) or 0,
        carry = lp:GetAttribute("IsCarryingEgg") == true,
        result = tostring(result.event or ""),
        z = hrp and math.floor(hrp.Position.Z) or 0,
        guardHit = tonumber(lp:GetAttribute("GuardHit") or 0) or 0,
        extGuard = tonumber(ext.guard) or 0,
        extStep = tonumber(ext.step) or 0,
        reelStop = dbg.stopped == true,
        reelDash = dbg.dashed == true,
        reelRun = dbg.run == true,
        reelResult = tostring(dbg.result or ""),
        carryModels = carryModels,
        eggFx = eggFx and #eggFx:GetChildren() or 0
    }
    local sig = table.concat({row.state, row.result, tostring(row.carry), tostring(row.reelStop), tostring(row.reelDash), tostring(row.reelRun), tostring(row.done)}, "|")
    samples[#samples + 1] = row
    if sig ~= lastSig then
        lastSig = sig
        job.log(string.format("t=%.1f z=%d state=%s prog=%.4f carry=%s res=%s done=%d/%d ext=%d/%d reel=%s/%s/%s egg=%d/%d", row.t, row.z, row.state, row.prog, tostring(row.carry), row.result, row.done, row.total, row.extGuard, row.extStep, tostring(row.reelStop), tostring(row.reelDash), tostring(row.reelRun), row.carryModels, row.eggFx))
        job.progress(row)
    end
    task.wait(0.4)
end
return { startDone = startDone, endDone = g.LoopXCode_StealStats and g.LoopXCode_StealStats.Done or 0, samples = samples }
