local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local r=game.ReplicatedStorage.SlashGameplay.ZoneBossRequest local function zone() return not not p:GetAttribute('ZoneBossActive') end
local out={}
H.setBossBot(false)
pcall(function() r:InvokeServer('Leave') end)
for i=1,10 do task.wait(0.5) if zone() then break end end
H.setBossBotMap(2)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<8 and not zone() do task.wait(0.05) end
out.entrySec=os.clock()-t0
out.zone=zone()
out.last=H.bossBotStats().last
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
out.pos=h and tostring(h.Position) or 'none'
out.target=H.bossBotStats().target
H.setBossBot(false)
for i=1,14 do
  task.wait(0.8)
  h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',cycles=H.bossBotStats().cycles,last=H.bossBotStats().last,target=H.bossBotStats().target}
end
H.setBossBot(false)
return out
