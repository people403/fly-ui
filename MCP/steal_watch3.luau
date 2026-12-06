
local p=game.Players.LocalPlayer
local function root() return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local pick=workspace.SlashRuntime and workspace.SlashRuntime:FindFirstChild("Pickups")
if not pick then return "no pickups" end
local target,prompt,pos
for _,d in ipairs(pick:GetChildren()) do
  local pr
  for _,x in ipairs(d:GetDescendants()) do if x:IsA("ProximityPrompt") then pr=x break end end
  local part=d:FindFirstChild("HumanoidRootPart",true)
  if pr and part and d:GetAttribute("Custodian")==nil then target=d prompt=pr pos=part.Position break end
end
if not target then return "no loose pickups" end
job.progress({stage="steal", pet=tostring(target:GetAttribute("PetDisplayName"))})
local hrp=root()
hrp.CFrame=CFrame.new(pos+Vector3.new(3,3,3))
task.wait(0.9)
fireproximityprompt(prompt)
task.wait(1.2)
local c0=p:GetAttribute("SlashCarrying")
if not c0 then return {fail="no carry", enabled=prompt.Enabled} end
local plot
for _,pl in ipairs(workspace.Plots:GetChildren()) do if pl:GetAttribute("SlashOwnerUserId")==p.UserId then plot=pl break end end
local spawnPt=plot and plot:FindFirstChild("SpawnPoint")
local dest=(spawnPt and spawnPt.Position or Vector3.new(-38,3.5,103))+Vector3.new(0,2,0)
root().CFrame=CFrame.new(dest)
job.progress({stage="inSafe", carrying=tostring(c0)})
local events={}
local last=c0
for i=1,40 do
  task.wait(0.5)
  local c=p:GetAttribute("SlashCarrying")
  if c~=last then table.insert(events,{sec=i*0.5, to=tostring(c)}); last=c end
  if i%5==0 then job.progress({stage="watch", sec=i*0.5, carrying=tostring(c)}) end
  if c==nil then break end
end
return {pet=tostring(target:GetAttribute("PetDisplayName")), carryNow=tostring(p:GetAttribute("SlashCarrying")), events=events}
