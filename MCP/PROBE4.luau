local LocalPlayer = game:GetService("Players").LocalPlayer
local out = {}
for _, d in ipairs(LocalPlayer.PlayerGui:GetDescendants()) do
	local n = d.Name
	if n == "Status" or n == "Auto Steal (Teleport to target)" or n == "God Mode" or n == "Fly" or n == "Auto Move To SafeZone" then
		local ok1, t = pcall(function() return d.Text end)
		local ok2, v = pcall(function() return d.Value end)
		table.insert(out, n .. "=(" .. (ok1 and tostring(t) or "-") .. "," .. (ok2 and tostring(v) or "-") .. ")")
	end
end
print("PROBE4:", table.concat(out, " | "), "wps=", #workspace.WildPets:GetChildren(), "GodMode=", LocalPlayer:GetAttribute("GodMode"), "Training=", LocalPlayer:GetAttribute("Training"))