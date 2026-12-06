local H=game:GetService("HttpService")
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end)
 return ok and v or nil
end
local out={}
local w=getgenv().LoopXCode_WindUIWindow
out.exists=w~=nil
if w then out.Visible=tostring(gp(w,"Visible")) out.Closed=tostring(gp(w,"Closed")) out.Size=tostring(gp(w,"Size")) out.Pos=tostring(gp(w,"Position")) end
out.screens={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  local vis=0
  for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
  out.screens[#out.screens+1]={name=o.Name,visible=vis}
 end
end
out.labels={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  for _,d in ipairs(o:GetDescendants()) do
   if d:IsA("TextLabel") and (d.Text=="Auto Steal" or d.Text=="Auto Equip Best Speed" or d.Text=="Auto Treadmill" or d.Text=="God Mode") then
    out.labels[#out.labels+1]={Text=d.Text,Pos=tostring(gp(d,"AbsolutePosition")),Size=tostring(gp(d,"AbsoluteSize")),Visible=d.Visible}
   end
  end
 end
end
return H:JSONEncode(out)