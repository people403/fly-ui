local H=getgenv().ElenaHub
H.setAutoBreak(false)
H.setAutoSteal(true)
local out={}
for i=1,7 do
  task.wait(1)
  local p=game.Players.LocalPlayer
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',safe=H.debug.insideSafe(),target=H.debug.target(),pickups=H.debug.pickupCount()}
end
H.setAutoSteal(false)
return out
