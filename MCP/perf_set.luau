print("BS1")
local h = getgenv().LoopXCode_UIHandles["Boost Performance"]
h:Set(true)
task.wait(0.6)
print("BS2ON", game:GetService("Lighting").GlobalShadows, getgenv().LoopXCode_PerfState and getgenv().LoopXCode_PerfState.on)
h:Set(false)
task.wait(0.6)
print("BS3OFF", game:GetService("Lighting").GlobalShadows, getgenv().LoopXCode_PerfState and getgenv().LoopXCode_PerfState.on)