local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local gui=nil local ok,res=pcall(function() return gethui and gethui() end) if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
local out={}
local function findBtn(label) for _,o in ipairs(gui:GetDescendants()) do if o:IsA("TextButton") and o.Parent then for _,c in ipairs(o.Parent:GetChildren()) do if c:IsA("TextLabel") and c.Text==label then return o end end end end end
local s=findBtn("Auto Steal")
if s then
  local on=false
  for _,c in ipairs(s:GetChildren()) do if c:IsA("Frame") then on=c.BackgroundColor3.G>0.4 and c.BackgroundColor3.R<0.5 end end
  out.knobOn=on
  local conns=getconnections(s.MouseButton1Click)
  out.connections=#conns
  for i,conn in ipairs(conns) do
    local fn=conn.Function or conn.fn or conn.callback
    if fn then
      local uv=debug.getupvalues(fn)
      out["conn"..i.."_upvalues"]={}
      for j,u in ipairs(uv) do if type(u)=="table" then out["conn"..i.."_upvalues"][j]={Enabled=tostring(u.Enabled),Busy=tostring(u.Busy),FilterMode=tostring(u.FilterMode),Priority=tostring(u.Priority),ReelMode=tostring(u.ReelMode)} end end
    end
  end
end
return H:JSONEncode(out)