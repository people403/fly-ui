print("S1")
local hui = gethui()
local root
for _,d in ipairs(hui:GetDescendants()) do
  if d:IsA("ScreenGui") and d.Name == "WindUI" then root = d break end
end
print("S2", root and "found" or "none")
if root then
  local hits = 0
  for _,d in ipairs(root:GetDescendants()) do
    if d:IsA("TextLabel") then
      local t = tostring(d.Text)
      if t:find("TURKEY",1,true) or t:find("Menunggu",1,true) or (t:find("pet",1,true) and t:find("|",1,true)) then
        hits += 1
        if hits <= 10 then print("S3LBL", d.AbsoluteSize, d.Visible, (d.Parent and d.Parent.Name or "?"), t:sub(1,100):gsub("\n","/")) end
      end
    end
  end
  print("S4HITS", hits)
  for _,d in ipairs(root:GetDescendants()) do
    if d:IsA("TextButton") and tostring(d.Text) == "Finder" then print("S5TAB", d.Visible, d.AbsolutePosition, d.AbsoluteSize) end
  end
end