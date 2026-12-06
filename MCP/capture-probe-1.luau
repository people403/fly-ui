local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ws = game:GetService("Workspace")
local p = Players.LocalPlayer
local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
local function pos(v) return {math.floor(v.X), math.floor(v.Y), math.floor(v.Z)} end
local function state()
  local g = ws:FindFirstChild("Guardians") and ws.Guardians:FindFirstChild("Guardian_Shadow Realm")
  return {carrying=p:GetAttribute("Carrying"), lassoGame=p:GetAttribute("LassoGame"), capturing=p:GetAttribute("Capturing"), stun=p:GetAttribute("GuardianStunUntil"), hrp=hrp and pos(hrp.Position) or nil, g=g and {g:GetAttribute("GState"),g:GetAttribute("GTarget"),g:GetAttribute("GPos"),g:GetAttribute("GT"),g:GetAttribute("GVel")} or nil}
end
local function wilds()
  local out = {}
  if not hrp then return out end
  for _,o in ipairs(ws:GetDescendants()) do
    local id = o:GetAttribute("WildId")
    if id then
      local pv = o:GetPivot().Position
      out[#out+1] = {id=id, model=o, d=(pv-hrp.Position).Magnitude, pos=pos(pv)}
    end
  end
  table.sort(out, function(a,b) return a.d < b.d end)
  return out
end
job.log("before "..tostring(state().hrp and table.concat(state().hrp,",")))
task.wait(0.7)
local w = wilds()[1]
if not w then job.log("no wild") return {ok=false,reason="no wild"} end
job.log("target "..tostring(w.id).." dist="..tostring(math.floor(w.d)).." pos="..table.concat(w.pos,","))
local ok,res = pcall(function() return RS.Remotes.StartCapture:InvokeServer(w.id) end)
job.log("start ok="..tostring(ok).." res="..tostring(res))
if type(res)=="table" then
  local keys={} for k,v in pairs(res) do keys[#keys+1]=tostring(k).."="..tostring(v) end table.sort(keys)
  job.log("res keys "..table.concat(keys," | "))
end
local session = ok and type(res)=="table" and (res.session or res.Session or res.id) or nil
if session then
  for i=1,8 do
    pcall(function() RS.Remotes.CapturePull:FireServer(session, i/8) end)
    task.wait(0.12)
  end
  pcall(function() RS.Remotes.CapturePull:FireServer(session,1) end)
  pcall(function() RS.Remotes.FinishCapture:FireServer(session,true,false) end)
  job.log("finish fired session="..tostring(session))
end
task.wait(4)
job.log("after "..tostring(state()))
return {ok=ok,response=res,session=session,after=state()}