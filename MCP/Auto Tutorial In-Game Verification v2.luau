
local HttpService = game:GetService("HttpService")
local api = getgenv and getgenv().LoopXCode_AutoTutorial
local selfTest = getgenv and getgenv().LoopXCode_AutoTutorial_SelfTest
if type(api) ~= "table" or type(selfTest) ~= "function" then error("Auto Tutorial API missing") end
local lp = game.Players.LocalPlayer
local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
local gui = parent:FindFirstChild("LoopXCodeUI")
local status = gui and gui:FindFirstChild("LoopXCode_AutoTutorial_Status")

local origStep = lp:GetAttribute("TutorialStep")
local origDone = lp:GetAttribute("TutorialDone")
job.log("original step=" .. tostring(origStep) .. " done=" .. tostring(origDone))

local rawProbe = selfTest()
job.log("probe accepted=" .. tostring(rawProbe.accepted) .. " response=" .. tostring(rawProbe.response))

api.Stop()
local started = api.Start()
lp:SetAttribute("TutorialStep", 1)
lp:SetAttribute("TutorialDone", false)
job.log("injected step=1; start=" .. tostring(started) .. " running=" .. tostring(api.Running))

local beforeEvents = #api.Events
local report = api.RunTest(6)
local newEvents = {}
for i = beforeEvents + 1, #api.Events do table.insert(newEvents, api.Events[i]) end

local statusDuring = status and status.Text or nil
lp:SetAttribute("TutorialStep", origStep)
lp:SetAttribute("TutorialDone", origDone)
api.Stop()
job.log("restored step=" .. tostring(lp:GetAttribute("TutorialStep")) .. " done=" .. tostring(lp:GetAttribute("TutorialDone")))

return HttpService:JSONEncode({
  rawProbe = rawProbe,
  report = report,
  eventsDuringTest = newEvents,
  statusDuring = statusDuring,
  runningAfter = api.Running,
  restored = { step = lp:GetAttribute("TutorialStep"), done = lp:GetAttribute("TutorialDone") }
})
