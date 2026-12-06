local g=getgenv()
local lp=game.Players.LocalPlayer
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
if not hrp then return {err='no hrp'} end
local cs=game:GetService('CollectionService')
local best,bestD=nil,math.huge
for _,m in ipairs(cs:GetTagged('LassoEgg')) do
 local u=m:GetAttribute('EggUid'); local r=m:FindFirstChild('Root') or m.PrimaryPart
 if typeof(u)=='number' and r and m:GetAttribute('LassoedBy')==0 then
  local d=(r.Position-hrp.Position).Magnitude
  if d<bestD then best,bestD=m,d end
 end
end
if not best then return {err='no egg'} end
local root=best:FindFirstChild('Root') or best.PrimaryPart
local uid=best:GetAttribute('EggUid')
hrp.CFrame=CFrame.new(Vector3.new(root.Position.X+2,hrp.Position.Y,root.Position.Z+2))
task.wait(0.3)
g.LoopXCode_LastLassoResult.event=''
g.LoopXCode_LastLassoResult.at=0
game.ReplicatedStorage.Remotes.Lasso.Throw:FireServer(uid)
local samples={}
for i=1,20 do
 task.wait(0.1)
 samples[#samples+1]={i=i,state=tostring(lp:GetAttribute('LassoState')),carry=tostring(lp:GetAttribute('IsCarryingEgg')),result=tostring(g.LoopXCode_LastLassoResult.event),danger=tostring(lp:GetAttribute('InDangerZone'))}
 if lp:GetAttribute('LassoState')~='Idle' then break end
end
return {uid=uid,uidType=typeof(uid),zone=tostring(best:GetAttribute('Biome')),dist=bestD,samples=samples}