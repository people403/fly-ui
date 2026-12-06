local cands = {}
local function scan(root, tag)
	for _, d in ipairs(root:GetDescendants()) do
		local n, c = d.Name, d.ClassName
		if string.find(n, "Catch A Pet", 1, true) or string.find(n, "CatchAPet", 1, true) or string.find(n, "Catch A Pet & Ride", 1, true) or string.find(n, "Rayfield", 1, true) or string.find(n, "Gen2", 1, true) then
			table.insert(cands, tag..":"..n.."("..c..")")
		end
	end
end
scan(workspace, "WS")
scan(game:GetService("Players").LocalPlayer.PlayerGui, "GUI")
scan(game:GetService("Players").LocalPlayer, "PL")
print("PROBE7:", table.concat(cands, " | "))