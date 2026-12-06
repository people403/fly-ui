
local HttpService = game:GetService("HttpService")
local api = getgenv and getgenv().LoopXCode_AutoTutorial
if type(api) ~= "table" then error("Auto Tutorial API missing") end
local lp = game.Players.LocalPlayer

local origStep = lp:GetAttribute("TutorialStep")
local origDone = lp:GetAttribute("TutorialDone")
job.log("original step=" .. tostring(origStep) .. " done=" .. tostring(origDone))

-- stop any old loop first, then prove the toggle actually flips
api.Stop()
job.log("after Stop running=" .. tostring(api.Running))
local started = api.Start()
job.log("after Start running=" .. tostring(api.Running) .. " started=" .. tostring(started))

-- simulate a fresh tutorial locally; server-owned attrs are restored at the end
lp:SetAttribute("TutorialStep", 1)
lp:SetAttribute("TutorialDone", false)
job.log("injected step=1 done=false for the test")

local beforeEvents = #api.Events
local report = api.RunTest(6)
local newEvents = {}
for i = beforeEvents + 1, #api.Events do
  table.insert(newEvents, api.Events[i])
end

-- restore the real saved state no matter what happened
lp:SetAttribute("TutorialStep", origStep)
lp:SetAttribute("TutorialDone", origDone)
job.log("restored step=" .. tostring(lp:GetAttribute("TutorialStep")) .. " done=" .. tostring(lp:GetAttribute("TutorialDone")))

return HttpService:JSONEncode({
  report = report,
  eventsDuringTest = newEvents,
  runningAfter = api.Running,
  restored = { step = lp:GetAttribute("TutorialStep"), done = lp:GetAttribute("TutorialDone") }
})
