
local RS = game:GetService("ReplicatedStorage")
local ModuleFolder = RS:WaitForChild("Module")
local ok, PC = pcall(require, ModuleFolder:WaitForChild("PetConfig"))
print("PC ok:", ok, type(PC))
if type(PC) == "table" then
  local keys = {}
  for k,v in pairs(PC) do keys[#keys+1] = tostring(k)..":"..type(v) end
  table.sort(keys)
  print("PC keys:", table.concat(keys, ", "):sub(1, 900))
  if type(PC.Pets) == "table" then
    print("PC.Pets count:", #PC.Pets)
    local p = PC.Pets[1]
    if type(p) == "table" then
      local ks = {}
      for k,v in pairs(p) do ks[#ks+1] = tostring(k).."="..tostring(type(v)=="table" and "{"..tostring(v.Name or v[1] or "").."}" or tostring(v)) end
      print("Pets[1]:", table.concat(ks, ", "):sub(1,600))
    end
  end
  if type(PC.EVENT_PETS) == "table" then print("EVENT_PETS count:", #PC.EVENT_PETS) end
end
local wild = workspace:FindFirstChild("WildPets")
if wild then
  local n = 0
  for _,m in ipairs(wild:GetChildren()) do
    n += 1
    if n <= 5 then
      local attrs = {}
      for k,v in pairs(m:GetAttributes()) do attrs[#attrs+1] = tostring(k).."="..tostring(v) end
      print("wild", m.Name, table.concat(attrs, ","))
    end
  end
  print("WildPets children:", n)
else
  print("no WildPets")
end
local ok2, BC = pcall(require, ModuleFolder:WaitForChild("BiomeConfig"))
print("BC ok:", ok2, type(BC))
if type(BC) == "table" then
  local ks = {}
  for k,v in pairs(BC) do ks[#ks+1] = tostring(k)..":"..type(v) end
  print("BC keys:", table.concat(ks, ", "):sub(1,600))
end
