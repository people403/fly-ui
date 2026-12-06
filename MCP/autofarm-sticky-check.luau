local g=getgenv()
g.LoopXCode_ApplyAutoFarm(true)
local samples={}
for i=1,4 do
  local lock=g.LoopXCode_FarmLock
  local s={i=i,enabled=g.LoopXCode_FarmCfg.Enabled,model=lock.model and lock.model.Name,name=lock.name,zone=lock.zone,fails=lock.fails,turkey=lock.model and g.LoopXCode_IsFarmTurkey(lock.model:GetAttribute('PetName')) or false}
  samples[#samples+1]=s
  job.progress(s)
  task.wait(2)
end
g.LoopXCode_ApplyAutoFarm(false)
return samples