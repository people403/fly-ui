local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local lp=Players.LocalPlayer
local Rem=game:GetService("ReplicatedStorage").Remotes
local char=lp.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local hum=char and char:FindFirstChildOfClass("Humanoid")
local out={}
local function bagInfo()
  local ok,res=pcall(function() return Rem.PenPetAction:InvokeServer("list") end)
  if ok and type(res)=="table" then
    local names={} for _,p in ipairs(res.bag or {}) do names[#names+1]=tostring(p.display) end
    return {count=res.count, bag=#(res.bag or {}), pen=#(res.pen or {}), bagNames=names}
  end
  return {err=tostring(res)}
end
out.before=bagInfo()
job.progress("before:"..HttpService:JSONEncode(out.before))

local lasso=char:FindFirstChild("Lasso")
if not lasso then
  local b=lp.Backpack:FindFirstChild("Lasso")
  if b then pcall(function() hum:EquipTool(b) end) end
end
out.lasso=char:FindFirstChild("Lasso")~=nil
out.mount=tostring(lp:GetAttribute("Mount"))

local w=workspace:FindFirstChild("WildPets")
local function nearest()
  local t,b=nil,math.huge
  for _,m in ipairs(w:GetChildren()) do
    local wid=m:GetAttribute("WildId")
    local p=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
    if wid and p then local d=(p.Position-root.Position).Magnitude; if d<b then b=d; t={m=m,wid=wid,pos=p.Position,name=m.Name} end end
  end
  return t
end

local p=root.Position; local g=0
while p.Z > -8 and g<600 do p=Vector3.new(p.X,root.Position.Y,p.Z-2); root.CFrame=CFrame.new(p); g+=1; task.wait(0.03) end
out.leaveSteps=g; out.outsidePos=tostring(root.Position)
job.progress("outside:"..out.outsidePos)

local t=nearest()
out.target=t and t.name
if not t then job.progress("nopet"); return HttpService:JSONEncode(out) end
local ok,res=pcall(function() return Rem.StartCapture:InvokeServer(t.wid) end)
if not (ok and type(res)=="table" and res.session) then out.fail=tostring(res); job.progress("startfail"); return HttpService:JSONEncode(out) end
local s=res.session; local wid=t.wid
out.session=s; out.tier=res.tier
job.progress("started:"..tostring(t.name).." "..s)

local function findWild()
  for _,m in ipairs(w:GetChildren()) do if m:GetAttribute("WildId")==wid then
    local p2=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
    return m,p2
  end end
  return nil,nil
end

local t0=os.clock(); local prog=0.2; local last=0
while os.clock()-t0 < 24 do
  if job.cancelled() then break end
  local m,p2=findWild()
  if p2 then
    local cur=root.Position
    local dir=Vector3.new(p2.Position.X,cur.Y,p2.Position.Z)-cur
    if dir.Magnitude > 4 then root.CFrame=CFrame.new(cur+dir.Unit*1.2) end
  end
  prog=math.min(1,prog+0.024)
  if os.clock()-last>=0.1 then last=os.clock(); pcall(function() Rem.CapturePull:FireServer(s,prog) end) end
  task.wait(0.05)
end
out.prog=prog
job.progress("reeled:"..tostring(prog))
pcall(function() Rem.CapturePull:FireServer(s,1) end)
task.wait(0.05)
pcall(function() Rem.FinishCapture:FireServer(s,true,false) end)
task.wait(0.4)
out.carrying=tostring(lp:GetAttribute("Carrying"))
job.progress("carrying:"..out.carrying)

local p3=root.Position; local g3=0
while p3.Z < 32 and g3 < 600 do
  if job.cancelled() then break end
  p3=Vector3.new(p3.X,root.Position.Y,p3.Z+2)
  root.CFrame=CFrame.new(p3)
  g3+=1
  task.wait(0.03)
end
out.runSteps=g3; out.zonePos=tostring(root.Position)
job.progress("zone:"..out.zonePos.." carry="..tostring(lp:GetAttribute("Carrying")))
for i=1,30 do task.wait(0.1) end
out.carryingAfter=tostring(lp:GetAttribute("Carrying"))
out.after=bagInfo()
job.progress("after:"..HttpService:JSONEncode(out.after))
return HttpService:JSONEncode(out)