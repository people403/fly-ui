
local RS = game:GetService("ReplicatedStorage")
local PC = require(RS:WaitForChild("Module"):WaitForChild("PetConfig"))
local counts = {}
for _,p in ipairs(PC.Pets) do counts[p.Biome] = (counts[p.Biome] or 0) + 1 end
local s = {}
for k,v in pairs(counts) do s[#s+1] = tostring(k)..":"..v end
table.sort(s)
print("BIOMES", table.concat(s, ", "))
local ev = {}
for _,p in ipairs(PC.EVENT_PETS) do ev[#ev+1] = tostring(p.Name).."|"..tostring(p.Display).."|"..tostring(p.Biome).."|"..tostring(p.Rarity) end
print("EVENTS", table.concat(ev, " ; "))
