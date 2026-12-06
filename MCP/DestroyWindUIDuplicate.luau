local H=game:GetService("HttpService")
local screens={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then screens[#screens+1]=o end
end
local errors={}
if #screens>=2 then
 for i=2,#screens do
  local ok,err=pcall(function() screens[i].Parent=nil end)
  if not ok then errors[#errors+1]=tostring(err) end
 end
end
wait(2)
local out={count=#screens,errors=errors}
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