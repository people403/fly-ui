local H=getgenv().ElenaHub
local out={}
out.enh=H.enhanceBest()
local snap=game.ReplicatedStorage.SlashInventory.Remotes.GetSnapshot:InvokeServer()
for uid,it in pairs(snap.Snapshot.Items) do if it.Kind=='Sword' then out.sword={uid=uid,lvl=it.Data and it.Data.UpgradeLevel,def=it.DefinitionId} end end
out.stones=(snap.Snapshot.Gameplay and snap.Snapshot.Gameplay.Materials['Material:EnhancementStone'] or 0)
H.setBossBotMap(1)
H.setBossBot(true)
local function hp()
  local f=workspace:FindFirstChild('GalacticBossFight')
  local b=f and f:FindFirstChild('GalacticMoleBoss',true)
  return b and tonumber(b:GetAttribute('Health'))
end
out.hp0=hp()
out.cycles={}
for i=1,22 do
  task.wait(1)
  out.cycles[i]={t=i,cycles=H.bossBotStats().cycles,hp=hp()}
end
out.cycles.hpEnd=hp()
H.setBossBot(false)
out.hpEnd=hp()
return out
