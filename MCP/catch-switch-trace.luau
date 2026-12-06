local g=getgenv()
local events={}
local last=''
for i=1,40 do
  local lock=g.LoopXCode_CatchLock
  local model=lock.model
  local key=model and (model.Name..':'..tostring(lock.id)) or 'none'
  local p=model and model.PrimaryPart or (model and model:FindFirstChildWhichIsA('BasePart',true))
  local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
  local dist=p and root and math.floor((p.Position-root.Position).Magnitude) or -1
  local ev={i=i,key=key,fails=lock.fails,busy=g.LoopXCode_StealCfg.Busy,reason=g.LoopXCode_LastCatchFailReason,dist=dist,captured=model and tostring(model:GetAttribute('CapturedBy')) or nil}
  if key~=last then events[#events+1]=ev last=key end
  job.progress(ev)
  task.wait(0.35)
end
return events