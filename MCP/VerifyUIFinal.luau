local H=game:GetService("HttpService")
local out={screens={},float=nil,labels={},win=nil}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and (o.Name=="WindUI" or o.Name=="LoopXCode_FloatingToggle") then
  local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
  out.screens[#out.screens+1]={name=o.Name,visible=vis}
 end
end
for _,o in ipairs(gethui():GetChildren()) do if o.Name=="LoopXCode_FloatingToggle" then out.float={enabled=tostring(o.Enabled),btn=o:FindFirstChild("OpenLoopXCode") and "yes" or "no"} end end
for _,o in ipairs(gethui():GetDescendants()) do if o:IsA("TextLabel") and (o.Text=="Auto Steal" or o.Text=="LoopXCode" or o.Text=="Auto Treadmill" or o.Text=="God Mode") then out.labels[#out.labels+1]=o.Text end end
local w=getgenv().LoopXCode_UIWindow
if w then out.win={Closed=tostring(w.Closed),Visible=tostring(w.Visible)} end
return H:JSONEncode(out)