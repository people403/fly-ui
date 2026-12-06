local o = game.Players.LocalPlayer.PlayerScripts.SlashEnhancementClient
local ok, src = pcall(decompile, o)
if not ok then return {ok=false,err=tostring(src)} end
return {ok=true,len=#src,src=src}
