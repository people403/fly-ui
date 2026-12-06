
local p=game.Players.LocalPlayer
local hub=getgenv().ElenaHub
if not hub then return "no hub" end
local function root() return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local pick=workspace:FindFirstChild("SlashRuntime") and workspace.SlashRuntime:FindFirstChild("Pickups")
if not pick then return "no pickups" end
local target, prompt, pos
for _,d in ipairs(pick:GetChildren()) do
  local pr=d:FindFirstChild("GroundPickupPrompt",true)
  local part=d:FindFirstChild("HumanoidRootPart",true) or d:FindFirstChild("RootPart",true)
  if pr and part then target=d prompt=pr pos=part.Position break end
end
if not target then return "no target" end
job.progress({stage="target", pet=tostring(target:GetAttribute("PetDisplayName"))})
local hrp=root()
hrp.CFrame=CFrame.new(pos+Vector3.new(0,6,6))
task.wait(1)
fireproximityprompt(prompt)
task.wait(1.5)
local carrying=p:GetAttribute("SlashCarrying")
job.progress({stage="afterPrompt", carrying=tostring(carrying)})
if not carrying then return {failed="no carry", promptEnabled=prompt.Enabled} end
hub.setSpeed(350)
local plot
for _,pl in ipairs(workspace.Plots:GetChildren()) do if pl:GetAttribute("SlashOwnerUserId")==p.UserId then plot=pl break end end
local spawn = plot and plot:FindFirstChild("SpawnPoint")
local dest = spawn and spawn.Position or Vector3.new(25,6,11.5)
local start=hrp.Position
for i=1,12 do
  local a=start:Lerp(dest, i/12)
  hrp.CFrame=CFrame.new(a+Vector3.new(0,5,0))
  task.wait(0.15)
end
task.wait(1.5)
local out={carryingAfter=p:GetAttribute("SlashCarrying"), chased=tostring(p:GetAttribute("BeingChased")), speed=hrp.Parent.Humanoid.WalkSpeed, targetStillExists=target.Parent~=nil}
hub.stopSpeed()
return out
