local PlayerGui = game:GetService("Players").LocalPlayer.PlayerGui
local sgs, hits = {}, {}
for _, sg in ipairs(PlayerGui:GetDescendants()) do
	if sg:IsA("ScreenGui") then
		if string.find(sg.Name, "Catch A Pet", 1, true) then table.insert(hits, "WIN:"..sg.Name..":"..#sg:GetChildren()) end
		table.insert(sgs, sg.Name.." ("..#sg:GetChildren().." kids)")
	end
end
print("PROBE5a:", table.concat(sgs, " | "))
print("PROBE5b:", table.concat(hits, " | "))