local g=getgenv()
for _,k in ipairs({'AntiBan','AntiAFK','AntiHit','UnlockFPS','AutoLow','HidePetPen'}) do pcall(function() g.LoopXCode_HardenToggle(k,true) end) end
local e=g.LoopXCode_ESPConfig e.Enabled=true e.ESPPlayers=true e.ESPPets=true e.ESPGuards=true e.ShowInfo=true e.FixedSize=true e.TeamCheck=false e.MaxDistance=1500
pcall(function() g.LoopXCode_SetHudHidden(false) end)
g.LoopXCode_ApplyAutoSteal(true)
local samples={}
for i=1,4 do
  local lock=g.LoopXCode_CatchLock
  local s={i=i,enabled=g.LoopXCode_StealCfg.Enabled,busy=g.LoopXCode_StealCfg.Busy,model=lock.model and lock.model.Name,id=lock.id,fails=lock.fails,turkey=lock.model and g.LoopXCode_IsFarmTurkey(lock.model:GetAttribute('PetName')) or false}
  samples[#samples+1]=s
  job.progress(s)
  task.wait(2)
end
g.LoopXCode_ApplyAutoSteal(false)
pcall(function() g.LoopXCode_SaveConfig() end)
pcall(function() g.LoopXCode_HardenSave() end)
return samples