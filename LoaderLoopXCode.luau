-- ====================================
-- LoopXCode - SCRIPT LOADER
-- ====================================

local SCRIPT_URL = "github.com/LoopXCodeReal/CatchAPetAndRideIt/blob/add-local-storage-todo-app/main.lua"

local success, err = pcall(function()
    local source = game:HttpGet(SCRIPT_URL)
    local script = loadstring(source)

    assert(script, "Failed to compile script")

    script()
end)

if not success then
    warn("[Elena Hub] Loader Error: " .. tostring(err))
end