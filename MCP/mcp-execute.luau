
    local g=getgenv()
    pcall(function() if type(g.LoopXCode_ApplyAutoSteal)=='function' then g.LoopXCode_ApplyAutoSteal(false) end end)
    local s=g.LoopXCode_StealCfg; if s then s.Enabled=false; s.Busy=false end
    g.LoopXCode_ForceStop=true
  