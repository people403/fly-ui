local H = getgenv().ElenaHub
local LP = game.Players.LocalPlayer
local remotes = game.ReplicatedStorage:FindFirstChild('SlashInventory') and game.ReplicatedStorage.SlashInventory:FindFirstChild('Remotes')
local getSnap = remotes and remotes:FindFirstChild('GetSnapshot')
local snap = getSnap and getSnap:InvokeServer()
local swords = {}
if snap and snap.Inventory then
  for _, it in pairs(snap.Inventory) do
    local typ = tostring(it.ItemType or it.Type or ''):lower()
    if typ:find('sword') or it.SwordStats then
      table.insert(swords, { uid = tostring(it.UID or it.uid), name = tostring(it.DisplayName or it.Name), base = tonumber(it.BaseDamage or (it.SwordStats and it.SwordStats.BaseDamage)) or 0, lvl = tostring(it.Level) })
    end
  end
end
table.sort(swords, function(a,b) return a.base > b.base end)
return { target = H.debug and H.debug.target and H.debug.target(), held = snap and snap.Equipment and tostring(snap.Equipment.HeldUID), swords = swords, count = #swords }
