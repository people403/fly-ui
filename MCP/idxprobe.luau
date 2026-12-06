
local st = game:GetService("ReplicatedStorage").SlashGameplay.GetState:InvokeServer()
local idx = st.Profile.Index
local n=0; local sample=nil; local keys=0
for k,v in pairs(idx) do
  n=n+1
  if not sample then
    if type(v)=="table" then
      local t={} for k2,v2 in pairs(v) do t[#t+1]=tostring(k2).."="..tostring(v2) end
      sample = tostring(k).." => "..table.concat(t,", ")
    else sample = tostring(k).." => "..tostring(v) end
  end
  for _ in pairs(type(v)=="table" and v or {}) do keys=keys+1 end
end
local g=st.Profile.Gameplay
return {count=n, sample=sample, speed=g.Speed, cash=g.Cash, tread=g.TreadmillLevel, playtime=g.Playtime}
