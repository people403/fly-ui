local out = {}
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" then
		local st = d:FindFirstChild("Status")
		if st then
			for _, c in ipairs(st:GetChildren()) do
				if c:IsA("TextLabel") then table.insert(out, "StatusText=" .. tostring(c.Text)) end
			end
		end
	end
end
print("PROBE10:", table.concat(out, " | "))