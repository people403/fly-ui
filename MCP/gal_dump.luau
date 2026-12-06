local function dumpAround() local out={}
  local b=workspace.GalacticBossFight and workspace.GalacticBossFight:FindFirstChild('GalacticMoleBoss',true)
  if not b then return {n=0} end
  for _,o in ipairs(workspace:GetChildren()) do
    local d=(b.Position - o.Position).Magnitude
    if d<200 then out[#out+1]=o.Name..'|'..o.ClassName..'|'..math.floor(d) end
  end
  table.sort(out,function(a,b2) local _,a2=a:match('(.-)|(.-)|(.-)'); return a<b2 end)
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
