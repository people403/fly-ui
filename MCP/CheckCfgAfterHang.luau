-- reload marker: verify file content is current
local g=getgenv()
local S=g.LoopXCode_StealCfg
return table.concat({
 "ValueTier="..tostring(S and S.ValueTier),
 "MinValue="..tostring(S and S.MinValue),
 "Rarities="..tostring(g.LoopXCode_AllRarities and #g.LoopXCode_AllRarities)
}," | ")