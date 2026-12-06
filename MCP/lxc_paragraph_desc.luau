
local g=getgenv()
local out={epoch=g.LoopXCode_RunEpoch}
pcall(function()
  for _,e in ipairs(g.LoopXCode_FinderSection.Elements or {}) do
    if e.__type=="Paragraph" then
      out[tostring(e.Title)]={desc=tostring(e.Desc or ""):sub(1,400),len=#tostring(e.Desc or "")}
    end
  end
end)
return out
