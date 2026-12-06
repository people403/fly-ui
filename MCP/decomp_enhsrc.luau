local mod = game.ReplicatedStorage.SlashGameplay.EnhancementPresentation
local ok, src = pcall(decompile, mod)
if not ok then return {ok=false, err=tostring(src)} end
local lines = {}
for line in string.gmatch(src, '[^\n]+') do table.insert(lines, line) end
local out = {n = #lines}
local function chunk(a, b)
  local t = {}
  for i = a, math.min(b, #lines) do t[#t+1] = i .. ': ' .. lines[i] end
  return t
end
out.a = chunk(1060, 1135)
out.b = chunk(1340, 1400)
return out
