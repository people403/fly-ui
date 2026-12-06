local H=game:GetService("HttpService") local out={}
local M=game.ReplicatedStorage:WaitForChild("Module") local PC=require(M:WaitForChild("PetConfig"))
local pets=PC.Pets out.pets={kind=type(pets),count=0,samples={}}
if type(pets)=="table" then local i=0 for k,v in pairs(pets) do i=i+1 if i<=4 then out.pets.samples[#out.pets.samples+1]={k=tostring(k),type=type(v),name=(type(v)=="table" and tostring(v.Name or v.name) or ""),fields=(type(v)=="table" and table.concat((function() local a={} for kk in pairs(v) do if type(kk)=="string" then a[#a+1]=kk end end table.sort(a) return a end)(),",") or "")} end end out.pets.count=i end
local W=game.Workspace:FindFirstChild("WildPets") out.wild={exists=W~=nil,count=W and #W:GetChildren() or 0,samples={}}
if W then local i=0 for _,o in ipairs(W:GetChildren()) do i=i+1 if i<=4 then local attrs={} for k,v in pairs(o:GetAttributes()) do attrs[#attrs+1]=k.."="..tostring(v) end out.wild.samples[#out.wild.samples+1]={name=o.Name,class=o.ClassName,attrs=table.concat(attrs,",")} end end end
local REM=game.ReplicatedStorage:FindFirstChild("Remotes") out.rem={}
if REM then for _,n in ipairs({"ClaimIndex","FreeReward","OfflineBoosted","OfflineEarnings","UpgradeDummy","UpgradePen","ShopRequest","TrainTap","IndexAction"}) do local r=REM:FindFirstChild(n) if r then out.rem[n]=r.ClassName.."|"..r:GetFullName() else out.rem[n]="NIL" end end end
return H:JSONEncode(out)