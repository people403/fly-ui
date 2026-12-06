local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local function parent() local ok,r=pcall(function() return gethui and gethui() or game:GetService("CoreGui") end) if ok and r then return r end return lp:WaitForChild("PlayerGui") end
local screen for _,o in ipairs(parent():GetChildren()) do if o:IsA("ScreenGui") and o.Name=="WindUI" then local n=0 for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and d.Visible then n+=1 end end if n>50 then screen=o end end end
local btn
for _,d in ipairs(screen:GetDescendants()) do if d:IsA("TextLabel") and d.Text=="Auto Equip Best Speed" and d.Parent and d.Parent:IsA("GuiButton") then local ok,cs=pcall(function() return getconnections(d.Parent.MouseButton1Click) end) if ok and #cs>0 then btn=d.Parent break end end end
if not btn then return H:JSONEncode({err="no toggle"}) end
local PC=require(game.ReplicatedStorage.Module.PetConfig)
local ok,list=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end)
local best,bestSpeed=nil,-1
if ok and type(list)=="table" then local function consider(pet) if type(pet)=="table" and pet.name then local c=PC.Get(pet.name) local s=c and tonumber(c.Speed) or 0 if s>bestSpeed then bestSpeed=s best=pet.name end end end for _,p in ipairs(list.pen or {}) do consider(p) end for _,p in ipairs(list.bag or {}) do consider(p) end end
local before=tostring(lp:GetAttribute("Mount"))
firesignal(btn.MouseButton1Click)
task.wait(2)
return H:JSONEncode({best=best,bestSpeed=bestSpeed,before=before,after=tostring(lp:GetAttribute("Mount")),btn=btn.ClassName})