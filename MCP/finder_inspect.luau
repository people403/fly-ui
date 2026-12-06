
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
local found = 0
for _, o in ipairs(pg:GetDescendants()) do
  if o:IsA("TextLabel") or o:IsA("TextBox") then
    local t = tostring(o.Text or "")
    if t:find("LIVE", 1, true) or t:find("Loading data", 1, true) or t:find("Chick", 1, true) or t:find("Live Turkey", 1, true) or t:find("TURKEYS", 1, true) then
      found += 1
      print("MATCH", o:GetFullName(), "visible=", tostring(o.Visible), "size=", tostring(o.AbsoluteSize), "text=", t:sub(1, 200))
    end
  end
end
print("matches", found)
local screen = nil
for _,o in ipairs(pg:GetChildren()) do if o:IsA("ScreenGui") then print("ScreenGui:", o.Name, "Enabled", o.Enabled) end end
