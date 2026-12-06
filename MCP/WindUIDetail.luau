local H=game:GetService("HttpService")
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end)
 return ok and v or nil
end
local out={screens={}}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  local vis=0; local auto=false; local desc=false; local settings=false; local size=tostring(gp(o,"Size")); local pos=tostring(gp(o,"Position"))
  for _,d in ipairs(o:GetDescendants()) do
   if d:IsA("GuiObject") and d.Visible then vis+=1 end
   if d:IsA("TextLabel") and d.Text=="Auto Steal" then auto=true end
   if d:IsA("TextLabel") and d.Text=="Approach, lasso, reel, and secure the pet" then desc=true end
   if d:IsA("TextLabel") and d.Text=="Settings" then settings=true end
  end
  out.screens[#out.screens+1]={name=o.Name,visible=vis,auto=auto,desc=desc,settings=settings,size=size,pos=pos}
 end
end
return H:JSONEncode(out)