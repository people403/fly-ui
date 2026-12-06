local H=game:GetService("HttpService")
local lp=game.Players.LocalPlayer
local remote=game.ReplicatedStorage.Remotes.PenPetAction
local function bag() local ok,r=pcall(function() return remote:InvokeServer("list") end) if ok and type(r)=="table" then return #(r.bag or {}) end return -1 end
local a=bag() task.wait(8) local b=bag()
return H:JSONEncode({before=a,after=b,capturing=tostring(lp:GetAttribute("Capturing")),carrying=tostring(lp:GetAttribute("Carrying"))})