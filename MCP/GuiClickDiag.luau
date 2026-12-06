local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local out={gui={},ui=nil,train={},claim={}}
local pg=lp.PlayerGui local cg=game:GetService("CoreGui") local geth=getgenv().gethui
local roots={PlayerGui=pg,CoreGui=cg}
local okh,h=pcall(function() return geth and geth() end) if okh and h then roots.hui=h end
for label,root in pairs(roots) do
 for _,o in ipairs(root:GetChildren()) do
  if o:IsA("ScreenGui") then
   local n=tostring(o.Name)
   if n:lower():find("wind") or n:lower():find("loop") or n:lower():find("train") then
    out.gui[#out.gui+1]={root=label,name=n,enabled=o.Enabled,display=o.DisplayOrder,children=#o:GetChildren()}
   end
  end
 end
end
local u=genv and getgenv().LoopXCode_UIWindow
if u then local ok,s=pcall(function() return u:GetScreenGui() end) if ok and s then out.ui={name=s.Name,enabled=s.Enabled,display=s.DisplayOrder,children=#s:GetChildren()} end end
local tt=pg:FindFirstChild("TrainTap") if tt then out.train={name=tt.Name,enabled=tt.Enabled,root=(tt:FindFirstChild("Root")~=nil)} end
return H:JSONEncode(out)