local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage")
local PC=require(RF:WaitForChild("Module"):WaitForChild("PetConfig"))
local CC=require(RF:WaitForChild("Module"):WaitForChild("CaptureConfig"))
local WF=workspace:WaitForChild("WildPets")
local RAR={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Primordial","Ethereal","Transcendent","Celestial","Divine","Astral","Infinite","Omega","Eternal","Godly","Secret","Exclusive"}
local rank={} for i,n in ipairs(RAR) do rank[n]=i end
local function rr(n) return rank[n] or 0 end
local function pcfg(n) local ok,c=pcall(function() return PC.Get(n) end) if ok and type(c)=="table" then return c end end
local function pinc(c) if not c then return 0 end local ok,v=pcall(function() return CC.GetPetIncome(c) end) if ok and type(v)=="number" then return v end return tonumber(c.Income) or 0 end
local function parse(t) local raw=tostring(t or ""):lower():gsub("[%s,_]+","") if raw=="" or raw=="any" or raw=="all" then return 0 end local num,suf=raw:match("^(%d+%.?%d*)([kmbtq]?)$") if not num then return 0 end local m=({k=1e3,m=1e6,b=1e9,t=1e12,q=1e15})[suf] or 1 return tonumber(num)*m end
local function unc(v) return v==nil or v==0 or v=="0" or v=="" end
local out={}
local function test(label, inc, rar)
 local mn=parse(inc) local picked=nil local best=-1 local tested=0 passed=0 local capvals={}
 for _,mo in ipairs(WF:GetChildren()) do
  local wid=mo:GetAttribute("WildId") local part=mo:FindFirstChild("RootPart") or mo:FindFirstChildWhichIsA("BasePart",true)
  local cv=mo:GetAttribute("CapturedBy") capvals[tostring(cv)]=(capvals[tostring(cv)] or 0)+1
  if wid and part and unc(cv) and mo:GetAttribute("Despawning")~=true then
   local name=tostring(mo:GetAttribute("PetName") or mo.Name) local c=pcfg(name)
   local tier=c and tostring(PC.GetTier(c) or c.Tier or "Common") or "Common"
   local rarity=tostring(mo:GetAttribute("Rarity") or (c and c.Rarity) or "Common")
   local income=pinc(c)
   local okF=true if mn>0 and income<mn then okF=false end if rar~="Any" and rr(rarity)<rr(rar) and rr(tier)<rr(rar) then okF=false end
   tested=tested+1 if okF then passed=passed+1 if income>best then best=income picked=name.."/"..tier.."/"..rarity.."/"..income end end
  end
 end
 out[label]={min=mn,tested=tested,passed=passed,picked=picked,capvals=capvals}
end
test("current", S.CustomIncome, S.Rarity)
test("50t_Any", "50t", "Any")
test("5k_Any", "5k", "Any")
return H:JSONEncode(out)