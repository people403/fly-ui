
local cs = game:GetService("CollectionService")
local ws = workspace
local names = {}
for _,o in ipairs(ws:GetChildren()) do names[#names+1] = o.Name..":"..o.ClassName end
print("WS", table.concat(names, ", "):sub(1,1500))
local tags = {}
for _,t in ipairs(cs:GetTags(ws)) do tags[#tags+1] = t end
-- list all tags in game by scanning tagged instances is expensive; instead check common
for _, tag in ipairs({"Guardian","Guardians","Boss","Enemy","Guard"}) do
  local list = cs:GetTagged(tag)
  print("TAG", tag, #list)
  for i=1, math.min(#list,8) do
    local m = list[i]
    local attrs = {}
    for k,v in pairs(m:GetAttributes()) do attrs[#attrs+1] = k.."="..tostring(v) end
    print("  ", m:GetFullName(), "class", m.ClassName, "attrs", table.concat(attrs,","):sub(1,300))
  end
end
local cam = ws:FindFirstChild("Camera")
print("CameraFolder", cam and "yes" or "no")
if cam then
  for _,o in ipairs(cam:GetChildren()) do print(" camchild", o.Name, o.ClassName) end
end
-- scan models with Humanoid named guardian-like
local count=0
for _,m in ipairs(ws:GetDescendants()) do
  if m:IsA("Model") then
    local nm = m.Name:lower()
    if nm:find("guard",1,true) or nm:find("boss",1,true) or nm:find("poseidon",1,true) then
      count+=1
      if count<=15 then
        local hum = m:FindFirstChildOfClass("Humanoid")
        print("MODEL", m:GetFullName(), "hum", hum and "yes" or "no", "attrs", (function() local a={} for k,v in pairs(m:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end return table.concat(a,",") end)():sub(1,250))
      end
    end
  end
end
print("guardmodels", count)
