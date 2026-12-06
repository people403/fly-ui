local g=getgenv()
return {epoch=g.LoopXCode_RunEpoch, enabled=g.LoopXCode_StealCfg and g.LoopXCode_StealCfg.Enabled, zone=g.LoopXCode_StealCfg and g.LoopXCode_StealCfg.Zone}