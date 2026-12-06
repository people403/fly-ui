
local h=gethui and gethui() or game.CoreGui
local out={gui=h.ClassName,children={}}
pcall(function()
  for _,o in ipairs(h:GetChildren()) do
    out.children[#out.children+1]={name=o.Name,class=o.ClassName,visible=o:IsA("GuiObject") and o.Visible or nil}
    if #out.children>=30 then break end
  end
end)
return out
