local g=getgenv() local RS=game:GetService("RunService") local s=g.LoopXCode_StealCfg
local prev=s.Enabled
local out={epoch=g.LoopXCode_RunEpoch,anti=g.LoopXCode_HardenCfg.AntiHit}
local function sample(label,sec)
  local n,max,over=0,0,0
  local c=RS.Heartbeat:Connect(function(dt) local ms=dt*1000 n+=1 if ms>max then max=ms end if ms>100 then over+=1 end end)
  local t=os.clock() while os.clock()-t<sec do task.wait() end c:Disconnect()
  return {label=label,frames=n,fps=math.floor(n/sec),maxMs=math.floor(max*10)/10,over100=over}
end
local ok,err=xpcall(function()
  out.off=sample("off",2)
  s.Enabled=true pcall(function() g.LoopXCode_ApplyAutoSteal(true) end)
  task.wait(1)
  out.on=sample("on",6)
  out.status=tostring(g.LoopXCode_Status and g.LoopXCode_Status.Detail or "")
  out.target=tostring(g.LoopXCode_StealCfg.TargetName or g.LoopXCode_StealCfg.Target or "")
  out.antiDuring=g.LoopXCode_HardenCfg.AntiHit
end,debug.traceback)
if not ok then out.error=tostring(err) end
s.Enabled=prev pcall(function() g.LoopXCode_ApplyAutoSteal(prev) end)
return out