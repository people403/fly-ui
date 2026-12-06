local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local out={}
H.setBossBot(true)
for i=1,18 do
  task.wait(0.8)
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',vel=h and math.floor((h.AssemblyLinearVelocity or Vector3.new()).Magnitude+0.5) or 0,last=H.bossBotStats().last,cycles=H.bossBotStats().cycles}
end
H.setBossBot(false)
return out
