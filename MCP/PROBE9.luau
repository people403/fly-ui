local frames = {}
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" then table.insert(frames, d) end
end
local out = {}
for _, w in ipairs(frames) do
	for _, d in ipairs(w:GetDescendants()) do
		if d.Name == "Status" or d.Name == "Auto Steal (Teleport to target)" or d.Name == "God Mode" or d.Name == "Fly" or d.Name == "Teleport To Target" or d.Name == "Auto Move To SafeZone" then
			local ok, t = pcall(function() return d.Text end)
			local okv, v = pcall(function() return d.Value end)
			table.insert(out, d.Name .. "[" .. d.ClassName .. "] text=" .. (ok and tostring(t) or "-") .. " value=" .. (okv and tostring(v) or "-"))
		end
	end
end
print("PROBE9 count=" .. #frames .. " " .. table.concat(out, " | "))