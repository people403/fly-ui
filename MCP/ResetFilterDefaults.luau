local w=getgenv().LoopXCode_WindUIWindow
local function elem(title) for _,t in pairs(w.TabModule and w.TabModule.Tabs or {}) do for _,e in ipairs(t.Elements or {}) do if e.Title==title then return e end end end end
local a=elem("Steal Rarity") if a then pcall(function() a:Select("Secret") end) end
local b=elem("Steal Min Weight") if b then pcall(function() b:Set("1") end) end
return "reset"