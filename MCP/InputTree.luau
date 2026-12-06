local H=game:GetService("HttpService")
local out={inputs={}}
for _,o in ipairs(gethui():GetDescendants()) do
 if o:IsA("TextBox") then
  out.inputs[#out.inputs+1]={name=o.Name,text=o.Text:sub(1,30),placeholder=tostring(o.PlaceholderText):sub(1,30),parent=o.Parent and o.Parent.Name}
 end
end
return H:JSONEncode(out)