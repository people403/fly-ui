local mod=game.Players.LocalPlayer.PlayerScripts.SlashGameplayClient
local ok,src=pcall(decompile,mod)
if not ok then return {err=tostring(src)} end
local hits={}
local seen={}
for line in string.gmatch(src,'[^\n]+') do
  if string.find(line,'Operation',1,true) or string.find(line,'"Slash"',1,true) or string.find(line,'"Auto"',1,true) or string.find(line,'AutoSwing',1,true) or string.find(line,'SwingSpeed',1,true) or string.find(line,'swingSpeed',1,true) or string.find(line,'swing_speed',1,true) then
    if #hits<80 then table.insert(hits,line:gsub('^%s+','')) end
  end
end
return {len=#src,hits=hits}
