
local p = game.Players.LocalPlayer
local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if not hrp then return "no hrp" end
local deck = p:GetAttribute("TreadmillSessionCFrame")
local start = hrp.CFrame
hrp.CFrame = start + Vector3.new(0, 0, 40)
task.wait(3)
local afterOff = { active = p:GetAttribute("SlashTreadmillActive"), dist = math.floor((hrp.Position - deck.Position).Magnitude) }
task.wait(6)
local afterWatch = { active = p:GetAttribute("SlashTreadmillActive"), dist = math.floor((hrp.Position - deck.Position).Magnitude), y = math.floor(hrp.Position.Y*10)/10 }
return { afterOff = afterOff, afterWatchdog = afterWatch, deck = tostring(deck.Position) }
