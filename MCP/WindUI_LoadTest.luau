local H=game:GetService("HttpService")
local out={}
local ok, lib = pcall(function()
  return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
out.ok=ok
if ok and type(lib)=="table" then
  local keys={} for k,v in pairs(lib) do if type(v)=="function" then keys[#keys+1]=tostring(k) end end
  table.sort(keys)
  out.functions=keys
  getgenv().__TEST_WINDUI=lib
else
  out.err=tostring(lib)
end
return H:JSONEncode(out)