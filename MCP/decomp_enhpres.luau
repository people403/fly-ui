local names = {'EnhancementPresentation','EnhancementCommerce'}
local RS = game.ReplicatedStorage.SlashGameplay
local out = {}
for _, n in ipairs(names) do
  local mod = RS:FindFirstChild(n)
  if mod then
    local ok, src = pcall(decompile, mod)
    if ok and type(src) == 'string' then
      local lines = {}
      local i = 0
      for line in string.gmatch(src, '[^\n]+') do
        i += 1
        if string.find(line, 'EnhancementRequest', 1, true) or string.find(line, 'InvokeServer', 1, true) or string.find(line, 'Request', 1, true) then
          table.insert(lines, i .. ': ' .. line)
        end
      end
      out[n] = {len = #src, hits = lines}
    else
      out[n] = {err = tostring(src)}
    end
  else
    out[n] = 'missing'
  end
end
return out
