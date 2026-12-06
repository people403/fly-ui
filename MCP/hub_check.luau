
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
for _,o in ipairs(pg:GetChildren()) do
  if o.Name:find("LXC",1,true) or o.Name:lower():find("wind",1,true) then
    print("HUBGUI", o.Name, o.ClassName, "enabled", tostring(o.Enabled))
  end
end
local ok, src = pcall(function() return game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua", true) end)
print("http", ok, type(src), ok and #src or tostring(src):sub(1,100))
