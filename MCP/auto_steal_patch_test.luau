local H = getgenv().ElenaHub
local before = { count = H.debug.pickupCount(), target = H.debug.target() }
local on = H.setAutoSteal(true)
job.log('auto steal on=' .. tostring(on))
local t0 = os.clock()
while os.clock() - t0 < 10 do
  task.wait(0.5)
  if os.clock() - t0 > 2 and os.clock() - t0 < 2.5 then
    job.log('mid count=' .. tostring(H.debug.pickupCount()) .. ' target=' .. tostring(H.debug.target() and H.debug.target().name))
  end
end
local after = { count = H.debug.pickupCount(), target = H.debug.target() }
H.setAutoSteal(false)
return { before = before, after = after, on = on }
