local H=game:GetService("HttpService") local g=getgenv() local e=g.LoopXCode_ESPConfig local out={}
if type(e)=="table" then for _,k in ipairs({"Enabled","MaxDistance","ESPPlayers","ESPGuards","ESPPets","ShowInfo"}) do out[k]=tostring(e[k]) end end
local root=select(2,pcall(function() return gethui and gethui() end)) local sg=root and root:FindFirstChild("WindUI") local wind=0 rarity=0
if sg then for _,o in ipairs(sg:GetDescendants()) do if o:IsA("TextLabel") or o:IsA("TextButton") then local t=tostring(o.Text or "") if t:find("Rarity:",1,true) then rarity=rarity+1 end end end end out.rarityLabels=rarity
return H:JSONEncode(out)