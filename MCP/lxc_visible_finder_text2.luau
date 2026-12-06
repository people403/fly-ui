
local h=gethui and gethui() or game.CoreGui
local out={}
pcall(function()
  local root=h:FindFirstChild("WindUI")
  if not root then return end
  for _,o in ipairs(root:GetDescendants()) do
    if o:IsA("TextLabel") or o:IsA("TextButton") then
      local t=tostring(o.Text)
      if t=="Loading..." or string.find(t,"Memindai WildPets",1,true) or string.find(t,"Pet Database",1,true) or string.find(t,"Find Pet",1,true) then
        out[#out+1]={text=t:sub(1,100),class=o.ClassName,name=o.Name,parent=o.Parent and o.Parent.Name or nil,visible=o.Visible,ancestors=o:GetFullName():sub(-110)}
        if #out>=25 then break end
      end
    end
  end
end)
return out
