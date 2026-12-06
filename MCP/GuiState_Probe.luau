local H=game:GetService("HttpService")
local lp=game:GetService("Players").LocalPlayer
local out={guis={}}
local function scan(gui,where)
  local hasInfo=false local nBtn=0
  for _,o in ipairs(gui:GetDescendants()) do
    if o:IsA("TextLabel") and string.find(o.Text,"Target:",1,true) then hasInfo=true end
    if o:IsA("TextButton") then nBtn=nBtn+1 end
  end
  out.guis[#out.guis+1]={where=where,hasInfo=hasInfo,buttons=nBtn}
end
local ok,res=pcall(function() return gethui and gethui() end) if ok and res then for _,c in ipairs(res:GetChildren()) do if c.Name=="LoopXCodeUI" then scan(c,"gethui") end end end
local pg=lp:FindFirstChild("PlayerGui") if pg then for _,c in ipairs(pg:GetChildren()) do if c.Name=="LoopXCodeUI" then scan(c,"PlayerGui") end end end
local char=lp.Character
out.lassoEquipped = char and char:FindFirstChild("Lasso")~=nil
out.lassoBackpack = lp.Backpack:FindFirstChild("Lasso")~=nil
out.carrying=tostring(lp:GetAttribute("Carrying"))
out.wild=(workspace:FindFirstChild("WildPets") and #workspace.WildPets:GetChildren()) or -1
return H:JSONEncode(out)