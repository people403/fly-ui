print("DIAGSTART")
local ok, err = pcall(function()
  local hui = (gethui and gethui()) or game:GetService("CoreGui")
  print("HUI", hui and hui:GetFullName() or "nil")
  local n = 0
  for _,d in ipairs(hui:GetDescendants()) do n += 1 end
  print("DESC", n)
end)
print("DIAGEND", ok, tostring(err))