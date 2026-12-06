
local rs=game:GetService("ReplicatedStorage")
local rem=rs.SlashInventory.Remotes.Request
local captured={}
local orig=hookfunction(rem.FireServer, function(self, payload)
  table.insert(captured, payload)
  return orig(self, payload)
end)
local inv=game.Players.LocalPlayer.PlayerGui.SlashInventory.HotBarUi.Inventory
local sell=inv.Sell
local sf=inv.ScrollingFrame
local card
for _,c in ipairs(sf:GetChildren()) do if c:IsA("Frame") and string.find(c.Name,"-") then card=c break end end
job.progress({stage="sellMode"})
firesignal(sell.Activated)
task.wait(0.8)
job.progress({stage="select", sellText=sell.Title.Text})
local container=card:FindFirstChild("Container")
firesignal(container.Activated)
task.wait(0.8)
job.progress({stage="confirm", sellText=sell.Title.Text})
firesignal(sell.Activated)
task.wait(2.5)
hookfunction(rem.FireServer, orig)
local flat={}
for i,p in ipairs(captured) do
  local t={}
  if type(p)=="table" then for k,v in pairs(p) do
    if type(v)=="table" then local inner={} for k2,v2 in pairs(v) do inner[#inner+1]=tostring(k2).."="..tostring(v2) end t[k]=table.concat(inner,",")
    else t[k]=tostring(v) end
  end else t[1]=tostring(p) end
  flat[i]=t
end
return {count=#captured, captured=flat, sellText=sell.Title.Text}
