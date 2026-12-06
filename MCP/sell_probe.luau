
local rs=game:GetService("ReplicatedStorage")
local inv=rs.SlashInventory
local policy=require(inv.SellPolicy)
local state=rs.SlashGameplay.GetState:InvokeServer()
local items=state.Profile.Items
local placements=state.Profile.Gameplay and state.Profile.Gameplay.Placements or {}
local best,bestVal,bestName
for uid,it in pairs(items) do
  if it.Kind=="Pet" then
    local e,v=policy.Eligible(it,placements)
    if e and (not bestVal or v<bestVal) then best,bestVal,bestName=uid,v,it.DefinitionId end
  end
end
if not best then return "no candidate" end
local countBefore=0
for _,it in pairs(items) do if it.Kind=="Pet" then countBefore+=1 end end
job.progress({stage="firing", uid=best, value=bestVal})
inv.Remotes.Request:FireServer({RequestId=math.random(100000,999999), ExpectedRevision=state.Profile.Revision, Operation="Sell", Args={UIDs={best}}})
task.wait(3)
local s2=rs.SlashGameplay.GetState:InvokeServer()
local countAfter=0
for _,it in pairs(s2.Profile.Items or {}) do if it.Kind=="Pet" then countAfter+=1 end end
return {name=bestName, value=bestVal, before=countBefore, after=countAfter, stillOwned=(s2.Profile.Items or {})[best]~=nil, revBefore=state.Profile.Revision, revAfter=s2.Profile.Revision}
