local H=getgenv().ElenaHub
local out={}
H.setSuperAttack(false)
H.setBossBot(false)
H.setBreakMap(1)
H.setAutoBreak(true)
task.wait(8)
out.breakStats=H.breakStats()
H.setAutoBreak(false)
local before=H.debug.pickupCount()
H.setAutoSteal(true)
task.wait(8)
H.setAutoSteal(false)
out.steal={before=before,after=H.debug.pickupCount()}
H.setSuperSpeed(0.12)
H.setSuperAttack(true)
task.wait(1.6)
H.setSuperAttack(false)
out.super=H.superStats()
H.setAdminTag(true)
H.setEsp(true)
task.wait(1.0)
out.overlay=H.espStats()
local g=game.Players.LocalPlayer.PlayerGui:FindFirstChild('ElenaESP')
if g then for _,b in ipairs(g:GetChildren()) do local t=b:FindFirstChild('Text'); if t then out.espSample=t.Text; break end end end
H.setAdminTag(false)
H.setEsp(false)
out.cleanup={tag=not not game.Players.LocalPlayer.Character.Head:FindFirstChild('ElenaAdminTesterTag'), gui=not not game.Players.LocalPlayer.PlayerGui:FindFirstChild('ElenaESP')}
return out
