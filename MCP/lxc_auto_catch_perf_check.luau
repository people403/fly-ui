local g = getgenv()
local stats = game:GetService("Stats")
local function fps()
  local ok, v = pcall(function() return math.floor(stats.FrameRateManager.AverageFPS:GetValue()) end)
  return ok and v or -1
end
local before = fps()
local ms = g.LoopXCode_MountScan
local lastAtBefore = ms and ms.lastAt or -1
local antiBefore = g.LoopXCode_HardenCfg and g.LoopXCode_HardenCfg.AntiHit
g.LoopXCode_ApplyAutoSteal(true)
job.log("auto catch ON; fps before=" .. tostring(before) .. " lastScan=" .. tostring(lastAtBefore))
local samples = {}
for i = 1, 8 do
  task.wait(1)
  local s = g.LoopXCode_Status
  local st = g.LoopXCode_StealCfg
  local m = g.LoopXCode_MountScan
  samples[#samples + 1] = string.format("%ds fps=%d busy=%s mount=%s lastScan=%.2f status=%s", i, fps(), tostring(st and st.Busy), tostring(m and m.bestId), m and m.lastAt or -1, s and s.Text or "?")
  job.progress(samples[#samples])
end
g.LoopXCode_ApplyAutoSteal(false)
task.wait(0.4)
local after = fps()
local msAfter = g.LoopXCode_MountScan
local antiAfter = g.LoopXCode_HardenCfg and g.LoopXCode_HardenCfg.AntiHit
job.log("auto catch OFF; fps after=" .. tostring(after) .. " lastScan=" .. tostring(msAfter and msAfter.lastAt))
return { before = before, after = after, samples = samples, antiBefore = antiBefore, antiAfter = antiAfter, autoEnabled = g.LoopXCode_StealCfg and g.LoopXCode_StealCfg.Enabled, mountScans = (msAfter and msAfter.lastAt or -1) - lastAtBefore }