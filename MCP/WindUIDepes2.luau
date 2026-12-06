local H=game:GetService("HttpService")
local out={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  local vis=0
  for _,d in ipairs(o:GetDescendants()) do
   if d:IsA("GuiObject") and d.Visible then vis+=1 end
  end
  out[#out+1]={name=o.Name,visible=vis}
 end
end
out.health=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").Health
return H:JSONEncode(out)