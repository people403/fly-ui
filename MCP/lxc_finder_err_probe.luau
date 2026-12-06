
task.wait(3)
local g=getgenv()
local out={epoch=g.LoopXCode_RunEpoch,initErr=g.LoopXCode_FinderInitError,dbSetErr=g.LoopXCode_FinderDbSetError,liveSetErr=g.LoopXCode_FinderLiveSetError,detectErr=g.LoopXCode_FinderDetectError,db=#(g.LoopXCode_FinderDbEntries or {}),live=#(g.LoopXCode_FinderLiveEntries or {})}
pcall(function()
  for _,e in ipairs(g.LoopXCode_FinderSection.Elements or {}) do
    if e.__type=="Paragraph" then out[tostring(e.Title)]=tostring(e.Desc or ""):sub(1,120) end
  end
end)
return out
