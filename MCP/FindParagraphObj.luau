local H=game:GetService("HttpService")
local found
for _,v in ipairs(getreg()) do if type(v)=="table" then local ok,t=pcall(function() return rawget(v,"Title") end) if ok and t=="Current Target" then found=v break end end end
if not found then return H:JSONEncode({err="no paragraph obj"}) end
local keys={}
for k,val in pairs(found) do if type(val)=="function" then keys[#keys+1]=tostring(k) end end
table.sort(keys)
return H:JSONEncode({keys=keys,desc=found.Desc,value=found.Value})