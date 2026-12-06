local g=getgenv()
local events={}
local last=''
local st=g.LoopXCode_StealStats
for i=1,80 do
  local lock=g.LoopXCode_CatchLock
  local model=lock.model
  local key=model and (model.Name..':'..tostring(lock.id)) or 'none'
  if key~=last then
    local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
    local p=model and (model.PrimaryPart or model:FindFirstChildWhichIsA('BasePart',true))
    local dist=p and root and math.floor((Vector3.new(p.Position.X-root.Position.X,0,p.Position.Z-root.Position.Z)).Magnitude) or -1
    local ev={i=i,t=math.floor(os.clock()*100)/100,key=key,dist=dist,fails=lock.fails,score=lock.score,done=st.Done,total=st.Total,failed=st.Failed,reason=g.LoopXCode_LastCatchFailReason,noclip=g.LoopXCode_NoClipState.active}
    events[#events+1]=ev
    job.progress(ev)
    last=key
  end
  task.wait(0.25)
end
return {events=events,stats=g.LoopXCode_StealStats,lock={name=g.LoopXCode_CatchLock.model and g.LoopXCode_CatchLock.model.Name,id=g.LoopXCode_CatchLock.id,fails=g.LoopXCode_CatchLock.fails}}