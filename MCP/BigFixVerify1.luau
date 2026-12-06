local H=game:GetService("HttpService") local g=getgenv() local out={}
local cfg=g.LoopXCode_HardenCfg out.cfg={} if type(cfg)=="table" then for _,k in ipairs({"AutoClaimIndex","AutoUpgradeTraining","AutoTreadmill","AntiBan","GodMode","Fly","JumpInfinity","AntiKnockDown","Invisible","AntiRagdoll","AutoAntiSpeed"}) do out.cfg[k]=tostring(cfg[k]) end end
out.epoch=tostring(g.LoopXCode_HardenEpoch)
local hui=pcall(function() return gethui and gethui() end) local root=select(2,pcall(function() return gethui and gethui() end))
out.ui={wind=0,float=0,floatPos=nil}
if root then for _,o in ipairs(root:GetChildren()) do if o.Name=="WindUI" then out.ui.wind=out.ui.wind+1 elseif o.Name=="LoopXCode_FloatingToggle" then out.ui.float=out.ui.float+1 local b=o:FindFirstChildOfClass("TextButton") if b then out.ui.floatPos=tostring(b.Position).."|"..tostring(b.Size) end end end end
local esp=root and root:FindFirstChild("LoopXCode_ESP_Holder")
out.esp={exists=esp~=nil,count=esp and #esp:GetChildren() or 0,billboards={}}
if esp then local n=0 for _,o in ipairs(esp:GetChildren()) do if o:IsA("BillboardGui") then n=n+1 local l=o:FindFirstChild("Label") if n<=6 then out.esp.billboards[#out.esp.billboards+1]={name=o.Name,enabled=o.Enabled,text=l and l.Text or ""} end end end out.esp.count=n end
local fs=g.LoopXCode_FinderState out.finder={limit=fs and tostring(fs.Limit) or "nil",query=fs and fs.Query or "",biome=fs and fs.Biome or ""}
local REM=game.ReplicatedStorage:FindFirstChild("Remotes") local ia=REM and REM:FindFirstChild("IndexAction") if ia then local ok,r=pcall(function() return ia:InvokeServer("get") end) if ok and r and r.state then out.index={claims=#r.state.Claims or 0,discovered=#r.state.Discovered or 0,sections=#r.state.Sections or 0} end end
local lp=game.Players.LocalPlayer out.attrs={training=tostring(lp:GetAttribute("Training")),treadmillId=tostring(lp:GetAttribute("TrainTapId")),boosted=tostring(lp:GetAttribute("OfflineBoosted"))}
return H:JSONEncode(out)