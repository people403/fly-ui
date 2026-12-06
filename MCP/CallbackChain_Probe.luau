local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local gui=nil local ok,res=pcall(function() return gethui and gethui() end) if ok and res then gui=res:FindFirstChild("LoopXCodeUI") end if not gui then local pg=lp:FindFirstChild("PlayerGui") if pg then gui=pg:FindFirstChild("LoopXCodeUI") end end
local out={}
local s=nil
for _,o in ipairs(gui:GetDescendants()) do if o:IsA("TextButton") and o.Parent then for _,c in ipairs(o.Parent:GetChildren()) do if c:IsA("TextLabel") and c.Text=="Auto Steal" then s=o end end end end
if not s then return H:JSONEncode({err="no button"}) end
local conns=getconnections(s.MouseButton1Click)
out.ncon=#conns
local fn=conns[1] and (conns[1].Function or conns[1].fn)
if not fn then return H:JSONEncode(out) end
local function typ(u) if type(u)=="table" then return "table:"..tostring(u.Enabled) elseif type(u)=="function" then return "function" else return type(u)..":"..tostring(u) end end
local u1=debug.getupvalues(fn) out.u1={} for i,u in ipairs(u1) do out.u1[i]=typ(u) end
local setState=nil for _,u in ipairs(u1) do if type(u)=="function" then setState=u break end end
if setState then local u2=debug.getupvalues(setState) out.u2={} for i,u in ipairs(u2) do out.u2[i]=typ(u) end
  local cb=nil for _,u in ipairs(u2) do if type(u)=="function" then cb=u end end
  if cb then local u3=debug.getupvalues(cb) out.u3={} for i,u in ipairs(u3) do out.u3[i]=typ(u) end
    for _,u in ipairs(u3) do if type(u)=="table" and u.FilterMode~=nil then out.cfg={Enabled=tostring(u.Enabled),Busy=tostring(u.Busy),FilterMode=tostring(u.FilterMode),Priority=tostring(u.Priority),ReelMode=tostring(u.ReelMode)} end end
  end
end
return H:JSONEncode(out)