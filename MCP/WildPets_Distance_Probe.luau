local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local W=workspace.WildPets
local root=lp.Character:FindFirstChild("HumanoidRootPart")
local function isUnc(v) if v==nil then return true end if v==0 or v=="0" or v=="" then return true end return false end
local out={near={},far={},count=0}
local list={}
for _,m in ipairs(W:GetChildren()) do
  local wid=m:GetAttribute("WildId") local p=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
  if wid and p and isUnc(m:GetAttribute("CapturedBy")) and m:GetAttribute("Despawning")~=true then
    out.count+=1
    local d=(p.Position-root.Position).Magnitude
    list[#list+1]={name=tostring(m:GetAttribute("PetName") or m.Name),dist=math.floor(d),z=math.floor(p.Position.Z),x=math.floor(p.Position.X)}
  end
end
table.sort(list,function(a,b) return a.dist<b.dist end)
for i=1,math.min(8,#list) do out.near[#out.near+1]=list[i] end
out.playerZ=math.floor(root.Position.Z)
return H:JSONEncode(out)