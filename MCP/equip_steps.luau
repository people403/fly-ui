local out={}
local RS=game.ReplicatedStorage
local holder=RS:FindFirstChild('SlashInventory')
local remotes=holder and holder:FindFirstChild('Remotes')
local snapR=remotes and remotes:FindFirstChild('GetSnapshot')
local pg=game.Players.LocalPlayer.PlayerGui:FindFirstChild('SlashInventory')
local equip=pg and pg:FindFirstChild('EquipRequest')
out.found={snap=not not snapR,equip=not not equip}
local ok,resp=pcall(function() return snapR:InvokeServer() end)
out.snap={ok=ok,type=type(resp)}
if ok and type(resp)=='table' then
  local snap=resp.Snapshot or resp
  out.keys={}
  for k,v in pairs(snap) do table.insert(out.keys,tostring(k)..'='..type(v)) end
  local okcat,cat=pcall(function() return require(RS.SlashInventory.ItemCatalog) end)
  out.catalog={ok=okcat,type=type(cat)}
  if okcat and type(cat)=='table' then
    local n=0
    for uid,item in pairs(snap.Items or {}) do
      n=n+1
      if n<=3 then out.sample=uid..' '..tostring(item.DefinitionId) end
    end
    out.items=n
  end
end
return out
