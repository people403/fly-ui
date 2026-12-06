print("FP1")
local cap
pcall(function() cap = typeof(getfpscap)=="function" and getfpscap() or "no-api" end)
print("FP2CAP", tostring(cap))
pcall(function() if typeof(setfpscap)=="function" then setfpscap(240) end end)
print("FP3", typeof(setfpscap)=="function" and "ok" or "missing")