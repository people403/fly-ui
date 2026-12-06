
local H = game:GetService('HttpService')
local g = getgenv()
local lp = game.Players.LocalPlayer
local rem = game.ReplicatedStorage.Remotes
local sc = g.LoopXCode_StealCfg
for _,c in ipairs(g.LoopXCode_AllStealCfgs or {}) do c.Enabled=false c.Busy=false end
g.LoopXCode_StealOwner = nil
sc.Rarity='Transcendent'
sc.Zone='Candy'
sc.CustomIncome=''
sc.ReelMode='Safe'
local hrp = lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
if not hrp then return 'no hrp' end
local t = {phases={},b0=tonumber(lp:GetAttribute('BagPets') or 0) or 0,secured=0,carryEver=false,safeVisits=0}
g.LoopXCode_RetryTest2 = t
t.con = rem.CatchSecured.OnClientEvent:Connect(function() t.secured += 1 end)
g.LoopXCode_ApplyAutoSteal(true)
for phase,mode in ipairs({'Safe','Fast'}) do
  sc.ReelMode = mode
  local p = {mode=mode,starts=0,minZ=1e9,maxZ=-1e9,lastCapt=false,log={}}
  t.phases[phase] = p
  for i=1,250 do
    if job.cancelled() then break end
    task.wait(0.1)
    local z = hrp and math.floor(hrp.Position.Z) or 0
    local capt = lp:GetAttribute('Capturing') == true
    local carry = tostring(lp:GetAttribute('Carrying') or '')
    if capt and not p.lastCapt then
      p.starts += 1
      if #p.log < 20 then p.log[#p.log+1] = {t=math.floor(i/10),z=z,bag=tonumber(lp:GetAttribute('BagPets') or 0) or 0} end
    end
    p.lastCapt = capt
    if carry ~= '' then t.carryEver = true end
    if z > p.maxZ then p.maxZ = z end
    if z < p.minZ then p.minZ = z end
    if z > -1000 then t.safeVisits += 1 end
    if i % 125 == 0 then job.progress({mode=mode,starts=p.starts,z=z,minZ=p.minZ,maxZ=p.maxZ}) end
  end
end
g.LoopXCode_ApplyAutoSteal(false)
for _,c in ipairs(g.LoopXCode_AllStealCfgs or {}) do c.Enabled=false c.Busy=false end
sc.Enabled=false sc.Busy=false sc.Rarity='Any' sc.Zone='Any' sc.CustomIncome='' sc.ReelMode='Safe'
t.con:Disconnect()
t.b1=tonumber(lp:GetAttribute('BagPets') or 0) or 0
t.mount=tostring(lp:GetAttribute('MountPetName') or '')
t.capt=tostring(lp:GetAttribute('Capturing'))
t.done=true
return H:JSONEncode(t)
