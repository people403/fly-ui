
local out={events={}, carry=nil, chased=nil}
local seen={}
local p=game.Players.LocalPlayer
local rt=workspace:FindFirstChild("SlashRuntime")
local pick=rt and rt:FindFirstChild("Pickups")
local endAt=os.clock()+300
while os.clock()<endAt do
  if pick then
    for _,d in ipairs(pick:GetChildren()) do
      if not seen[d] then
        seen[d]=true
        table.insert(out.events,{t="spawn",name=d.Name,cust=tostring(d:GetAttribute("Custodian")),pet=tostring(d:GetAttribute("PetDisplayName"))})
      end
    end
  end
  local c=p:GetAttribute("SlashCarrying")
  local ch=p:GetAttribute("BeingChased")
  if c~=out.carry then out.carry=c table.insert(out.events,{t="carry",v=tostring(c)}) end
  if ch~=out.chased then out.chased=ch table.insert(out.events,{t="chased",v=tostring(ch)}) end
  job.progress({events=#out.events, carry=tostring(c)})
  task.wait(1)
end
return out
