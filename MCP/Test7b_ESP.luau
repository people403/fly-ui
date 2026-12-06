local H=game:GetService("HttpService")
local out={}
local holder=nil for _,o in ipairs(gethui():GetDescendants()) do if o.Name=="LoopXCode_ESP_Holder" then holder=o break end end
out.holder=holder~=nil out.billboards=holder and #holder:GetChildren() or 0
out.windui=0 for _,o in ipairs(gethui():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then out.windui+=1 end end
return H:JSONEncode(out)