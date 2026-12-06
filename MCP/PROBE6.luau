local PlayerGui = game:GetService("Players").LocalPlayer.PlayerGui
local hits = {}
for _, sg in ipairs(PlayerGui:GetDescendants()) do
	if sg:IsA("ScreenGui") and string.find(sg.Name, "Catch A Pet", 1, true) then
		table.insert(hits, sg.Name)
	end
end
local win = PlayerGui:FindFirstChild("Catch A Pet & Ride it! Helper")
print("PROBE6:", table.concat(hits, "|"), "WIN=", tostring(win and win.Name))