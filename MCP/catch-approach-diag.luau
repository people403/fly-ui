local g=getgenv()
local samples={}
for i=1,30 do
  local lock=g.LoopXCode_CatchLock
  local model=lock.model
  local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
  local p=model and (model.PrimaryPart or model:FindFirstChildWhichIsA('BasePart',true)) or nil
  local hum=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid')
  local dist=p and root and math.floor((Vector3.new(p.Position.X-root.Position.X,0,p.Position.Z-root.Position.Z)).Magnitude) or -1
  local s={i=i,key=model and model.Name or 'none',dist=dist,root=root and tostring(root.Position) or nil,target=p and tostring(p.Position) or nil,state=hum and tostring(hum:GetState()) or nil,reason=g.LoopXCode_LastCatchFailReason,fails=lock.fails,busy=g.LoopXCode_StealCfg.Busy}
  samples[#samples+1]=s
  job.progress(s)
  task.wait(0.5)
end
return samples