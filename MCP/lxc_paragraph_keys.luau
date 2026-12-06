
local g=getgenv()
local out={}
pcall(function()
  for _,e in ipairs(g.LoopXCode_FinderSection.Elements or {}) do
    if e.__type=="Paragraph" then
      local k={}
      for a in pairs(e) do k[#k+1]=tostring(a) end
      out[#out+1]={title=tostring(e.Title),keys=k}
    end
  end
end)
return out
