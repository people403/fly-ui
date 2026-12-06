local H=game:GetService("HttpService")
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end) return ok and v or nil
end
local w=getgenv().LoopXCode_WindUIWindow
if not w then return H:JSONEncode({err="no window"}) end
local out={}
out.before={Closed=tostring(gp(w,"Closed")),Visible=tostring(gp(w,"Visible")),OpenButton=type(gp(w,"OpenButtonMain"))}
pcall(function() w:Close() end) task.wait(0.5)
out.afterClose={Closed=tostring(gp(w,"Closed")),Visible=tostring(gp(w,"Visible"))}
pcall(function() w:Open() end) task.wait(0.5)
out.afterOpen={Closed=tostring(gp(w,"Closed")),Visible=tostring(gp(w,"Visible"))}
return H:JSONEncode(out)