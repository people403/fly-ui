
task.wait(4)
local g=getgenv()
local out={epoch=g.LoopXCode_RunEpoch}
out.finder={
  helper=type(g.LoopXCode_BuildFinder),
  refresh=type(g.LoopXCode_RefreshFinder),
  db=#(g.LoopXCode_FinderDbEntries or {}),
  live=#(g.LoopXCode_FinderLiveEntries or {}),
  err=g.LoopXCode_FinderDetectError and tostring(g.LoopXCode_FinderDetectError):sub(1,180) or nil,
  elems={}, turkeyDb={}, liveTurkey={}, liveNames={}
}
pcall(function()
  for i,e in ipairs(g.LoopXCode_FinderSection.Elements or {}) do
    out.finder.elems[i]=tostring(e.Title or e.Placeholder or "?")
  end
end)
pcall(function()
  for _,e in ipairs(g.LoopXCode_FinderDbEntries or {}) do
    if e.isTurkey then out.finder.turkeyDb[#out.finder.turkeyDb+1]=tostring(e.name) end
  end
  for i,e in ipairs(g.LoopXCode_FinderLiveEntries or {}) do
    if e.isTurkey then out.finder.liveTurkey[#out.finder.liveTurkey+1]=tostring(e.name) end
    if i<=8 then out.finder.liveNames[i]=tostring(e.name) end
  end
end)
local h=gethui and gethui() or game.CoreGui
out.hud=h:FindFirstChild("LXC_HudGui")~=nil
out.logo=h:FindFirstChild("LXC_ToggleGui")~=nil
local s=g.LoopXCode_StealCfg or {}
local rarity=tostring(s.EffectiveRarity or s.Rarity or "Any")
local income=tonumber(s.CustomIncome) or 0
local zone=tostring(s.Zone or "Any")
local function probe(nm)
  local info={name=nm,income=income+1000,tier=(rarity~="Any" and rarity or "Common"),zone=zone}
  local ok,v=pcall(function() return g.LoopXCode_MatchesFilter(info) end)
  return ok and v==true or false
end
out.filter={rarity=rarity,income=income,zone=zone,bunny=probe("Bunny"),turkey=probe("Turkey"),wildTurkey=probe("WildTurkey"),golden=probe("GoldenGobbler")}
out.toggles={steal=s.Enabled==true,farm=g.LoopXCode_FarmCfg and g.LoopXCode_FarmCfg.Enabled==true,anti=g.LoopXCode_HardenCfg and g.LoopXCode_HardenCfg.AntiHit==true}
return out
