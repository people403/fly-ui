local g=getgenv()
local p=game.Players.LocalPlayer
local c=p.Character
local h=c and c:FindFirstChildOfClass('Humanoid')
local r=c and c:FindFirstChild('HumanoidRootPart')
local cfg=g.LoopXCode_SpeedCfg
if not h or not r or not cfg then return {err='missing refs'} end
local oldValue=cfg.Value
local oldEnabled=cfg.Enabled
cfg.Enabled=true
local RS=game:GetService('RunService')
local MapArea=nil
pcall(function() MapArea=require(game:GetService('ReplicatedStorage').Module.MapArea) end)
local function clearDirection()
  local best=Vector3.new(0,0,-1)
  local bestScore=-1
  for i=0,15 do
    local a=i*math.pi/8
    local d=Vector3.new(math.cos(a),0,math.sin(a))
    local score=0
    for _,dist in ipairs({150,300,500}) do
      local ok,inside=true,true
      if MapArea then ok,inside=pcall(function() return MapArea.Inside(r.Position+d*dist) end) end
      if ok and inside then score=score+dist else break end
    end
    if score>bestScore then bestScore=score; best=d end
  end
  return best, bestScore
end
local function probe(speed)
  cfg.Value=speed
  task.wait(0.4)
  local dir,score=clearDirection()
  local start=r.Position
  local samples={}
  local running=true
  local conn
  conn=RS.Heartbeat:Connect(function(dt)
    if not running then return end
    h:Move(dir,false)
    local now=r.Position
    local v=r.AssemblyLinearVelocity
    samples[#samples+1]={p=now,ws=h.WalkSpeed,vel=v.Magnitude,st=tostring(h:GetState())}
  end)
  task.wait(2)
  running=false
  if conn then conn:Disconnect() end
  local stop=r.Position
  local path=0
  local maxStep=0
  local minStep=math.huge
  local backwards=0
  local maxVel=0
  local wsMin=math.huge
  local wsMax=0
  local last=start
  local states={}
  for i,s in ipairs(samples) do
    local step=(s.p-last).Magnitude
    path=path+step
    if step>maxStep then maxStep=step end
    if step<minStep then minStep=step end
    if step>1 and (s.p-last):Dot(dir)<0 then backwards=backwards+1 end
    if s.vel>maxVel then maxVel=s.vel end
    if s.ws<wsMin then wsMin=s.ws end
    if s.ws>wsMax then wsMax=s.ws end
    states[s.st]=(states[s.st] or 0)+1
    last=s.p
  end
  local net=(stop-start).Magnitude
  task.wait(1)
  local afterWait=r.Position
  local snap=(afterWait-stop).Magnitude
  return {speed=speed,dirScore=score,start={start.X,start.Y,start.Z},stop={stop.X,stop.Y,stop.Z},net=net,path=path,maxStep=maxStep,minStep=minStep,backwards=backwards,maxVel=maxVel,wsMin=wsMin,wsMax=wsMax,samples=#samples,snapAfter1s=snap,states=states}
end
local out={}
for _,s in ipairs({400,2000,10000,50000}) do
  local ok,res=pcall(probe,s)
  out[#out+1]=ok and res or {speed=s,err=tostring(res)}
  task.wait(0.3)
end
cfg.Value=oldValue
cfg.Enabled=oldEnabled
job.progress('done')
return out