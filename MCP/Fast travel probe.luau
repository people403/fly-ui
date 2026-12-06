local lp=game.Players.LocalPlayer
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local start=hrp.Position
local hum=lp.Character:FindFirstChildOfClass('Humanoid')
local old=hum.WalkSpeed
for i=1,25 do
 hrp.CFrame=CFrame.new(hrp.Position+Vector3.new(0,0,20))
 task.wait(0.03)
end
local atEnd=hrp.Position
task.wait(1)
local after=hrp.Position
hum.WalkSpeed=old
return {start=string.format('%.1f',start.Z),atEnd=string.format('%.1f',atEnd.Z),after=string.format('%.1f',after.Z),drift=string.format('%.1f',math.abs(after.Z-atEnd.Z))}