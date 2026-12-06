local p=game.Players.LocalPlayer
local out={}
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
local portal=workspace:FindFirstChild('GalacticBossPortal')
local prompt=portal and portal:FindFirstChildWhichIsA('ProximityPrompt',true)
out.portal=portal and portal:GetFullName() or 'none'
out.prompt=prompt and prompt:GetFullName() or 'none'
out.hold=prompt and prompt.HoldDuration or nil
out.enabled=prompt and prompt.Enabled or nil
if h then
  h.CFrame=CFrame.new(-2028,9,64.5) * (h.CFrame-h.Position)
  h.AssemblyLinearVelocity=Vector3.zero
end
task.wait(0.25)
out.pos=tostring(h.Position)
if prompt then fireproximityprompt(prompt,prompt.HoldDuration+0.12,true) end
local t0=os.clock()
while os.clock()-t0<10 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
out.zone=not not p:GetAttribute('ZoneBossActive')
out.pos2=tostring(h.Position)
return out
