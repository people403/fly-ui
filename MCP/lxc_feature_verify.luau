local g=getgenv()
local out={}
local function guardianStats()
  local total,off,hidden,ltm=0,0,0,0
  pcall(function()
    for _,m in ipairs(workspace:FindFirstChild("Guardians"):GetChildren()) do
      if m:IsA("Model") then
        total+=1
        local root=m:FindFirstChild("RootPart") or m.PrimaryPart
        if root then
          if root.Position.Y < -90000 then off+=1 end
          if root.LocalTransparencyModifier>0.9 then ltm+=1 end
          local p=root:FindFirstChildWhichIsA("BasePart",true) or root
          if p and p.LocalTransparencyModifier>0.9 then hidden+=1 end
        end
      end
    end
  end)
  return {total=total,offmap=off,hidden=hidden,ltm=ltm}
end
local function bossStats()
  local total,hidden=0,0
  pcall(function()
    local f=workspace:FindFirstChild("Camera") local b=f and f:FindFirstChild("BossSleepBodies")
    if b then for _,o in ipairs(b:GetDescendants()) do if o:IsA("BasePart") then total+=1 if o.LocalTransparencyModifier>0.9 or o.Transparency>0.9 then hidden+=1 end end end end
  end)
  return {total=total,hidden=hidden}
end
local function penStats()
  local total,hidden=0,0
  pcall(function()
    local bases=workspace:FindFirstChild("PetsGame"):FindFirstChild("Bases")
    for _,b in ipairs(bases:GetChildren()) do
      local o=b:GetAttribute("Owner")
      if o==gethui() and false then end
      if tostring(o)==tostring(game:GetService("Players").LocalPlayer.UserId) then
        for _,p in ipairs(b:GetDescendants()) do if p:IsA("BasePart") then total+=1 if p.LocalTransparencyModifier>0.9 then hidden+=1 end end end
      end
    end
  end)
  return {total=total,hidden=hidden}
end

g.LoopXCode_HardenToggle("AntiHit",true); task.wait(0.6)
out.antiOn={guards=guardianStats(),boss=bossStats(),active=g.LoopXCode_AntiHitActive}
g.LoopXCode_HardenToggle("AntiHit",false); task.wait(0.4)
out.antiOff={guards=guardianStats(),boss=bossStats(),active=g.LoopXCode_AntiHitActive}

g.LoopXCode_HardenToggle("HideYourPen",true); task.wait(0.4)
out.penOn=penStats(); out.penState=g.LoopXCode_PenState.hidden
g.LoopXCode_HardenToggle("HideYourPen",false); task.wait(0.4)
out.penOff=penStats(); out.penStateOff=g.LoopXCode_PenState.hidden

local lighting=game:GetService("Lighting")
out.perfBefore={shadows=lighting.GlobalShadows,on=g.LoopXCode_PerfState.on}
g.LoopXCode_HardenToggle("BoostPerformance",true); task.wait(0.3)
out.perfOn={shadows=lighting.GlobalShadows,on=g.LoopXCode_PerfState.on,saved=g.LoopXCode_PerfState.saved~=nil,water=workspace.Terrain and workspace.Terrain.WaterWaveSize or nil}
g.LoopXCode_HardenToggle("BoostPerformance",false); task.wait(0.3)
out.perfOff={shadows=lighting.GlobalShadows,on=g.LoopXCode_PerfState.on,saved=g.LoopXCode_PerfState.saved~=nil,water=workspace.Terrain and workspace.Terrain.WaterWaveSize or nil}

pcall(function() local ui=g.LoopXCode_UIWindow; if ui and ui.Closed then ui:Open() end ui:SelectTab(g.LoopXCode_FinderTab.Index) end)
out.finderTab=select(2,pcall(function() return g.LoopXCode_UIWindow.SelectedTab and g.LoopXCode_UIWindow.SelectedTab.Index end))
return out