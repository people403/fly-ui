local H=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local PC=require(RS.Module.PetConfig)
local CC=require(RS.Module.CaptureConfig)
local W=workspace.WildPets
local function isUncaptured(v) if v==nil then return true end if v==0 or v=="0" or v=="" then return true end return false end
local function getCfg(n) local ok,c=pcall(function() return PC.Get(n) end) if ok and type(c)=="table" then return c end end
local function income(c) if not c then return 0 end local ok,v=pcall(function() return CC.GetPetIncome(c) end) if ok and type(v)=="number" then return v end return 0 end
local function root(m) return m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true) end
local best,bs=nil,-math.huge local pass=0
local rootP=game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position
for _,m in ipairs(W:GetChildren()) do
  local wid=m:GetAttribute("WildId") local part=root(m)
  local cap=m:GetAttribute("CapturedBy") local desp=m:GetAttribute("Despawning")
  if wid and part and isUncaptured(cap) and desp~=true then
    pass+=1
    local name=tostring(m:GetAttribute("PetName") or m.Name) local c=getCfg(name)
    local info={id=wid,name=name,pos=part.Position,income=income(c)}
    local score=-info.pos:Distance(rootP)
    if score>bs then bs=score best=info end
  end
end
return H:JSONEncode({pass=pass,bestName=best and best.name,bestIncome=best and best.income,bestDist=best and math.floor(-bs)})