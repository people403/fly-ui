local H=getgenv().ElenaHub
local out={}
out.speedSet=H.setSuperSpeed(0.12)
out.speedStat=H.superStats().speed
H.setSuperAttack(true)
task.wait(2.2)
out.superAfter=H.superStats()
H.setSuperAttack(false)
H.setAdminTag(true)
local tag=game.Players.LocalPlayer.Character.Head:FindFirstChild('ElenaAdminTesterTag')
out.tag={exists=not not tag, text=tag and tag:FindFirstChild('Text') and tag.Text.Text or nil, onTop=tag and tag.AlwaysOnTop or nil}
H.setEsp(true)
task.wait(1.2)
out.esp=H.espStats()
H.setEsp(false)
H.setAdminTag(false)
out.cleanup={tag=not not game.Players.LocalPlayer.Character.Head:FindFirstChild('ElenaAdminTesterTag'), gui=not not game.Players.LocalPlayer.PlayerGui:FindFirstChild('ElenaESP')}
return out
