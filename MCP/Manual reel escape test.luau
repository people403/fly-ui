local g=getgenv()
local lp=game.Players.LocalPlayer
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local before=hrp and tostring(hrp.Position) or 'nil'
local samples={}
g.LoopXCode_LastLassoResult.event=''
for i=1,30 do
 game.ReplicatedStorage.Remotes.Lasso.Reel:FireServer()
 task.wait(0.06)
 local st=tostring(lp:GetAttribute('LassoState'))
 local ev=tostring(g.LoopXCode_LastLassoResult.event or '')
 local carry=tostring(lp:GetAttribute('IsCarryingEgg'))
 if i%3==0 or carry=='true' or ev~='' then samples[#samples+1]={i=i,state=st,carry=carry,result=ev,guard=tostring(lp:GetAttribute('GuardHit'))} end
 if carry=='true' or ev=='Captured' then break end
 if st=='Idle' and i>4 then break end
end
local escaped=g.LoopXCode_EscapeToSafeZone()
task.wait(0.3)
local after=hrp and tostring(hrp.Position) or 'nil'
return {before=before,after=after,escaped=escaped,carry=tostring(lp:GetAttribute('IsCarryingEgg')),samples=samples}