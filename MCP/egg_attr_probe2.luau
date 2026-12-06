local out = {}
local function dump(inst)
  local a = {}
  for k, v in pairs(inst:GetAttributes()) do a[#a+1] = tostring(k) .. '=' .. tostring(v) end
  table.sort(a)
  return table.concat(a, ' | ')
end
local folder = game.Workspace:FindFirstChild('SlashRuntime')
folder = folder and folder:FindFirstChild('Pickups')
if folder then
  local n = 0
  for _, c in ipairs(folder:GetChildren()) do
    table.insert(out, c.Name .. ' -> ' .. dump(c))
    n = n + 1
    if n >= 4 then break end
  end
end
local eggf = game.Workspace:FindFirstChild('SlashRuntime')
eggf = eggf and eggf:FindFirstChild('Eggs')
if eggf then
  local n = 0
  for _, c in ipairs(eggf:GetChildren()) do
    table.insert(out, 'EGG ' .. c.Name .. ' -> ' .. dump(c))
    n = n + 1
    if n >= 4 then break end
  end
end
return { folder = folder and folder:GetFullName() or 'none', sample = out }
