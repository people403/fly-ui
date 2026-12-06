print("P1")
local lp = game:GetService("Players").LocalPlayer
print("P2ME", lp.Name, lp.UserId)
local bases = workspace:FindFirstChild("PetsGame") and workspace.PetsGame:FindFirstChild("Bases")
if bases then
  for _,b in ipairs(bases:GetChildren()) do
    print("P3BASE", b.Name, "owner", tostring(b:GetAttribute("Owner")), "mine", tostring(b:GetAttribute("Owner") == lp.UserId))
  end
end
print("P4PENLEAVING", workspace:FindFirstChild("PenLeaving") and #workspace.PenLeaving:GetChildren() or -1)