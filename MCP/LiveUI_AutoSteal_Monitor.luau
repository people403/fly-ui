local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local Rem=game:GetService("ReplicatedStorage").Remotes
local function bag() local ok,r=pcall(function() return Rem.PenPetAction:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local function targetText()
  local gui=nil local ok,res=pcall(function() return gethui and gethui() end) if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
  if not gui then return "?" end
  for _,o in ipairs(gui:GetDescendants()) do if o:IsA("TextLabel") and string.find(o.Text,"Target:",1,true) then return o.Text end end
  return "?"
end
local out={samples={}}
out.bagStart=bag()
for i=1,14 do
  out.samples[#out.samples+1]={t=i, target=targetText(), cap=tostring(lp:GetAttribute("Capturing")), carry=tostring(lp:GetAttribute("Carrying")), bag=bag()}
  task.wait(1.0)
end
out.bagEnd=bag()
return H:JSONEncode(out)