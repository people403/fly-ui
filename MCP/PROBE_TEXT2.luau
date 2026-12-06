local d = Drawing.new("Text")
d.Text = "TestProbe"
local out = {}
local props = {"Text","TextBounds","Position","Size","Font","TextScaled","Scale","TextColor3","TextOpacity","BackgroundTransparency","BackgroundColor3","OutlineTransparency","OutlineColor3","OutlineColor","TextStrokeTransparency","TextStrokeColor3","FontFace","SizeScale","LineHeight","ClipsDescendants","AlwaysOnTop","Visible","ZIndex","LocalTransparencyModifier","TextXAlignment","TextYAlignment","BorderTransparency","BorderColor3","Filled"}
for _, k in ipairs(props) do
	local okr, vr = pcall(function() return d[k] end)
	local okw, ew = pcall(function() d[k] = true end)
	table.insert(out, k .. "[r:" .. (okr and tostring(vr) or "ERR") .. ",w:" .. (okw and "ok" or "ERR") .. "]")
end
print("TEXTRO5", table.concat(out, " "))
d:Remove()