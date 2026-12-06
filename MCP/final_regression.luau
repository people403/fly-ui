local H=getgenv().ElenaHub
local out={}
-- boss tick must not throw even when the server refuses entry
local bok,berr=pcall(H.debug.bossTick)
out.bossTick={ok=bok,err=berr}
-- auto break
H.setBreakMap(1)
H.setAutoBreak(true)
task.wait(10)
out.breakStats=H.breakStats()
H.setAutoBreak(false)
-- auto steal
local before=H.debug.pickupCount()
H.setAutoSteal(true)
task.wait(10)
H.setAutoSteal(false)
out.steal={before=before,after=H.debug.pickupCount()}
-- super speed
H.setSuperSpeed(0.1)
H.setSuperAttack(true)
task.wait(1.5)
H.setSuperAttack(false)
out.super=H.superStats()
-- overlay
H.setAdminTag(true)
H.setEsp(true)
task.wait(0.8)
out.overlay=H.espStats()
out.espSample=nil
local g=game.Players.LocalPlayer.PlayerGui:FindFirstChild('ElenaESP')
if g then for _,b in ipairs(g:GetChildren()) do local t=b:FindFirstChild('Text'); if t then out.espSample=t.Text; break end end end
H.setAdminTag(false)
H.setEsp(false)
out.cleanup={tag=not not game.Players.LocalPlayer.Character.Head:FindFirstChild('ElenaAdminTesterTag'), gui=not not game.Players.LocalPlayer.PlayerGui:FindFirstChild('ElenaESP')}
return out
