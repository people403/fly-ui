local H=game:GetService("HttpService")
local w=getgenv().LoopXCode_WindUIWindow
local out={all={},tabs={}}
if w then
 for i,e in ipairs(w.AllElements or {}) do out.all[#out.all+1]={type=tostring(e.__type),title=e.Title,value=e.Value,callback=type(e.Callback)} end
 for _,t in pairs(w.TabModule and w.TabModule.Tabs or {}) do
  for i,e in ipairs(t.Elements or {}) do out.tabs[#out.tabs+1]={type=tostring(e.__type),title=e.Title,value=e.Value,callback=type(e.Callback)} end
 end
end
return H:JSONEncode(out)