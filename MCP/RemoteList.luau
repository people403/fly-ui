local H=game:GetService("HttpService")
local RF=game:GetService("ReplicatedStorage")
local out={remotes={}}
local F=RF:FindFirstChild("Remotes")
if F then for _,o in ipairs(F:GetDescendants()) do out.remotes[#out.remotes+1]=o.Name end end
return H:JSONEncode(out)