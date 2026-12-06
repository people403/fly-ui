local H = getgenv().ElenaHub
local before = H.superStats()
H.setSuperAttack(true)
task.wait(0.4)
local ok, res = pcall(function() return H.superBurst() end)
task.wait(2.0)
local after = H.superStats()
H.setSuperAttack(false)
return { ok = ok, res = tostring(res), before = before, after = after, breakOn = H.breakStats().on, stealOn = H.godStats().god }
