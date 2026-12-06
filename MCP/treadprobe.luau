
local p = game.Players.LocalPlayer
local m = game.Workspace.Plots.Base_2:FindFirstChild("PersonalTreadmill")
local surf = m:FindFirstChild("TrainingSurface", true)
local samples = {}
for i=1,25 do
  local c = p.Character
  local hrp = c and c:FindFirstChild("HumanoidRootPart")
  table.insert(samples, {
    t=i,
    active=p:GetAttribute("SlashTreadmillActive"),
    inUse=m:GetAttribute("TreadmillInUse"),
    power=p:GetAttribute("SpeedPower"),
    sp=p:GetAttribute("Speed"),
    dist = hrp and surf and math.floor((hrp.Position - surf.WorldPosition).Magnitude*10)/10 or -1,
    y = hrp and math.floor(hrp.Position.Y*10)/10 or -1
  })
  task.wait(1)
end
return samples
