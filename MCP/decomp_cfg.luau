local m = game.ReplicatedStorage.SlashGameplay:FindFirstChild('EnhancementConfig')
if not m then return 'missing' end
local ok, src = pcall(decompile, m)
if not ok then return tostring(src) end
return {len=#src, src=src}
