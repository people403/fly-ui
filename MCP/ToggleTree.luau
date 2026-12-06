local H=game:GetService("HttpService")
local out={}
for _,o in ipairs(gethui():GetDescendants()) do
 if o:IsA("TextLabel") and tostring(o.Text):find("Equip Best",1,true) then
  local p=o local chain={}
  for i=1,8 do if not p then break end chain[#chain+1]=p.Name.."["..p.ClassName.."]" p=p.Parent end
  out.chain=chain
  local node=o for _=1,4 do if node.Parent then node=node.Parent end end
  out.clickables={}
  for _,d in ipairs(node:GetDescendants()) do
   if d:IsA("ImageButton") or d:IsA("TextButton") then out.clickables[#out.clickables+1]=d.Name.."["..d.ClassName.."]" end
  end
  break
 end
end
return H:JSONEncode(out)