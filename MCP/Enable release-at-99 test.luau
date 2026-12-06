local g=getgenv()
local s=g.LoopXCode_StealCfg
s.Zone='EnchantedForest'
s.TeleportAt=0.99
g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Catch Map'],'EnchantedForest')
task.spawn(function() g.LoopXCode_ApplyAutoSteal(true) end)
return {zone=s.Zone,teleportAt=s.TeleportAt,fast=s.FastTravel}