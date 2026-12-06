local g=getgenv()
local s=g.LoopXCode_StealCfg
s.Zone='EnchantedForest'
g.LoopXCode_SetUIValue(g.LoopXCode_UIHandles['Catch Map'],'EnchantedForest')
task.spawn(function() g.LoopXCode_ApplyAutoSteal(true) end)
return {zone=s.Zone,fast=s.FastTravel,step=s.TravelStep,delay=s.TravelDelay,instant=s.InstantTP,guard=s.TPOnGuardHit,teleportAt=s.TeleportAt}