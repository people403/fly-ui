
local roots = {}
pcall(function() roots["gethui"] = gethui() end)
pcall(function() roots["CoreGui"] = game:GetService("CoreGui") end)
pcall(function() roots["PlayerGui"] = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui") end)
for tag, root in pairs(roots) do
  if root then
    for _, o in ipairs(root:GetChildren()) do
      local nm = tostring(o.Name)
      if nm:find("LXC",1,true) or nm:lower():find("wind",1,true) or o:FindFirstChild("Background", true) then
        print("ROOT", tag, "->", nm, o.ClassName, tostring(o.Enabled))
      end
    end
  end
end
local ok, hui = pcall(gethui)
print("gethui", ok, tostring(hui))
