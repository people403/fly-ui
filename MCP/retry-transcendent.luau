
local H = game:GetService('HttpService')
local g = getgenv()
local lp = game.Players.LocalPlayer
local rem = game.ReplicatedStorage.Remotes
local sc = g.LoopXCode_StealCfg
for _,c in ipairs(g.LoopXCode_AllStealCfgs or {}) do c.Enabled=false c.Busy=false end
g.LoopXCode_StealOwner = nil
sc.Rarity='Transcendent'
sc.Zone='Any'
sc.CustomIncome=''
sc.ReelMode='Safe'
local hrp = lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
if not hrp then return 'no hrp' end
local t = {
  b0=tonumber(lp:GetAttribute('BagPets') or 0) or 0,
  starts=0, secured=0, carryEver=false, maxZ=-1e9, minZ=1e9,
  safeVisits=0, attemptsLog={}, lastCapt=false, samples=0
}
g.LoopXCode_RetryTest = t
t.con = rem.CatchSecured.OnClientEvent:Connect(function() t.secured += 1 end)
g.LoopXCode_ApplyAutoSteal(true)
for i=1,420 do
  if job.cancelled() then break end
  task.wait(0.1)
  t.samples += 1
  local z = hrp and math.floor(hrp.Position.Z) or 0
  local carry = tostring(lp:GetAttribute('Carrying') or '')
  local capt = lp:GetAttribute('Capturing') == true
  local bag = tonumber(lp:GetAttribute('BagPets') or 0) or 0
  if capt and not t.lastCapt then
    t.starts += 1
    if #t.attemptsLog < 30 then t.attemptsLog[#t.attemptsLog+1] = {t=math.floor(i/10), z=z, bag=bag} end
  end
  t.lastCapt = capt
  if carry ~= '' then t.carryEver = true end
  if z > t.maxZ then t.maxZ = z end
  if z < t.minZ then t.minZ = z end
  if z > -1000 then t.safeVisits += 1 end
  if i % 100 == 0 then job.progress({starts=t.starts,z=z,maxZ=t.maxZ,bag=bag}) end
end
g.LoopXCode_ApplyAutoSteal(false)
for _,c in ipairs(g.LoopXCode_AllStealCfgs or {}) do c.Enabled=false c.Busy=false end
sc.Enabled=false sc.Busy=false sc.Rarity='Any' sc.Zone='Any' sc.CustomIncome='' sc.ReelMode='Safe'
t.con:Disconnect()
t.b1=tonumber(lp:GetAttribute('BagPets') or 0) or 0
t.done=true
return H:JSONEncode(t)
