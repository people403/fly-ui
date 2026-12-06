
local hui = gethui and gethui() or game:GetService("CoreGui")
local root
for _,d in ipairs(hui:GetDescendants()) do
  if d:IsA("ScreenGui") and d.Name == "WindUI" then root = d break end
end
if not root then print("NO_WINDUI") return end
local tabs = {}
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextButton") or d:IsA("TextLabel") then
    local t = tostring(d.Text)
    if t == "Finder" then print("TABBTN", d:GetFullName(), d.Visible, d.AbsoluteSize) end
  end
end
-- find labels containing "LIVE TURKEY" or "Menunggu"
local hits = 0
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") then
    local t = tostring(d.Text)
    if t:find("TURKEY",1,true) or t:find("Menunggu",1,true) or t:find("pet",1,true) and t:find("|",1,true) then
      hits += 1
      if hits <= 8 then
        print("LBL", d:GetFullName(), "vis", d.Visible, "size", d.AbsoluteSize, "pos", d.AbsolutePosition, "text", t:sub(1,120))
      end
    end
  end
end
print("HITS", hits)
local paras = 0
for _,d in ipairs(root:GetDescendants()) do
  if d:IsA("TextLabel") and tostring(d.Text) == "Pet Finder" then paras += 1 end
end
print("SECTIONS_Named_PetFinder", paras)
