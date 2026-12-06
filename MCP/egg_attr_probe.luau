local out = {}
local function dump(inst)
  local a = {}
  for k, v in pairs(inst:GetAttributes()) do a[#a+1] = tostring(k) .. '=' .. tostring(v) end
  table.sort(a)
  return table.concat(a, ' | ')
end
local folder = game.Workspace:FindFirstChild('Pickups')
if not folder then
  for _, o in ipairs(game.Workspace:GetChildren()) do
    if o.Name:lower():find('pickup') then folder = o break end
  end
end
local n = 0
if folder then
  for _, c in ipairs(folder:GetChildren()) do
    table.insert(out, c.Name .. ' -> ' .. dump(c))
    n = n + 1
    if n >= 5 then break end
  end
end
for _, c in ipairs(game.Workspace:GetChildren()) do
  if c.Name:lower():find('reward') then
    table.insert(out, c.Name .. ' -> ' .. dump(c))
    n = n + 1
    if n >= 8 then break end
  end
end
return { folder = folder and folder:GetFullName() or 'none', sample = out }
