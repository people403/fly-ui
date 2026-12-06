
local ws = workspace
local function scan(root, tag)
  local n = 0
  for _,o in ipairs(root:GetChildren()) do
    local nm = o.Name:lower()
    if nm:find("pen",1,true) or nm:find("plot",1,true) or nm:find("kandang",1,true) or nm:find("base",1,true) or nm:find("house",1,true) then
      n += 1
      if n <= 25 then print("PENNAME", tag, o:GetFullName(), o.ClassName) end
    end
  end
  print("PENCOUNT", tag, n)
end
scan(ws, "ws")
local pg = ws:FindFirstChild("PetsGame")
if pg then scan(pg, "petsgame") for _,o in ipairs(pg:GetChildren()) do print("PGCHILD", o.Name, o.ClassName) end end
local player = game:GetService("Players").LocalPlayer
print("PLOTATTR", player:GetAttribute("Plot"), player:GetAttribute("Pen"), player:GetAttribute("PlotId"))
