local lp=game.Players.LocalPlayer
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local remote=game.ReplicatedStorage.Remotes.Game.TeleportRequest
local out={}
for _,t in ipairs({'Forest','Beach','Jungle','Ocean','EnchantedForest','CrystalCavern','Sell'}) do
 local before=hrp and hrp.Position or Vector3.new()
 remote:FireServer(t)
 task.wait(1.2)
 local after=hrp and hrp.Position or Vector3.new()
 out[#out+1]={target=t,before=string.format('%.0f',before.Z),after=string.format('%.0f',after.Z),moved=math.abs(after.Z-before.Z)}
end
return out