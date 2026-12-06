
task.wait(8)
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
local n = 0
for _, gui in ipairs(pg:GetChildren()) do
  if gui:IsA("ScreenGui") then
    local name = gui.Name
    if name:lower():find("wind") or name:lower():find("lxc") or name:lower():find("hub") or gui:FindFirstChild("Background", true) then
      print("GUI", name, "enabled", gui.Enabled)
    end
  end
end
for _, o in ipairs(pg:GetDescendants()) do
  if o:IsA("TextLabel") then
    local t = tostring(o.Text or "")
    if t:find("LIVE TURKEYS",1,true) or t:find("Loading data",1,true) or t:find("Live Turkey",1,true) then
      n += 1
      print("FOUND", o:GetFullName(), "vis", tostring(o.Visible), "abs", tostring(o.AbsoluteSize), "txt", t:sub(1,300))
    end
  end
end
print("finderlabels", n)
