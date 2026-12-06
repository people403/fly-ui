local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local out={}
for _,o in ipairs(parent():GetChildren()) do
 local vis=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then vis+=1 end end
 if vis>0 then out[#out+1]={name=o.Name,enabled=o.Enabled,visible=vis,size=tostring(o.Size),pos=tostring(o.Position),items={}}
  for _,d in ipairs(o:GetChildren()) do if d:IsA("Frame") then out[#out]["items"][#out[#out].items+1]={name=d.Name,visible=d.Visible,size=tostring(d.Size),pos=tostring(d.Position)} end end
 end
end
return H:JSONEncode(out)