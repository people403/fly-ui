local g=getgenv() local RS=game:GetService("RunService") local s=g.LoopXCode_StealCfg
local wrappers={} local stats={} local origs={}
local names={"MatchesFilter","LassoTooWeak","LassoRatio","ZoneAtZ","CurrentMoneyMult","MinIncomeFilter","RequirementTagColor","SetTargetText","RefreshStealStats","RoamZone","EnsureMountedSpeed"}
for _,n in ipairs(names) do
  local key="LoopXCode_"..n local orig=g[key]
  if type(orig)=="function" then
    origs[key]=orig
    local st={n=0,total=0,max=0} stats[n]=st
    g[key]=function(...)
      local t0=os.clock()
      local r=orig(...)
      local dt=(os.clock()-t0)*1000
      st.n+=1 st.total+=dt if dt>st.max then st.max=dt end
      return r
    end
    wrappers[#wrappers+1]={key=key,orig=orig}
  end
end
local frame={hb=0,hbMax=0,hb50=0,hb100=0,rs=0,rsMax=0,rs50=0,rs100=0}
local hbConn=RS.Heartbeat:Connect(function(dt)
  frame.hb+=1 if dt>frame.hbMax then frame.hbMax=dt end
  if dt>0.05 then frame.hb50+=1 end if dt>0.1 then frame.hb100+=1 end
end)
local rsConn=RS.RenderStepped:Connect(function(dt)
  frame.rs+=1 if dt>frame.rsMax then frame.rsMax=dt end
  if dt>0.05 then frame.rs50+=1 end if dt>0.1 then frame.rs100+=1 end
end)
local prev=s.Enabled
local out={wildBefore=#workspace.WildPets:GetChildren()}
local ok,err=xpcall(function()
  s.Enabled=true pcall(function() g.LoopXCode_ApplyAutoSteal(true) end)
  task.wait(8)
end,debug.traceback)
if not ok then out.probeError=tostring(err) end
s.Enabled=prev pcall(function() g.LoopXCode_ApplyAutoSteal(prev) end)
task.wait(0.2)
rsConn:Disconnect() hbConn:Disconnect()
for _,w in ipairs(wrappers) do g[w.key]=w.orig end
out.wildAfter=#workspace.WildPets:GetChildren()
out.frame={hb=frame.hb,hbMaxMs=frame.hbMax*1000,hb50=frame.hb50,hb100=frame.hb100,rs=frame.rs,rsMaxMs=frame.rsMax*1000,rs50=frame.rs50,rs100=frame.rs100}
local rows={} for n,st in pairs(stats) do rows[#rows+1]={fn=n,calls=st.n,totalMs=st.total,avgMs=st.n>0 and st.total/st.n or 0,maxMs=st.max} end
table.sort(rows,function(a,b) return b.totalMs>a.totalMs end)
out.calls=rows
out.status=tostring(g.LoopXCode_Status and g.LoopXCode_Status.Detail or "")
return out