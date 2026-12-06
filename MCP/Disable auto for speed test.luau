local g=getgenv()
local s=g.LoopXCode_StealCfg
s.Enabled=false
s.Busy=false
pcall(function() g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Auto Catch'],false) end)
return {enabled=s.Enabled}