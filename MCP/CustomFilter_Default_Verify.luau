local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local gui=nil local ok,res=pcall(function() return gethui and gethui() end) if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
local out={}
local s=nil
for _,o in ipairs(gui:GetDescendants()) do if o:IsA("TextButton") and o.Parent then for _,c in ipairs(o.Parent:GetChildren()) do if c:IsA("TextLabel") and c.Text=="Auto Steal" then s=o end end end end
local conns=s and getconnections(s.MouseButton1Click)
local fn=conns and conns[1] and (conns[1].Function or conns[1].fn)
local setState=fn and (debug.getupvalues(fn) or {})
local sb=nil for _,u in ipairs(setState or {}) do if type(u)=="function" then sb=u break end end
local cb=sb and (debug.getupvalues(sb) or {})
local cf=nil for _,u in ipairs(cb or {}) do if type(u)=="function" then cf=u end end
local cfg=nil if cf then for _,u in ipairs(debug.getupvalues(cf) or {}) do if type(u)=="table" and u.FilterMode~=nil then cfg=u end end end
if cfg then out.cfg={Enabled=tostring(cfg.Enabled),FilterMode=tostring(cfg.FilterMode),CustomPet=tostring(cfg.CustomPet),Rarity=tostring(cfg.Rarity),MinWeight=tostring(cfg.MinWeight),ReelMode=tostring(cfg.ReelMode),Priority=tostring(cfg.Priority)} end
local W=workspace.WildPets
local matches=0
if cfg then local q=string.lower(tostring(cfg.CustomPet)) for _,m in ipairs(W:GetChildren()) do local n=string.lower(tostring(m:GetAttribute("PetName") or m.Name)) if string.find(n,q,1,true) then matches+=1 end end end
out.bunnyWildMatches=matches
return H:JSONEncode(out)