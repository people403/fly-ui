
local hui = gethui()
local gui = hui:FindFirstChild("WindUI")
local found = 0
for _, o in ipairs(gui:GetDescendants()) do
  if o:IsA("TextLabel") then
    local t = tostring(o.Text or "")
    if t:find("LIVE",1,true) or t:find("Loading data",1,true) or t:find("Live Turkey",1,true) or t:find("TURKEYS",1,true) or t:find("Chick",1,true) then
      found += 1
      print("FND", o:GetFullName(), "vis", tostring(o.Visible), "abs", tostring(o.AbsoluteSize), "txt", t:sub(1,400))
    end
  end
end
print("fndcount", found)
local tabs = {}
for _,o in ipairs(gui:GetDescendants()) do
  if o.ClassName == "TextButton" or o.ClassName == "TextLabel" then
    local t = tostring(o.Text or "")
    if t == "Finder" or t == "Controls" or t == "Pet Finder" then tabs[#tabs+1] = o:GetFullName().." vis="..tostring(o.Visible).." abs="..tostring(o.AbsoluteSize) end
  end
end
print("tabs", table.concat(tabs, " || "):sub(1,1200))
