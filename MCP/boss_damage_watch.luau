local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
local function hp()
  local b=workspace:FindFirstChild('VolcanoBossFight') and workspace.VolcanoBossFight:FindFirstChild('FurnaceDragonBoss',true)
  return b and tonumber(b:GetAttribute('Health')) or nil
end
H.setBossBot(false)
local before=hp()
H.setBossBotMap(2)
H.setBossBot(true)
local out={before=before}
for i=1,8 do task.wait(1); out[i]={t=i,hp=hp(),bot=H.bossBotStats()} end
H.setBossBot(false)
out.after=hp()
out.dealt=(before and out.after) and (before-out.after) or nil
return out
