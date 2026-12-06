local g=getgenv() local RS=game:GetService("RunService") local f=g.LoopXCode_FarmCfg
local function setAnti(v) pcall(function() g.LoopXCode_HardenToggle("AntiHit", v) end) end
setAnti(false)
local prev=f.Enabled
local out={epoch=g.LoopXCode_RunEpoch,antiStart=g.LoopXCode_HardenCfg.AntiHit}
local function sample(label,sec)
  local s={n=0,max=0,over33=0,over50=0,over100=0,over250=0,sum=0}
  local c=RS.Heartbeat:Connect(function(dt)
    local ms=dt*1000 s.n+=1 s.sum+=ms if ms>s.max then s.max=ms end
    if ms>33 then s.over33+=1 end if ms>50 then s.over50+=1 end if ms>100 then s.over100+=1 end if ms>250 then s.over250+=1 end
  end)
  local t=os.clock() while os.clock()-t<sec do task.wait() end
  c:Disconnect()
  return {label=label,frames=s.n,fps=math.floor((s.n/sec)*10)/10,avgMs=s.n>0 and math.floor((s.sum/s.n)*100)/100 or 0,maxMs=math.floor(s.max*100)/100,over33=s.over33,over50=s.over50,over100=s.over100,over250=s.over250}
end
local ok,err=xpcall(function()
  out.off=sample("off",3)
  f.Enabled=true pcall(function() g.LoopXCode_ApplyAutoFarm(true) end)
  out.antiDuring=g.LoopXCode_HardenCfg.AntiHit
  task.wait(1)
  out.on=sample("on",8)
  out.lastTarget=tostring(g.LoopXCode_FarmCfg.LastTarget or "")
  out.coins=g.LoopXCode_FarmCfg.CoinsGained
  out.status=tostring(g.LoopXCode_Status and g.LoopXCode_Status.Detail or "")
end,debug.traceback)
if not ok then out.error=tostring(err) end
f.Enabled=prev pcall(function() g.LoopXCode_ApplyAutoFarm(prev) end) setAnti(false)
return out