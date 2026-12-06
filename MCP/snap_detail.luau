local RS=game.ReplicatedStorage
local snap=RS.SlashInventory.Remotes.GetSnapshot:InvokeServer()
snap=snap.Snapshot or snap
local out={equipment={}}
for k,v in pairs(snap.Equipment or {}) do table.insert(out.equipment,tostring(k)..'='..tostring(v)) end
local cat=require(RS.SlashInventory.ItemCatalog)
out.swords={}
local n=0
for uid,item in pairs(snap.Items or {}) do
  local id=item.DefinitionId or item.Definition or item.Id
  local def=cat[id]
  if def and (def.Damage or def.Power or 0)>0 then
    n=n+1
    if n<=5 then table.insert(out.swords,uid..' '..tostring(id)..' dmg='..tostring(def.Damage or def.Power)..' fields='..tostring(def.Damage)..'/'..tostring(def.Power)) end
  end
end
out.swordCount=n
return out
