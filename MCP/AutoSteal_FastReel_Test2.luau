local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local lp=Players.LocalPlayer
local Rem=game:GetService("ReplicatedStorage").Remotes
local char=lp.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local hum=char and char:FindFirstChildOfClass("Humanoid")
local out={}
local function bagCount()
  local ok,res=pcall(function() return Rem.PenPetAction:InvokeServer("list") end)
  if ok and type(res)=="table" then return #(res.bag or {}) end
  return -1
end
out.bagBefore=bagCount()
local function ensureLasso()
  if char:FindFirstChild("Lasso") then return true end
  local b=lp.Backpack:FindFirstChild("Lasso")
  if b then pcall(function() hum:EquipTool(b) end) end
  for i=1,15 do if char:FindFirstChild("Lasso") then return true end task.wait(0.1) end
  return char:FindFirstChild("Lasso")~=nil
end
out.lasso=ensureLasso()
local w=workspace:FindFirstChild("WildPets")
local function nearest()
  local t,b=nil,math.huge
  for _,m in ipairs(w:GetChildren()) do
    local wid=m:GetAttribute("WildId")
    local p=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
    if wid and p then local d=(p.Position-root.Position).Magnitude; if d<b then b=d; t={wid=wid,pos=p.Position,name=m.Name} end end
  end
  return t
end
local p=root.Position; local g=0
while p.Z > -8 and g<700 do p=Vector3.new(p.X,root.Position.Y,p.Z-2); root.CFrame=CFrame.new(p); g+=1; task.wait(0.03) end
local t=nearest(); local steps=0
while t and (t.pos-root.Position).Magnitude > 8 and steps<900 do
  local cur=root.Position; local dir=Vector3.new(t.pos.X,cur.Y,t.pos.Z)-cur
  root.CFrame=CFrame.new(cur+dir.Unit*1.2); steps+=1; task.wait(0.03); t=nearest()
end
out.target=t and t.name; out.dist=t and math.floor((t.pos-root.Position).Magnitude) or -1
if not t then return HttpService:JSONEncode(out) end
local ok,res=pcall(function() return Rem.StartCapture:InvokeServer(t.wid) end)
if not (ok and type(res)=="table" and res.session) then
  if type(res)=="table" then local kv={} for k,v in pairs(res) do kv[tostring(k)]=tostring(v) end out.fail=kv else out.fail=tostring(res) end
  return HttpService:JSONEncode(out)
end
local s=res.session; out.session=s
local t0=os.clock(); local prog=0.2; local last=0
while os.clock()-t0 < 2.0 do
  local tt=nearest()
  if tt then
    local cur=root.Position; local dir=Vector3.new(tt.pos.X,cur.Y,tt.pos.Z)-cur
    if dir.Magnitude > 4 then root.CFrame=CFrame.new(cur+dir.Unit*1.2) end
  end
  prog=math.min(1,prog+0.05)
  if os.clock()-last>=0.02 then last=os.clock(); pcall(function() Rem.CapturePull:FireServer(s,prog) end) end
  task.wait(0.02)
end
out.prog=prog
pcall(function() Rem.CapturePull:FireServer(s,1) end)
task.wait(0.03)
pcall(function() Rem.FinishCapture:FireServer(s,true,false) end)
task.wait(0.5)
out.carrying=tostring(lp:GetAttribute("Carrying"))
local p3=root.Position; local g3=0
while p3.Z < 32 and g3<800 do p3=Vector3.new(p3.X,root.Position.Y,p3.Z+2); root.CFrame=CFrame.new(p3); g3+=1; task.wait(0.03) end
for i=1,25 do task.wait(0.1) end
out.carryingAfter=tostring(lp:GetAttribute("Carrying"))
out.bagAfter=bagCount()
return HttpService:JSONEncode(out)