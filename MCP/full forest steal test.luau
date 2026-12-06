local lp=game.Players.LocalPlayer
local R=game:GetService('ReplicatedStorage'):FindFirstChild('Remotes')
local L=R:FindFirstChild('Lasso')
local dz=game:GetService('ReplicatedStorage'):FindFirstChild('DangerZones')
local safe=dz:GetAttribute('SafeCFrame').Position
local ch=lp.Character local hum=ch:FindFirstChildOfClass('Humanoid') local root=ch:FindFirstChild('HumanoidRootPart')
local log={}
local ev={}
local conns={}
conns[#conns+1]=L.State.OnClientEvent:Connect(function(k,d) table.insert(ev,tostring(k)..(type(d)=='table' and (' uid='..tostring(d.Uid)) or '')) end)
conns[#conns+1]=L.Result.OnClientEvent:Connect(function(k,d) table.insert(ev,'Result:'..tostring(k)) end)
local function eggByUid(u)
 for _,area in ipairs(Workspace.Map.Areas:GetChildren()) do local n=area:FindFirstChild('Nests') if n then for _,nest in ipairs(n:GetChildren()) do local e=nest:FindFirstChild('GeneratedEgg') if e and tostring(e:GetAttribute('EggUid'))==tostring(u) then return e end end end end
 for _,m in ipairs(Workspace.DraggedEggs:GetChildren()) do if tostring(m:GetAttribute('EggUid'))==tostring(u) then return m end end
 return nil
end
-- pick Forest egg
local area=Workspace.Map.Areas:FindFirstChild('Forest') local nests=area:FindFirstChild('Nests') local egg
for _,nest in ipairs(nests:GetChildren()) do local e=nest:FindFirstChild('GeneratedEgg') if e and e:GetAttribute('IsEgg')==true and tonumber(e:GetAttribute('LassoedBy'))==0 then egg=e break end end
if not egg then return {error='no free forest egg'} end
local part=egg.PrimaryPart or egg:FindFirstChildWhichIsA('BasePart',true)
local uid=egg:GetAttribute('EggUid')
root.CFrame=CFrame.new(part.Position+Vector3.new(0,3,6))
task.wait(0.25)
local base=tonumber(lp:GetAttribute('EggSlotsFree'))
L.Throw:FireServer(uid)
local t0=os.clock() local lastTap=0 local taps=0
while os.clock()-t0<10 do
 local st=lp:GetAttribute('LassoState')
 local e=eggByUid(uid)
 local prog=e and tonumber(e:GetAttribute('LassoProgress')) or nil
 job.progress('reel st='..tostring(st)..' prog='..tostring(prog)..' taps='..taps)
 if lp:GetAttribute('IsCarryingEgg')==true or st=='Dragging' then table.insert(log,'carry@'..string.format('%.2f',os.clock()-t0)) break end
 if st=='Idle' and os.clock()-t0>0.7 then table.insert(log,'snapped/idle@'..string.format('%.2f',os.clock()-t0)) break end
 if prog and prog>=0.985 then table.insert(log,'prog99@'..string.format('%.2f',os.clock()-t0)) break end
 if os.clock()-lastTap>=0.105 then lastTap=os.clock() taps=taps+1 L.Reel:FireServer() end
 task.wait(0.02)
end
table.insert(log,'reelDone taps='..taps..' state='..tostring(lp:GetAttribute('LassoState'))..' carry='..tostring(lp:GetAttribute('IsCarryingEgg')))
-- extraction, cframe step at guard+30
local speed=94
local last=os.clock() local t1=os.clock()
while os.clock()-t1<20 do
 local now=os.clock() local dt=math.min(0.06,now-last) last=now
 local slots=tonumber(lp:GetAttribute('EggSlotsFree'))
 if slots and base and slots<base then table.insert(log,'DELIVERED slots='..slots..'@'..string.format('%.2f',now-t1)) break end
 local carry=lp:GetAttribute('IsCarryingEgg')
 if carry~=true and now-t1>0.35 then table.insert(log,'lost carry@'..string.format('%.2f',now-t1)) break end
 local cur=root.Position
 local dx,dzp=safe.X-cur.X,safe.Z-cur.Z
 local d=math.sqrt(dx*dx+dzp*dzp)
 if d>0.5 then local s=math.min(speed*dt,d) root.CFrame=CFrame.new(cur+Vector3.new(dx/d,0,dzp/d)*s) end
 local e=eggByUid(uid)
 local ep=e and (e.PrimaryPart and e.PrimaryPart.Position or e:GetPivot().Position)
 job.progress('run z='..math.floor(root.Position.Z)..' d='..math.floor(d)..' carry='..tostring(carry)..' eggz='..(ep and math.floor(ep.Z) or -1)..' slots='..tostring(slots))
 task.wait(0.02)
end
for _,c in ipairs(conns) do c:Disconnect() end
return {uid=uid,log=log,events=ev,finalSlots=lp:GetAttribute('EggSlotsFree'),state=lp:GetAttribute('LassoState'),carry=lp:GetAttribute('IsCarryingEgg'),guardHit=lp:GetAttribute('GuardHit')}