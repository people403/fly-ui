print("D1")
local hui=gethui()
local wind, hud, tog = 0, 0, 0
for _,d in ipairs(hui:GetChildren()) do
  if d.Name=="WindUI" then wind+=1 end
  if d.Name=="LXC_HudGui" then hud+=1 end
  if d.Name=="LXC_ToggleGui" then tog+=1 end
end
print("D2COUNT", wind, hud, tog)