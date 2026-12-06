local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_UIWindow
local fg=nil for _,o in ipairs(gethui():GetChildren()) do if o.Name=="LoopXCode_FloatingToggle" then fg=o end end
local btn=fg and fg:FindFirstChild("OpenLoopXCode")
local function gp(t,k) local ok,v=pcall(function() return rawget(t,k) end) return ok and v or nil end
local out={floatBtn=btn~=nil}
if not btn then return H:JSONEncode(out) end
local a=getconnections(btn.Activated) local m=getconnections(btn.MouseButton1Click) local t=getconnections(btn.TouchTap)
out.conns={Activated=a and #a or -1,Mouse=m and #m or -1,Touch=t and #t or -1}
pcall(function() w:Close() end) task.wait(0.5)
out.closed={Closed=tostring(gp(w,"Closed")),Enabled=tostring(fg.Enabled)}
firesignal(btn.MouseButton1Click) task.wait(0.7)
out.afterClick={Closed=tostring(gp(w,"Closed")),Enabled=tostring(fg.Enabled)}
return H:JSONEncode(out)