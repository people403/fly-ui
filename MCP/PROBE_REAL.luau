local count = 0
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" then count = count + 1 end
end
print("PROBE_REAL windows=" .. count)