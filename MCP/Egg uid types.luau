local cs=game:GetService('CollectionService')
local out={total=0,samples={}}
for _,m in ipairs(cs:GetTagged('LassoEgg')) do
 out.total+=1
 if #out.samples<12 then
  local root=m:FindFirstChild('Root') or m.PrimaryPart
  local u=m:GetAttribute('EggUid')
  out.samples[#out.samples+1]={uid=tostring(u),type=typeof(u),bio=tostring(m:GetAttribute('Biome')),pos=root and tostring(root.Position) or 'nil',free=tostring(m:GetAttribute('LassoedBy'))..'/'..tostring(m:GetAttribute('DraggedBy'))}
 end
end
return out