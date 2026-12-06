local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_WindUIWindow
local function elem(title) for _,t in pairs(w.TabModule and w.TabModule.Tabs or {}) do for _,e in ipairs(t.Elements or {}) do if e.Title==title then return e end end end end
local out={}
for _,spec in ipairs{{"Steal Rarity","Rare"},{"Steal Priority","Rare First"},{"Steal Reel","Fast"}} do
 local e=elem(spec[1]) if e then local ok=pcall(function() e:Select(spec[2]) end) out[spec[1]]={ok=ok,value=tostring(e.Value)} else out[spec[1]]={err="missing"} end
end
for _,spec in ipairs{{"Steal Min Weight","5"},{"Steal Custom Name","Bunny"}} do
 local e=elem(spec[1]) if e then local ok=pcall(function() e:Set(spec[2]) end) out[spec[1]]={ok=ok,value=tostring(e.Value)} else out[spec[1]]={err="missing"} end
end
return H:JSONEncode(out)