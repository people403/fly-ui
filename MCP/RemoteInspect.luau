local H=game:GetService("HttpService") local out={}
local REM=game.ReplicatedStorage:FindFirstChild("Remotes")
out.remotes={} if REM then for _,o in ipairs(REM:GetChildren()) do if o.Name:lower():find("index") or o.Name:lower():find("claim") or o.Name:lower():find("buy") or o.Name:lower():find("shop") or o.Name:lower():find("upgrade") or o.Name:lower():find("train") then out.remotes[#out.remotes+1]=o.Name end end end
local WA=game.ReplicatedStorage:FindFirstChild("WildPets") out.wild=WA and #WA:GetChildren() or -1
local PA=game.Workspace:FindFirstChild("PetsGame") out.pg=PA and #PA:GetDescendants() or -1
return H:JSONEncode(out)