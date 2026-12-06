local remote=game.ReplicatedStorage.Remotes:FindFirstChild("Analytics")
if not remote then return {noRemote=true} end
local counts={Idle=0,Active=0,other=0,seen=0}
local H={}
local installed=false
pcall(function()
 H.orig=hookmetamethod(game,"__namecall",function(self,...)
  local method=getnamecallmethod()
  if not checkcaller() and self==remote and method=="FireServer" then
   counts.seen+=1
   local a=...
   if a=="Idle" then counts.Idle+=1 elseif a=="Active" then counts.Active+=1 else counts.other+=1 end
  end
  return H.orig(self,...)
 end)
 installed=H.orig~=nil
end)
if not installed then return {hookFail=true} end
local started=os.clock()
local nextReport=10
while os.clock()-started < 75 and not job.cancelled() do
 task.wait(0.5)
 local e=os.clock()-started
 if e>=nextReport then
  job.progress({elapsed=math.floor(e),counts={Idle=counts.Idle,Active=counts.Active,other=counts.other}})
  nextReport+=10
 end
end
pcall(function() hookmetamethod(game,"__namecall",H.orig) end)
return {counts=counts,anti=getgenv().LoopXCode_HardenCfg.AntiAFK,state=getgenv().LoopXCode_AntiAFKState(),cancelled=job.cancelled()}