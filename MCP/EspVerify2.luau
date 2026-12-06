local H=game:GetService("HttpService") local g=getgenv() local out={}
local root=select(2,pcall(function() return gethui and gethui() end)) local esp=root and root:FindFirstChild("LoopXCode_ESP_Holder")
out.esp={count=0,players=0,pets=0,enabledPlayers=0,enabledPets=0,samples={}}
if esp then for _,o in ipairs(esp:GetChildren()) do if o:IsA("BillboardGui") then out.esp.count=out.esp.count+1 local l=o:FindFirstChild("Label") local t=l and l.Text or "" if t:find("@",1,true) then out.esp.players=out.esp.players+1 if o.Enabled then out.esp.enabledPlayers=out.esp.enabledPlayers+1 end elseif t:find("PET",1,true) then out.esp.pets=out.esp.pets+1 if o.Enabled then out.esp.enabledPets=out.esp.enabledPets+1 end if #out.esp.samples<8 then out.esp.samples[#out.esp.samples+1]={t=t,en=o.Enabled} end end end end end
local W=game.Workspace:FindFirstChild("WildPets") out.wildCount=W and #W:GetChildren() or 0
return H:JSONEncode(out)