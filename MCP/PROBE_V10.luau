local LocalPlayer = game:GetService("Players").LocalPlayer
local count = 0
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" then count = count + 1 end
end
local hr0 = LocalPlayer.Character and LocalPlayer.Character.HumanoidRootPart
local p1 = hr0 and hr0.Position or nil
-- click Quick TTP button
local ttp
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Quick TTP (Teleport to target pet)" then ttp = d end
end
local clicked = false
if ttp then local ok = pcall(function() ttp:Activated() clicked = true end) end
task.wait(3)
local hr1 = LocalPlayer.Character and LocalPlayer.Character.HumanoidRootPart
local p2 = hr1 and hr1.Position or nil
local delta = p1 and p2 and (p2 - p1).Magnitude or -1
print("PROBE_V10 wins=" .. count .. " ttpClick=" .. tostring(clicked) .. " delta=" .. delta .. " Training=" .. tostring(LocalPlayer:GetAttribute("Training")) .. " Step=" .. tostring(LocalPlayer:GetAttribute("TutorialStep")) .. " GodMode=" .. tostring(LocalPlayer:GetAttribute("GodMode")))