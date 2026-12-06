
local bases = workspace.PetsGame:FindFirstChild("Bases")
if bases then
  for _,o in ipairs(bases:GetChildren()) do
    print("BASE", o.Name, o.ClassName, "attrs", (function() local a={} for k,v in pairs(o:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end return table.concat(a,",") end)():sub(1,200))
  end
end
local me = game:GetService("Players").LocalPlayer
print("ME", me.Name, me.UserId)
