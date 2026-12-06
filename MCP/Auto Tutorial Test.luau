
local HttpService = game:GetService("HttpService")
local test = getgenv and getgenv().LoopXCode_AutoTutorial_RunTest
if type(test) ~= "function" then
    error("Auto Tutorial test hook is not installed")
end
job.log("starting Auto Tutorial test")
local report = test(12)
job.progress("step " .. tostring(report.beforeStep) .. " -> " .. tostring(report.afterStep))
job.log("passed=" .. tostring(report.passed) .. " elapsed=" .. tostring(report.elapsed))
return HttpService:JSONEncode(report)
