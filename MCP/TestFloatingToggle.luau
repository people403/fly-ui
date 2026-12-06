local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_WindUIWindow
local function floatGui()
 for _,o in ipairs(gethui():GetChildren()) do if o.Name=="LoopXCode_FloatingToggle" then return o end end
end
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end) return ok and v or nil
end
local out={exists=floatGui()~=nil}
if not out.exists then return H:JSONEncode(out) end
out.initial={Closed=tostring(gp(w,"Closed")),Enabled=tostring(floatGui().Enabled)}
pcall(function() w:Close() end) task.wait(0.5)
out.closed={Closed=tostring(gp(w,"Closed")),Enabled=tostring(floatGui().Enabled)}
local btn=floatGui():FindFirstChild("OpenAutoSteal")
if btn then local ok,cs=pcall(function() return getconnections(btn.MouseButton1Click) end) out.btnConns=ok and #cs or -1 firesignal(btn.MouseButton1Click) task.wait(0.7) end
out.reopened={Closed=tostring(gp(w,"Closed")),Enabled=tostring(floatGui().Enabled)}
return H:JSONEncode(out)