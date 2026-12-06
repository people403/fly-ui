local LocalPlayer = game:GetService("Players").LocalPlayer
local count = 0
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" then count = count + 1 end
end
local godBtn
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "God Mode" then godBtn = d end
end
local clicked = false
if godBtn then
	local ok = pcall(function() godBtn:Activated() clicked = true end)
end
local hr0 = LocalPlayer.Character and LocalPlayer.Character.HumanoidRootPart
local p1 = hr0 and hr0.Position or nil
task.wait(3)
local hr2 = LocalPlayer.Character and LocalPlayer.Character.HumanoidRootPart
local p2 = hr2 and hr2.Position or nil
local delta = p1 and p2 and (p2 - p1).Magnitude or -1
print("PROBE_FINAL count=" .. count .. " godClick=" .. tostring(clicked) .. " godAttr=" .. tostring(LocalPlayer:GetAttribute("GodMode")) .. " p1=" .. tostring(p1) .. " p2=" .. tostring(p2) .. " delta=" .. delta)