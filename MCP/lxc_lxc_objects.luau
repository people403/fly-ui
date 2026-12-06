
local h=gethui and gethui() or game.CoreGui
local out={}
pcall(function()
  for _,o in ipairs(h:GetDescendants()) do
    local n=o.Name
    if string.find(n,"LXC",1,true) or string.find(n,"Hub",1,true) or string.find(n,"Wind",1,true) then
      out[#out+1]={name=n,class=o.ClassName,parent=o.Parent and o.Parent.Name or nil}
      if #out>=40 then break end
    end
  end
end)
return out
