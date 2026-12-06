local RS=game:GetService('ReplicatedStorage')
local r=RS:FindFirstChild('SlashGameplay') and RS.SlashGameplay:FindFirstChild('ZoneBossRequest')
local p=game.Players.LocalPlayer
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
local out={}
if h then h.CFrame=CFrame.new(-2028,9,64.5) * (h.CFrame-h.Position) h.AssemblyLinearVelocity=Vector3.zero end
task.wait(0.1)
local ok,res=pcall(function() return r:InvokeServer('Join') end)
out.ok=ok out.res=res out.pos=h and tostring(h.Position) or 'none'
local t0=os.clock()
while os.clock()-t0<8 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
out.zone=not not p:GetAttribute('ZoneBossActive')
out.pos2=h and tostring(h.Position) or 'none'
return out
