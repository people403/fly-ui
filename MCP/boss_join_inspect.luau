local rs = game:GetService('ReplicatedStorage')
local req = rs.SlashGameplay.ZoneBossRequest
local ok, res = pcall(function() return req:InvokeServer('Join') end)
if not ok or type(res) ~= 'table' then return { ok = ok, res = tostring(res) } end
local function flat(t, depth)
  if depth > 3 or type(t) ~= 'table' then return tostring(t) end
  local out = {}
  for k, v in pairs(t) do
    out[#out + 1] = tostring(k) .. '=' .. flat(v, depth + 1)
  end
  return table.concat(out, ' | ')
end
return { ok = ok, res = flat(res, 0) }
