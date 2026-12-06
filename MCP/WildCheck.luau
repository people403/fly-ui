local g=getgenv() local S=g.LoopXCode_StealCfg
local wf=workspace:FindFirstChild("WildPets")
local total=0 local unc=0 local sample={}
if wf then for _,m in ipairs(wf:GetChildren()) do
 total+=1
 local cap=m:GetAttribute("CapturedBy")
 if cap==nil or cap==0 or cap=="0" or cap=="" then unc+=1 if #sample<6 then sample[#sample+1]=tostring(m:GetAttribute("PetName")) end end
end end
return "enabled="..tostring(S.Enabled).." busy="..tostring(S.Busy).." filter="..S.FilterMode.." totalWild="..total.." uncaptured="..unc.." sample="..table.concat(sample,",")