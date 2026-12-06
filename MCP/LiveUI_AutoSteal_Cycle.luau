local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local Rem=game:GetService("ReplicatedStorage").Remotes
local function bag() local ok,r=pcall(function() return Rem.PenPetAction:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local gui=nil local ok,res=pcall(function() return gethui and gethui() end) if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
local lbl=nil if gui then for _,o in ipairs(gui:GetDescendants()) do if o:IsA("TextLabel") and (string.find(o.Text," kg ",1,true) or o.Text=="Target: none") then lbl=o break end end end
local out={samples={}}
out.bagStart=bag()
for i=1,30 do
  local r=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
  local s={t=i,info=lbl and lbl.Text or "?",cap=tostring(lp:GetAttribute("Capturing")),carry=tostring(lp:GetAttribute("Carrying")),bag=bag(),z=r and math.floor(r.Position.Z) or -1}
  out.samples[#out.samples+1]=s
  if s.bag>out.bagStart then out.caughtAt=i break end
  task.wait(1.0)
end
out.bagEnd=bag()
return H:JSONEncode(out)