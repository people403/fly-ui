local g=getgenv()
local lp=game.Players.LocalPlayer
local hrp=lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
local pos=hrp and hrp.Position or Vector3.new()
local c=g.LoopXCode_AreaCenters and g.LoopXCode_AreaCenters.EnchantedForest
local s=g.LoopXCode_StealCfg or {}
local st=g.LoopXCode_Status or {}
local stats=g.LoopXCode_StealStats or {}
return {pos=tostring(pos),center=c and tostring(c) or 'nil',zone=s.Zone,enabled=s.Enabled,status=tostring(st.Text),total=stats.Total,done=stats.Done,failed=stats.Failed,weak=stats.Weak,lastFail=g.LoopXCode_LastCatchFailReason,lastResult=tostring(g.LoopXCode_LastLassoResult and g.LoopXCode_LastLassoResult.event),targets=#g.LoopXCode_TargetModels()}