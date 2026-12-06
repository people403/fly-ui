local H=getgenv().ElenaHub
local RS=game.ReplicatedStorage
local LP=game.Players.LocalPlayer
local marks={}
local function m(s) marks[#marks+1]=s end
local ok,err=pcall(function()
  m('start')
  local holder=RS:FindFirstChild('SlashInventory')
  local remotes=holder and holder:FindFirstChild('Remotes')
  local snapshotRemote=remotes and remotes:FindFirstChild('GetSnapshot')
  local panel=LP:FindFirstChildOfClass('PlayerGui')
  local inv=panel and panel:FindFirstChild('SlashInventory')
  local equip=inv and inv:FindFirstChild('EquipRequest')
  m('found '..tostring(not not snapshotRemote)..'/'..tostring(not not equip))
  local ok2,response=pcall(function() return snapshotRemote:InvokeServer() end)
  m('invoke '..tostring(ok2)..' '..type(response))
  local snap=response.Snapshot or response
  m('snap')
  local catalog=require(RS.SlashInventory.ItemCatalog)
  m('catalog')
  local bestUid,bestDamage
  for uid,item in pairs(snap.Items or {}) do
    local id=item.DefinitionId or item.Definition or item.Id
    local def=catalog[id]
    local dmg=def and (def.Damage or def.Power) or 0
    if dmg>0 and (not bestDamage or dmg>bestDamage) then bestDamage=dmg; bestUid=uid end
  end
  m('best '..tostring(bestUid))
  local held=snap.Equipment and snap.Equipment.HeldUID
  m('held '..tostring(held))
  equip:Fire(bestUid)
  m('fired')
end)
return {ok=ok,err=err,marks=marks}
