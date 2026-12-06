local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local Rem=game:GetService("ReplicatedStorage").Remotes
local PC=require(game:GetService("ReplicatedStorage").Module.PetConfig)
local function list() local ok,r=pcall(function() return Rem.PenPetAction:InvokeServer("list") end) if ok then return r end return {} end
local L=list()
local slow,slowSpeed=nil,math.huge
local function consider(p) if type(p)=="table" and p.id then local c=pcall(function() return PC.Get(p.name) end) local cfg=select(2,c) local sp=(type(cfg)=="table" and tonumber(cfg.Speed)) or 9999 if sp<slowSpeed then slowSpeed=sp slow=p end end end
for _,p in ipairs(L.pen or {}) do consider(p) end
for _,p in ipairs(L.bag or {}) do consider(p) end
local out={slowName=slow and slow.name, slowSpeed=slowSpeed}
if slow then pcall(function() Rem.PenPetAction:InvokeServer("equipmount", slow.id) end) end
task.wait(0.8)
out.afterSlow=tostring(lp:GetAttribute("MountPetName"))
local gui=nil local ok,res=pcall(function() return gethui and gethui() end) if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
local btn=nil for _,o in ipairs(gui:GetDescendants()) do if o:IsA("TextButton") and o.Parent then for _,c in ipairs(o.Parent:GetChildren()) do if c:IsA("TextLabel") and c.Text=="Auto Equip Best Speed" then btn=o end end end end
if btn then firesignal(btn.MouseButton1Click) out.fired=true end
task.wait(1.2)
out.afterBest=tostring(lp:GetAttribute("MountPetName"))
return H:JSONEncode(out)