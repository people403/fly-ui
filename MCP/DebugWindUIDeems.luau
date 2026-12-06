local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end) return ok and v or nil
end
local out={}
out.win=nil
local w=_G and _G.__LoopXCode_WindUI_Window or nil
if w then out.win={Name=tostring(gp(w,"Name")),Size=tostring(gp(w,"Size")),Pos=tostring(gp(w,"Position")),Visible=tostring(gp(w,"Visible")),Closed=tostring(gp(w,"Closed"))} end
out.screens={}
for _,o in ipairs(parent():GetChildren()) do
 if o:IsA("ScreenGui") and o.Name=="WindUI" then
  local vis=0
  for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
  local auto=false
  for _,d in ipairs(o:GetDescendants()) do if d:IsA("TextLabel") and d.Text=="Auto Steal" then auto=true break end end
  table.insert(out.screens,{name=o.Name,visible=vis,auto=auto,size=tostring(gp(o,"Size")),pos=tostring(gp(o,"Position"))})
 end
end
out.layers={}
local wFrame=w and gp(w,"UIElements") and gp(gp(w,"UIElements"),"Main") or nil
if wFrame then local s=wFrame:FindFirstAncestorOfClass("ScreenGui"); if s then out.layers[#out.layers+1]=s.Name end end
out.main=nil
do local p=(w and gp(w,"UIElements") and gp(gp(w,"UIElements"),"Main")) or nil if p then out.main=p:FindFirstAncestorOfClass("ScreenGui") and p:FindFirstAncestorOfClass("ScreenGui").Name end end
return H:JSONEncode(out)