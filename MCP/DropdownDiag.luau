local H=game:GetService("HttpService") local g=getgenv() local out={}
local hui=pcall(function() return gethui and gethui() end) local root=select(2,pcall(function() return gethui and gethui() end))
for _,n in ipairs({"WindUI","WindUI/Dropdowns","WindUI/Notifications","WindUI/Tooltips"}) do
 local sg=root and root:FindFirstChild(n)
 if sg then local arr={} for _,o in ipairs(sg:GetChildren()) do arr[#arr+1]={name=o.Name,class=o.ClassName,visible=(o:IsA("GuiObject") and o.Visible or nil),size=(o:IsA("GuiObject") and tostring(o.Size) or nil),pos=(o:IsA("GuiObject") and tostring(o.Position) or nil)} end out[n]={enabled=sg.Enabled,display=sg.DisplayOrder,kids=arr} end
end
return H:JSONEncode(out)