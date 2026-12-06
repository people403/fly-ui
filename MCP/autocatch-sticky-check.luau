local g=getgenv()
g.LoopXCode_ApplyAutoSteal(true)
local samples={}
for i=1,4 do
  local lock=g.LoopXCode_CatchLock
  local s={i=i,enabled=g.LoopXCode_StealCfg.Enabled,busy=g.LoopXCode_StealCfg.Busy,model=lock.model and lock.model.Name,id=lock.id,fails=lock.fails}
  samples[#samples+1]=s
  job.progress(s)
  task.wait(2)
end
g.LoopXCode_ApplyAutoSteal(false)
return samples