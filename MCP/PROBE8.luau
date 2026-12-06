local cands = {}
local function scan(root, tag)
	for _, d in ipairs(root:GetDescendants()) do
		local n = d.Name
		if string.find(n, "Catch A Pet", 1, true) or string.find(n, "CatchAPet", 1, true) or string.find(n, "Rayfield", 1, true) or string.find(n, "Gen2", 1, true) then
			table.insert(cands, tag..":"..n.."("..d.ClassName..")")
		end
	end
end
scan(game:GetService("CoreGui"), "CORE")
scan(game:GetService("Players"), "PLAYERS")
scan(game:GetService("ReplicatedStorage"), "REPL")
scan(game, "ROOT")
print("PROBE8:", table.concat(cands, " | "))