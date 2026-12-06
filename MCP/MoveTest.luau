local c=game.Players.LocalPlayer.Character local hum=c and c:FindFirstChildOfClass("Humanoid") local rp=c and c:FindFirstChild("HumanoidRootPart")
if not (hum and rp) then return "NO HUM" end
local before=rp.Position
local old=hum.WalkSpeed hum.WalkSpeed=130
local dir=Vector3.new(1,0,0)
for i=1,60 do hum:Move(dir,false) task.wait(0.05) end
hum.WalkSpeed=old
local after=rp.Position
return "before="..math.floor(before.X)..","..math.floor(before.Z).." after="..math.floor(after.X)..","..math.floor(after.Z).." moved="..math.floor((after-before).Magnitude)