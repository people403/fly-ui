local H = getgenv().ElenaHub
local LP = game.Players.LocalPlayer
local char = LP.Character
local hum = char:FindFirstChildOfClass('Humanoid')
local hrp = char:FindFirstChild('HumanoidRootPart')
local before = { health = hum.Health, max = hum.MaxHealth, state = tostring(hum:GetState()), v = tostring(hrp.AssemblyLinearVelocity), pvp = LP:GetAttribute('SlashPvPKnockbackUntil'), slow = LP:GetAttribute('SlashSlowMode'), rag = char:GetAttribute('Ragdolled') }

hum.Health = 250000
LP:SetAttribute('SlashPvPKnockbackUntil', 9999999999)
LP:SetAttribute('SlashPvPStunUntil', 9999999999)
LP:SetAttribute('SlashSlowMode', true)
char:SetAttribute('Ragdolled', true)
char:SetAttribute('SlashStunnedUntil', 9999999999)
hrp.AssemblyLinearVelocity = Vector3.new(150, 80, 150)

task.wait(0.4)

local after = {
  health = hum.Health,
  max = hum.MaxHealth,
  state = tostring(hum:GetState()),
  v = tostring(hrp.AssemblyLinearVelocity),
  pvp = LP:GetAttribute('SlashPvPKnockbackUntil'),
  pvpStun = LP:GetAttribute('SlashPvPStunUntil'),
  slow = LP:GetAttribute('SlashSlowMode'),
  rag = char:GetAttribute('Ragdolled'),
  charStun = char:GetAttribute('SlashStunnedUntil'),
  stats = H.godStats(),
}
return { before = before, after = after }
