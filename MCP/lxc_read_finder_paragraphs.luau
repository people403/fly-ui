
local g=getgenv()
local out={epoch=g.LoopXCode_RunEpoch,paras={}}
pcall(function()
  for _,e in ipairs(g.LoopXCode_FinderSection.Elements or {}) do
    if e.__type=="Paragraph" then
      local p={title=tostring(e.Title or ""),texts={}}
      pcall(function()
        local f=e.ParagraphFrame
        if not f and e.UIElements then f=e.UIElements.Container or e.UIElements.Main end
        if f then
          for _,o in ipairs(f:GetDescendants()) do
            if o:IsA("TextLabel") and tostring(o.Text)~="" then
              p.texts[#p.texts+1]=tostring(o.Text):sub(1,90)
              if #p.texts>=8 then break end
            end
          end
        end
      end)
      out.paras[#out.paras+1]=p
    end
  end
end)
return out
