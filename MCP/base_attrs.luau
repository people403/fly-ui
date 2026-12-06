
local bases = workspace.PetsGame:FindFirstChild("Bases")
for _,o in ipairs(bases:GetChildren()) do
  local a = {}
  for k,v in pairs(o:GetAttributes()) do a[#a+1] = k.."="..tostring(v) end
  print("B", o.Name, table.concat(a, " | "):sub(1,700))
end
local me = game:GetService("Players").LocalPlayer
print("ME2", me.Name, me.DisplayName)
