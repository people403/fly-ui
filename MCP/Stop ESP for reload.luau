local g=(type(getgenv)=="function") and getgenv() or _G
local stop=g.LoopXCode_ESP_Stop
if type(stop)=="function" then pcall(stop) end
return "stopped"