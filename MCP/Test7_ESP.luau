local H=game:GetService("HttpService")
local out={}
local holder=nil
for _,o in ipairs(gethui():GetDescendants()) do if o.Name=="LoopXCode_ESP_Holder" then holder=o break end end
if holder then out.holder=true out.billboards=#holder:GetChildren() else out.holder=false end
out.pets=workspace:FindFirstChild("WildPets") and #workspace.WildPets:GetChildren() or -1
return H:JSONEncode(out)