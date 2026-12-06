local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local function zone() return not not p:GetAttribute('ZoneBossActive') end local out={}
H.setBossBot(false) task.wait(0.3)
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<8 and not zone() do task.wait(0.05) end
out.entrySec=os.clock()-t0
for i=1,28 do
  task.wait(0.8)
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  local s=H.bossBotStats()
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',zone=zone(),fly=H.godStats().fly,respawn=s.respawnBlocks,arena=s.arena,last=s.last,cycles=s.cycles}
end
H.setBossBot(false)
return out
