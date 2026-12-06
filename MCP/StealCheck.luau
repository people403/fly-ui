local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local ok,after=pcall(function() return RF:WaitForChild("PenPetAction"):InvokeServer("list") end)
local now=ok and #(after.bag or {}) or -1
local before=getgenv().__stealBefore or -1
local root=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
return "before="..before.." after="..now.." gained="..(now-before).." enabled="..tostring(S.Enabled).." busy="..tostring(S.Busy).." pos="..(root and tostring(root.Position) or "nil")