local p=game.Players.LocalPlayer
local c=p.Character
local h=c and c:FindFirstChildOfClass('Humanoid')
local r=c and c:FindFirstChild('HumanoidRootPart')
if not h or not r then return {err='no char'} end
h.WalkSpeed=50000
local before=r.Position
job.progress('before='..tostring(before))
local ok=pcall(function() keypress(87) end)
task.wait(2)
pcall(function() keyrelease(87) end)
local after=r.Position
local vel=r.AssemblyLinearVelocity
job.progress('after='..tostring(after))
return {ok=ok,before={before.X,before.Y,before.Z},after={after.X,after.Y,after.Z},distance=(after-before).Magnitude,vel={vel.X,vel.Y,vel.Z},walk=h.WalkSpeed,state=tostring(h:GetState()),platform=h.PlatformStand}