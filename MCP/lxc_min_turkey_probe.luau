
local g=getgenv()
local out={epoch=g.LoopXCode_RunEpoch}
for _,e in ipairs(g.LoopXCode_FinderDbEntries or {}) do
  if e.name=="Turkey" or e.name=="GoldenGobbler" then
    out[#out+1]={name=tostring(e.name),isTurkey=e.isTurkey,biome=tostring(e.biome)}
  end
end
return out
