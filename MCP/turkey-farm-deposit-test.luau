
local g=getgenv(); local f=g.LoopXCode_FarmCfg
local startCoins=g.LoopXCode_FarmCoins()
local startPoints=g.LoopXCode_FarmPoints()
local startDep=tonumber(f.Deposits) or 0
g.LoopXCode_ApplyAutoFarm(true)
job.log(string.format("start coins=%d points=%d deposits=%d round=%s",startCoins,startPoints,startDep,tostring(g.LoopXCode_FarmRoundActive())))
for i=1,110 do
 task.wait(1)
 local coins=g.LoopXCode_FarmCoins()
 if (tonumber(f.Deposits) or 0)>startDep or coins>startCoins then
  job.log(string.format("deposit detected at %ds coins=%d points=%d deposits=%d",i,coins,g.LoopXCode_FarmPoints(),f.Deposits))
  break
 end
 if i%10==0 then
  job.progress(string.format("%ds coins=%d points=%d carrying=%s pos=%s",i,coins,g.LoopXCode_FarmPoints(),tostring(game.Players.LocalPlayer:GetAttribute("Carrying")),tostring(game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and game.Players.LocalPlayer.Character.HumanoidRootPart.Position or "none")))
 end
end
local result={coinsBefore=startCoins,coinsAfter=g.LoopXCode_FarmCoins(),pointsBefore=startPoints,pointsAfter=g.LoopXCode_FarmPoints(),deposits=f.Deposits,data=f.LastData,scan=f.ScanLine,gained=f.CoinsGained,round=g.LoopXCode_FarmRoundActive()}
g.LoopXCode_ApplyAutoFarm(false)
return result
