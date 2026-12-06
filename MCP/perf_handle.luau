print("BH1")
local h = getgenv().LoopXCode_UIHandles["Boost Performance"]
local keys = {}
for k,v in pairs(h) do if type(v)=="function" then keys[#keys+1]=k end end
table.sort(keys)
print("BH2KEYS", table.concat(keys, ", "):sub(1,600))
print("BH3META", h.__type, h.Value)