local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
H.setBossBotMap(2)
H.setBossBot(false)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<14 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
task.wait(2)
local me=p.Character.HumanoidRootPart.Position
local out={zone=not not p:GetAttribute('ZoneBossActive'),pos=tostring(me),bot=H.bossBotStats(),near={}}
for _,o in ipairs(workspace:GetDescendants()) do
  local n=o.Name:lower()
  if (n:find('dragon') or n:find('boss') or n:find('furnace') or n:find('guard')) and (o:IsA('BasePart') or o:IsA('Model')) then
    local pp=o:IsA('BasePart') and o.Position or (o:FindFirstChild('HumanoidRootPart') and o:FindFirstChild('HumanoidRootPart').Position or nil)
    if pp then table.insert(out.near,string.format('%.0f %s',(pp-me).Magnitude,o:GetFullName())) end
  end
end
table.sort(out.near)
return out
