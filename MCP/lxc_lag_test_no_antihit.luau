local g=getgenv() local RS=game:GetService("RunService") local s=g.LoopXCode_StealCfg
local function ensureOff() pcall(function() g.LoopXCode_HardenToggle("AntiHit", false) end) end
ensureOff()
local prev=s.Enabled
local out={epoch=g.LoopXCode_RunEpoch,antiAtStart=g.LoopXCode_HardenCfg.AntiHit}
local function sample(label,sec)
  local f={n=0,max=0,over33=0,over50=0,over100=0,over250=0,sum=0,top={}}
  local c=RS.Heartbeat:Connect(function(dt)
    local ms=dt*1000 f.n+=1 f.sum+=ms if ms>f.max then f.max=ms end
    if ms>33 then f.over33+=1 end if ms>50 then f.over50+=1 end if ms>100 then f.over100+=1 end if ms>250 then f.over250+=1 end
    if ms>100 then f.top[#f.top+1]=math.floor(ms) end
  end)
  local t=os.clock() while os.clock()-t<sec do task.wait() end
  c:Disconnect()
  table.sort(f.top,function(a,b) return a>b end)
  return {label=label,frames=f.n,fps=f.n/sec,avgMs=f.n>0 and f.sum/f.n or 0,maxMs=f.max,over33=f.over33,over50=f.over50,over100=f.over100,over250=f.over250,top=f.top}
end
local ok,err=xpcall(function()
  out.off=sample("off",3)
  s.Enabled=true pcall(function() g.LoopXCode_ApplyAutoSteal(true) end)
  out.antiAfterOn=g.LoopXCode_HardenCfg.AntiHit
  task.wait(1)
  out.on=sample("on",8)
  out.status=tostring(g.LoopXCode_Status and g.LoopXCode_Status.Detail or "")
  out.stats={done=g.LoopXCode_StealStats.Done,failed=g.LoopXCode_StealStats.Failed,weak=g.LoopXCode_StealStats.Weak}
  out.wild=#workspace.WildPets:GetChildren()
  out.mount={lastAt=g.LoopXCode_MountScan.lastAt,bestId=g.LoopXCode_MountScan.bestId}
end,debug.traceback)
if not ok then out.error=tostring(err) end
s.Enabled=prev pcall(function() g.LoopXCode_ApplyAutoSteal(prev) end) ensureOff()
return out