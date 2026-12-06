
local cs = game:GetService("CollectionService")
local m = cs:GetTagged("Guardian")[1]
if m then
  local types = {}
  for _,d in ipairs(m:GetDescendants()) do
    local c = d.ClassName
    types[c] = (types[c] or 0) + 1
  end
  local s = {}
  for k,v in pairs(types) do s[#s+1] = k.."="..v end
  table.sort(s)
  print("GTYPES", table.concat(s, ", "))
end
local cam = workspace:FindFirstChild("Camera")
local bsb = cam and cam:FindFirstChild("BossSleepBodies")
if bsb then
  local kids = {}
  for _,o in ipairs(bsb:GetChildren()) do kids[#kids+1] = o.Name.."("..o.ClassName..")" end
  print("BSBKIDS", table.concat(kids, ", "):sub(1,600))
  local mod = bsb:GetChildren()[1]
  if mod then
    local types = {}
    for _,d in ipairs(mod:GetDescendants()) do
      local c = d.ClassName
      types[c] = (types[c] or 0) + 1
    end
    local s = {}
    for k,v in pairs(types) do s[#s+1] = k.."="..v end
    table.sort(s)
    print("BSBTYPES", mod.Name, table.concat(s, ", "))
  end
end
