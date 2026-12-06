local H = getgenv().ElenaHub
local before = H.breakStats()
local on = H.setAutoBreak(true)
job.log('auto break on=' .. tostring(on))
local t0 = os.clock()
while os.clock() - t0 < 14 do
  task.wait(0.5)
  local s = H.breakStats()
  if math.floor(os.clock()-t0) % 4 == 0 then
    job.log('t=' .. math.floor(os.clock()-t0) .. ' hp=' .. math.floor(s.hp or 0) .. ' weapon=' .. tostring(s.weapon) .. ' count=' .. tostring(s.count) .. ' phase=' .. tostring(s.phase))
  end
end
local after = H.breakStats()
H.setAutoBreak(false)
return { before = before, after = after, on = on }
