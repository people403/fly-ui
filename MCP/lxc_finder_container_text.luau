
local g=getgenv()
local out={cf=type(g.LoopXCode_FinderTab),hits={}}
pcall(function()
  local cf=g.LoopXCode_FinderTab.ContainerFrame
  out.cfName=cf.Name out.cfClass=cf.ClassName
  for _,o in ipairs(cf:GetDescendants()) do
    if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then
      local t=tostring(o.Text)
      if t~="" then out.hits[#out.hits+1]=t:sub(1,70) end
      if #out.hits>=25 then break end
    end
  end
end)
return out
