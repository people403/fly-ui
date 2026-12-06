local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local W=workspace.WildPets
local root=lp.Character:FindFirstChild("HumanoidRootPart")
local function isUnc(v) if v==nil then return true end if v==0 or v=="0" or v=="" then return true end return false end
local best,bd=nil,math.huge
for _,m in ipairs(W:GetChildren()) do
  local wid=m:GetAttribute("WildId") local p=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
  if wid and p and isUnc(m:GetAttribute("CapturedBy")) and m:GetAttribute("Despawning")~=true then
    local d=(p.Position-root.Position).Magnitude
    if d<bd then bd=d best=p.Position end
  end
end
local out={startDist=math.floor(bd),start=tostring(root.Position)}
if best then
  local steps=0
  while steps<220 do
    local cur=root.Position
    local d=Vector3.new(best.X-cur.X,0,best.Z-cur.Z)
    if d.Magnitude<=14 then break end
    root.CFrame=CFrame.new(cur+d.Unit*1.6)
    steps+=1 task.wait(0.03)
  end
end
out.steps=steps
out.after=tostring(root.Position)
return H:JSONEncode(out)