print("BP1")
local h = getgenv().LoopXCode_UIHandles and getgenv().LoopXCode_UIHandles["Boost Performance"]
print("BP2", type(h), h and type(h.SetValue))
if h and type(h.SetValue)=="function" then
  h:SetValue(true)
  task.wait(0.5)
  print("BP3ON", game:GetService("Lighting").GlobalShadows, getgenv().LoopXCode_PerfState and getgenv().LoopXCode_PerfState.on)
  h:SetValue(false)
  task.wait(0.5)
  print("BP4OFF", game:GetService("Lighting").GlobalShadows, getgenv().LoopXCode_PerfState and getgenv().LoopXCode_PerfState.on)
end