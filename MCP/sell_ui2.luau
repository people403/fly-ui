
local p=game.Players.LocalPlayer
local VIM=game:GetService("VirtualInputManager")
local inv=p.PlayerGui.SlashInventory.HotBarUi.Inventory
local function click(gui)
  local pos=gui.AbsolutePosition+gui.AbsoluteSize/2
  VIM:SendMouseButtonEvent(pos.X,pos.Y,0,true,game,1)
  task.wait(0.06)
  VIM:SendMouseButtonEvent(pos.X,pos.Y,0,false,game,1)
  task.wait(0.5)
end
if not inv.Visible then
  VIM:SendKeyEvent(true, Enum.KeyCode.Backquote, false, game)
  task.wait(0.06)
  VIM:SendKeyEvent(false, Enum.KeyCode.Backquote, false, game)
  task.wait(0.9)
end
local before=inv.InventoryCapacity.Text
job.progress({stage="opened", cap=before})
click(inv.Sell)
local afterMode=inv.Sell.Title.Text
job.progress({stage="sellMode", text=afterMode})
local sf=inv.ScrollingFrame
local card
for _,c in ipairs(sf:GetChildren()) do if c:IsA("Frame") and string.find(c.Name,"-") then card=c break end end
local sel
if card then
  local cont=card:FindFirstChild("Container")
  click(cont)
  sel=card:FindFirstChild("SellSelected") and card.SellSelected.Visible
end
job.progress({stage="selected", sel=tostring(sel), text=inv.Sell.Title.Text})
click(inv.Sell)
task.wait(2.5)
return {before=before, after=inv.InventoryCapacity.Text, modeText=afterMode, selected=sel, card=card and card.Name}
