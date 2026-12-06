local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg local lp=game.Players.LocalPlayer
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local out={busy=tostring(S.Busy),enabled=tostring(S.Enabled),priority=tostring(S.Priority),rarity=tostring(S.Rarity),pos=root and tostring(root.Position) or "none",carrying=tostring(lp:GetAttribute("Carrying")),capturing=tostring(lp:GetAttribute("Capturing")),lasso=tostring(lp:GetAttribute("Lasso")),lassoPower=tostring(lp:GetAttribute("LassoPower")),mythicDist={}}
local RF=game:GetService("ReplicatedStorage") local PC=require(RF:WaitForChild("Module"):WaitForChild("PetConfig"))
local WF=workspace:WaitForChild("WildPets")
if root then
 for _,m in ipairs(WF:GetChildren()) do
  local wid=m:GetAttribute("WildId") local part=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
  if wid and part and m:GetAttribute("CapturedBy")=="0" then
   local name=tostring(m:GetAttribute("PetName") or m.Name) local ok,c=pcall(function() return PC.Get(name) end)
   local tier=ok and c and tostring(PC.GetTier(c) or c.Tier or "Common") or "Common"
   if tier=="Mythic" then local d=(part.Position-root.Position).Magnitude out.mythicDist[#out.mythicDist+1]={name=name,dist=math.floor(d)} end
  end
 end
 table.sort(out.mythicDist,function(a,b) return a.dist<b.dist end)
end
return H:JSONEncode(out)