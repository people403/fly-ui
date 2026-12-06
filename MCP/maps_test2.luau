local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
local out={}
local maps={3,4,5}
for _,m in ipairs(maps) do
  H.setBossBot(false)
  H.setBossBotMap(m)
  H.setBossBot(true)
  local row={map=H.bossBotStats().map, entered=false, last='', cycles=0, pos='-'}
  for i=1,8 do
    task.wait(0.75)
    if p:GetAttribute('ZoneBossActive') or p:GetAttribute('TowerActive') then row.entered=true end
    row.last=H.bossBotStats().last
    row.cycles=H.bossBotStats().cycles
    local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
    row.pos=h and tostring(h.Position) or 'none'
    if row.entered then break end
  end
  H.setBossBot(false)
  row.cyclesEnd=H.bossBotStats().cycles
  out[m]=row
end
return out
