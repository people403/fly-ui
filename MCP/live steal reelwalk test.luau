local lp=game.Players.LocalPlayer
local R=game:GetService('ReplicatedStorage'):FindFirstChild('Remotes') local L=R:FindFirstChild('Lasso')
local dz=game:GetService('ReplicatedStorage'):FindFirstChild('DangerZones')
local safe=dz:GetAttribute('SafeCFrame').Position
local ch=lp.Character local hum=ch:FindFirstChildOfClass('Humanoid') local root=ch:FindFirstChild('HumanoidRootPart')
local uid=31328
local log={}
local function eggByUid(u)
 for _,area in ipairs(Workspace.Map.Areas:GetChildren()) do local n=area:FindFirstChild('Nests') if n then for _,nest in ipairs(n:GetChildren()) do local e=nest:FindFirstChild('GeneratedEgg') if e and tostring(e:GetAttribute('EggUid'))==tostring(u) then return e end end end end
 for _,m in ipairs(Workspace.DraggedEggs:GetChildren()) do if tostring(m:GetAttribute('EggUid'))==tostring(u) then return m end end
 return nil
end
local base=tonumber(lp:GetAttribute('EggSlotsFree'))
local t0=os.clock() local lastTap=0 local taps=0
while os.clock()-t0<12 do
 local st=lp:GetAttribute('LassoState')
 local e=eggByUid(uid)
 local prog=e and tonumber(e:GetAttribute('LassoProgress')) or nil
 if lp:GetAttribute('IsCarryingEgg')==true or st=='Dragging' then table.insert(log,'carry@'..string.format('%.2f',os.clock()-t0)) break end
 if st~='Struggling' then table.insert(log,'state='..tostring(st)..'@'..string.format('%.2f',os.clock()-t0)) if st=='Idle' then break end end
 if prog and prog>=0.985 then table.insert(log,'prog99@'..string.format('%.2f',os.clock()-t0)) break end
 if os.clock()-lastTap>=0.105 then lastTap=os.clock() taps=taps+1 L.Reel:FireServer() end
 task.wait(0.02)
end
table.insert(log,'taps='..taps..' prog='..tostring(eggByUid(uid) and eggByUid(uid):GetAttribute('LassoProgress')))
-- extraction at normal server speed
local walkBase=tonumber(lp:GetAttribute('EggSlotsFree'))
local target=Vector3.new(safe.X,root.Position.Y,safe.Z)
hum:MoveTo(target)
local t1=os.clock()
while os.clock()-t1<25 do
 local slots=tonumber(lp:GetAttribute('EggSlotsFree'))
 if slots and slots<walkBase then table.insert(log,'DELIVERED slots='..slots..'@'..string.format('%.2f',os.clock()-t1)) break end
 if lp:GetAttribute('IsCarryingEgg')~=true and os.clock()-t1>1 then table.insert(log,'lost carry@'..string.format('%.2f',os.clock()-t1)) break end
 if math.floor((os.clock()-t1)*5)%10==0 then local e=eggByUid(uid) if e then local p=e.PrimaryPart and e.PrimaryPart.Position or e:GetPivot().Position table.insert(log,string.format('z=%d eggz=%d',math.floor(root.Position.Z),math.floor(p.Z))) end end
 task.wait(0.05)
end
hum:MoveTo(root.Position)
return {log=log,finalSlots=lp:GetAttribute('EggSlotsFree'),state=lp:GetAttribute('LassoState'),carry=lp:GetAttribute('IsCarryingEgg')}