print("K1")
local hui=gethui()
for _,d in ipairs(hui:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text):find("Crab",1,true) then
    print("K2COL", d.TextColor3, d.TextTransparency, d.Font, d.TextSize, d.BackgroundTransparency, d.AbsoluteSize, d.Parent and d.Parent.Name)
    local par = d.Parent
    for _,x in ipairs(par:GetChildren()) do
      if x:IsA("TextLabel") then print("K3TITLE", x.Name, tostring(x.Text):sub(1,30), x.TextColor3, x.TextTransparency, x.TextSize) end
    end
    break
  end
end