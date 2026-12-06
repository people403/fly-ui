local H=game:GetService("HttpService")
local function gp(t,k)
 local ok,v=pcall(function() return rawget(t,k) end) return ok and v or nil
end
local w=getgenv().__LoopXCode_WindUI_Window
local out={exists=w~=nil,keys={}}
if w then
 for k,v in pairs(w) do out.keys[#out.keys+1]=k.."="..type(v)..(type(v)=="table" and (gp(v,"Visible") or gp(v,"Closed") and tostring(gp(v,"Closed")) or (gp(v,"Parent") and tostring(gp(v,"Parent").Name) or "")) or "") end
 table.sort(out.keys)
 out.Visible=tostring(gp(w,"Visible")) out.Closed=tostring(gp(w,"Closed")) out.IsOpen=type(gp(w,"IsOpen")) and tostring(gp(w,"IsOpen")) or nil out.OpenButton=tostring(gp(w,"OpenButtonMain")) out.Tab=tostring(gp(w,"CurrentTab")) out.Size=tostring(gp(w,"Size")) out.Pos=tostring(gp(w,"Position"))
 out.OpenButtons={}
 for _,o in ipairs(w and w.OpenButtonMain and w.OpenButtonMain or {}) do if type(o)=="table" then out.OpenButtons[#out.OpenButtons+1]={Name=tostring(gp(o,"Name")),Text=tostring(gp(o,"Text")),Visible=tostring(gp(o,"Visible")),Pos=tostring(gp(o,"Position"))} end end
end
return H:JSONEncode(out)