local H=getgenv().ElenaHub
task.wait(0.8)
local ok,err=pcall(H.debug.equip)
local ok2,tool=pcall(function() return game.Players.LocalPlayer.Character:FindFirstChildOfClass('Tool') end)
return {ok=ok,err=err,tool=ok2 and tool and tool.Name or nil, super=H.superStats()}
