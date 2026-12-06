local function val(o)
  if o:IsA('BasePart') then return o.Position end
  local h=o:FindFirstChild('HumanoidRootPart')
  if h then return h.Position end
  local ok,p=pcall(function() return o:GetPivot().Position end)
  if ok then return p end
  return nil
end
local function dumpAround() local out={}
  local b=workspace.GalacticBossFit or workspace.GalacticBossFight
  b=workspace.GalacticBossFight and workspace.GalacticBossFight:FindFirstChild('GalacticMoleBoss',true)
  if not b then return {n=0} end
  for _,o in ipairs(workspace:GetDescendants()) do
    local v=val(o)
    if v then
      local d=(b.Position - v).Magnitude
      if d<200 then out[#out+1]=o.Name..'|'..o.ClassName..'|'..math.floor(d*10)/10 end
    end
  end
  table.sort(out)
  return {n=#out, items=out}
end
local H=getgenv().ElenaHub local p=game.Players.LocalPlayer
local function zone() return not not p:GetAttribute('ZoneBossActive') end
H.setBossBot(false) task.wait(0.3)
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<8 and not zone() do task.wait(0.05) end
local out={entered=zone()}
for i=1,12 do task.wait(0.8) local d=dumpAround() out[i]={d=d.n, items=d.items} end
H.setBossBot(false)
return out
