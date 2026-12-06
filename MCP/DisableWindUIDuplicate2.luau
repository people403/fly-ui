local H=game:GetService("HttpService")
local screens={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then screens[#screens+1]=o end
end
if #screens>=2 then
 for i=2,#screens do
  pcall(function() screens[i].Enabled=false screens[i].Visible=false end)
 end
end
wait(2)
local out={count=#screens}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  local vis=0
  for _,d in ipairs(o:GetDescendants()) do
   if d:IsA("GuiObject") and d.Visible then vis+=1 end
  end
  out[#out+1]={name=o.Name,visible=vis}
 end
end
return H:JSONEncode(out)