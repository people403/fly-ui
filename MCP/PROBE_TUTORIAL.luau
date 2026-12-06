local out = {}
-- windows
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" then table.insert(out, "WIN") end
end
-- tutorial markers
local tut = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d.Name:find("Tutorial", 1, true) or d.Name:find("Marker", 1, true) then
		table.insert(tut, d.Name .. "[" .. d.ClassName .. "]")
	end
end
if #tut == 0 then
	local cam = workspace.CurrentCamera
	for _, d in ipairs(cam:GetDescendants()) do
		if d.Name:find("Tutorial", 1, true) then table.insert(tut, "CAM:" .. d.Name) end
	end
end
print("TUT_NAMES", table.concat(tut, "|") .. " || WINS=" .. #out)
-- text drawing probe
local d = Drawing.new("Text")
d.Text = "TestProbe|Name|Rarity"
d.Position = Vector2.new(50, 50)
d.TextScaled = true
d.TextColor3 = Color3.new(1, 1, 1)
d.BackgroundTransparency = 1
local props = {}
for _, k in ipairs({"Text", "Position", "Size", "TextScaled", "TextColor3", "BackgroundTransparency", "OutlineTransparency", "OutlineColor3", "Visible", "Font"}) do
	local ok, v = pcall(function() return d[k] end)
	table.insert(props, k .. "=" .. tostring(ok and v or "ERR"))
end
print("TEXTPROBE", table.concat(props, " "))
d:Remove()