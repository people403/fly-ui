local g=getgenv()
local s=g.LoopXCode_StealCfg or {}
s.Enabled=false
s.Busy=false
pcall(function() g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Auto Catch'],false) end)
g.LoopXCode_WeakSkip={}
return {enabled=s.Enabled}