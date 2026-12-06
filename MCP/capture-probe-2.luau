local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ws = game:GetService("Workspace")
local p = Players.LocalPlayer
local char = p.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local function pos(v) return {math.floor(v.X), math.floor(v.Y), math.floor(v.Z)} end
if not hrp then job.log("no hrp") return {ok=false} end
local out={}
for _,o in ipairs(ws:GetDescendants()) do
  local id=o:GetAttribute("WildId")
  if id then local pv=o:GetPivot().Position out[#out+1]={id=id,model=o,d=(pv-hrp.Position).Magnitude,pos=pv} end
end
table.sort(out,function(a,b) return a.d<b.d end)
local w=out[1]
if not w then job.log("no wild") return {ok=false} end
job.log("target="..tostring(w.id).." dist="..tostring(math.floor(w.d)).." pos="..table.concat(pos(w.pos),","))
local beforeState = {stun=p:GetAttribute("GuardianStunUntil"),carrying=p:GetAttribute("Carrying"),lassoGame=p:GetAttribute("LassoGame")}
job.log("before stun="..tostring(beforeState.stun).." carrying="..tostring(beforeState.carrying))
pcall(function() hrp.CFrame=CFrame.new(w.pos + Vector3.new(4,2,4)) end)
task.wait(0.8)
pcall(function() p:SetAttribute("LassoTarget",w.pos+Vector3.new(0,2,0)) end)
local ok,res=pcall(function() return RS.Remotes.StartCapture:InvokeServer(w.id) end)
job.log("start ok="..tostring(ok).." res="..tostring(res))
if type(res)=="table" then local ks={} for k,v in pairs(res) do ks[#ks+1]=tostring(k).."="..tostring(v) end table.sort(ks) job.log("keys "..table.concat(ks," | ")) end
local session = ok and type(res)=="table" and (res.session or res.Session or res.id) or nil
if session then
  for i=1,8 do pcall(function() RS.Remotes.CapturePull:FireServer(session,i/8) end) task.wait(0.12) end
  pcall(function() RS.Remotes.CapturePull:FireServer(session,1) end)
  pcall(function() RS.Remotes.FinishCapture:FireServer(session,true,false) end)
  job.log("finish session="..tostring(session))
end
task.wait(5)
local g=ws:FindFirstChild("Guardians") and ws.Guardians:FindFirstChild("Guardian_Shadow Realm")
job.log("after carrying="..tostring(p:GetAttribute("Carrying")).." lassoGame="..tostring(p:GetAttribute("LassoGame")).." capturing="..tostring(p:GetAttribute("Capturing")).." stun="..tostring(p:GetAttribute("GuardianStunUntil")))
job.log("guardian="..tostring(g and g:GetAttribute("GState")).." target="..tostring(g and g:GetAttribute("GTarget")).." pos="..tostring(g and tostring(g:GetAttribute("GPos"))))
return {ok=ok,response=res,session=session,target=tostring(w.id)}