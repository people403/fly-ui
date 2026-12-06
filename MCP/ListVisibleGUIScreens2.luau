local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={}
for _,o in ipairs(parent():GetChildren()) do
 local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
 if vis>0 then local ok,en=pcall(function() return o.Enabled end) out[#out+1]={name=o.Name,visible=vis,enabled=en,size=tostring(o.Size),pos=tostring(o.Position)}
  local items={}
  for _,d in ipairs(o:GetChildren()) do if d:IsA("Frame") then local oks,sz=pcall(function() return tostring(d.Size) end) items[#items+1]={name=d.Name,visible=d.Visible,size=sz,pos=tostring(d.Position)} end end
  out[#out]["items"]=items
 end
end
return H:JSONEncode(out)