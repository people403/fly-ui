local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local out={}
for i=1,20 do
  task.wait(0.8)
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  local s=H.bossBotStats()
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',vel=h and math.floor((h.AssemblyLinearVelocity or Vector3.zero).Magnitude+0.5) or 0,last=s.last,cycles=s.cycles,dodge=H.debug and nil}
end
H.setBossBot(false)
return out
