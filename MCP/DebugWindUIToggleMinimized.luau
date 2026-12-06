local H=game:GetService("HttpService")
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end)
 return ok and v or nil
end
local screens={}
for _,o in ipairs(gethui():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then screens[#screens+1]=o end
end
local out={count=#screens,screens={}}
for _,o in ipairs(screens) do
 local vis=0
 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
 local auto=false
 for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") and d.Text=="Auto Steal" then auto=true break end end
 out.screens[#out.screens+1]={name=o.Name,visible=vis,auto=auto}
end
local w=_G and _G.__LoopXCode_WindUI_Window or nil
out.win=nil
if w then out.win={Name=tostring(gp(w,"Name")),Closed=tostring(gp(w,"Closed")),OpenButton=tostring(gp(w,"OpenButtonMain") and gp(gp(w,"OpenButtonMain"),"Visible") or nil),OpenButtonParent=tostring(gp(w,"OpenButtonMain") and gp(gp(w,"OpenButtonMain"),"Parent") and gp(gp(w,"OpenButtonMain"),"Parent").Name or nil)} end
return H:JSONEncode(out)