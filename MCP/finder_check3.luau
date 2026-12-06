
task.wait(4)
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
local n = 0
local guis = {}
for _, gui in ipairs(pg:GetChildren()) do
  if gui:IsA("ScreenGui") then guis[#guis+1] = gui.Name end
end
print("GUIS", table.concat(guis, ", "):sub(1,1200))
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
