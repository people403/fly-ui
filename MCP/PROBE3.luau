local LocalPlayer = game:GetService("Players").LocalPlayer
local out = {}
for _, d in ipairs(LocalPlayer.PlayerGui:GetDescendants()) do
	if d.Name == "Status" then table.insert(out, "Status="..tostring(d.Text)) end
	if d.Name == "Auto Steal (Teleport to target)" then table.insert(out, "StealToggle="..tostring(d.Value)) end
	if d.Name == "Fly" then table.insert(out, "FlyToggle="..tostring(d.Value)) end
end
print("PROBE3:", table.concat(out, " | "))