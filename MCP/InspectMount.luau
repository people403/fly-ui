local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local ok,r=pcall(function() return game.ReplicatedStorage.Remotes.PenPetAction:InvokeServer("list") end)
local sample=nil
if ok and type(r)=="table" then sample=(r.bag or {})[1] end
return H:JSONEncode({mount=tostring(lp:GetAttribute("Mount")),sample=sample,ok=ok})