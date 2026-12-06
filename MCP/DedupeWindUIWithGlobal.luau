local H=game:GetService("HttpService")
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end)
 return ok and v or nil
end
local w=getgenv().__LoopXCode_WindUI_Window
local cur=nil
local main=w and gp(w,"UIElements") and gp(gp(w,"UIElements"),"Main")
if main then cur=main:FindFirstAncestorOfClass("ScreenGui") end
if not cur then local root=main while root and not root:IsA("ScreenGui") do root=root.Parent end cur=root end
local out={curName=tostring(cur and cur.Name or nil),count=0,names={}}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  out.count+=1 out.names[#out.names+1]=o.Name..(o==cur and ":CUR" or "")
  if o ~= cur then pcall(function() o.Visible=false o.Enabled=false end) end
 end
end
wait(2)
local after=0 local curV=nil
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  local vis=0
  for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
  after+=1
  if o==cur then curV=vis end
 end
end
out.after=after out.curVisible=curV
return H:JSONEncode(out)