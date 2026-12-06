local mod=game.Players.LocalPlayer.PlayerScripts.SlashGameplayClient
local ok,src=pcall(decompile,mod)
if not ok then return {err=tostring(src)} end
local out={}
local n=0
for line in string.gmatch(src,'[^\n]+') do
  if string.find(line,'Operation',1,true) or string.find(line,'SwingSpeed',1,true) or string.find(line,'swingSpeed',1,true) or string.find(line,'swing_speed',1,true) or string.find(line,'AutoSwing',1,true) or string.find(line,'SwingDelay',1,true) then
    n+=1
    out[#out+1]=tostring(n)..' '..line:gsub('^%s+',''):gsub('[\r]','')
    if n>120 then break end
  end
end
return {len=#src,n=n,hits=out}
