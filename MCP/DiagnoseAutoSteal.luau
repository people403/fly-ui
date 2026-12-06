local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local out={attrs={}}
for _,k in ipairs{"BagPets","PenCount","PenSlots","Carrying","Capturing","Lasso","LassoTarget","CaptureTarget","TutorialStep","Training"} do out.attrs[k]=tostring(lp:GetAttribute(k)) end
out.wild={}
local wf=workspace:FindFirstChild("WildPets")
if wf then out.wild.count=#wf:GetChildren() for _,m in ipairs(wf:GetChildren()) do if #out.wild.sample<8 then out.wild.sample[#out.wild.sample+1]={name=tostring(m:GetAttribute("PetName")),rarity=tostring(m:GetAttribute("Rarity")),kg=tostring(m:GetAttribute("Kg")),cap=tostring(m:GetAttribute("CapturedBy")),desp=tostring(m:GetAttribute("Despawning"))} end end end
local ok,list=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end) if ok and type(list)=="table" then out.bag=type(list.bag)=="table" and #list.bag or -1 out.pen=type(list.pen)=="table" and #list.pen or -1 end
return H:JSONEncode(out)