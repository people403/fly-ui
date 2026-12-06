local out = {}
local pres = game.ReplicatedStorage.SlashGameplay.EnhancementPresentation
local ok, src = pcall(decompile, pres)
if ok then
  local lines = {}
  for line in string.gmatch(src, '[^\n]+') do lines[#lines+1] = line end
  local hits = {}
  for i, line in ipairs(lines) do
    if string.find(line, 'u1816 =', 1, true) or string.find(line, 'u1816=', 1, true) or string.find(line, 'Mode', 1, true) then
      if #hits < 40 then hits[#hits+1] = i .. ': ' .. line end
    end
  end
  out.pres = hits
end
local rules = game.ReplicatedStorage.SlashGameplay:FindFirstChild('EnhancementRules')
if rules then
  local ok2, s2 = pcall(decompile, rules)
  if ok2 then
    local lines2 = {}
    for line in string.gmatch(s2, '[^\n]+') do lines2[#lines2+1] = line end
    out.rulesLen = #lines2
    local hits2 = {}
    for i, line in ipairs(lines2) do
      if string.find(line, 'function', 1, true) or string.find(line, 'MaxLevel', 1, true) or string.find(line, 'Material:', 1, true) then
        if #hits2 < 60 then hits2[#hits2+1] = i .. ': ' .. line end
      end
    end
    out.rules = hits2
  end
else
  out.rules = 'missing'
end
return out
