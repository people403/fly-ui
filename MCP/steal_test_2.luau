
local p=game.Players.LocalPlayer
local hub=getgenv().ElenaHub
local function root() return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local pick=workspace.SlashRuntime.Pickups
local target, prompt, pos
for _,d in ipairs(pick:GetChildren()) do
  local pr
  for _,x in ipairs(d:GetDescendants()) do if x:IsA("ProximityPrompt") then pr=x break end end
  local part=d:FindFirstChild("HumanoidRootPart",true)
  if pr and part then target=d prompt=pr pos=part.Position break end
end
if not target then return "no target" end
local hrp=root()
hrp.CFrame=CFrame.new(pos+Vector3.new(3,3,3))
task.wait(1)
local dist=(hrp.Position-pos).Magnitude
fireproximityprompt(prompt)
task.wait(1.5)
local carrying=p:GetAttribute("SlashCarrying")
job.progress({stage="afterPrompt", carrying=tostring(carrying), dist=dist})
if not carrying then return {failed="no carry", promptEnabled=prompt.Enabled, dist=dist} end
hub.setSpeed(350)
local plot
for _,pl in ipairs(workspace.Plots:GetChildren()) do if pl:GetAttribute("SlashOwnerUserId")==p.UserId then plot=pl break end end
local spawn = plot and plot:FindFirstChild("SpawnPoint")
local dest = spawn and spawn.Position or Vector3.new(25,6,11.5)
local start=hrp.Position
for i=1,14 do
  local a=start:Lerp(dest, i/14)
  hrp.CFrame=CFrame.new(a+Vector3.new(0,5,0))
  task.wait(0.12)
end
task.wait(1.5)
local out={carryingAfter=tostring(p:GetAttribute("SlashCarrying")), chased=tostring(p:GetAttribute("BeingChased")), speed=hrp.Parent.Humanoid.WalkSpeed, pet=tostring(target:GetAttribute("PetDisplayName")), targetParent=target.Parent and target.Parent:GetFullName()}
hub.stopSpeed()
return out
