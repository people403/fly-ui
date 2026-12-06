local H=game:GetService("HttpService")
local out={}
out.remotes={}
do local m=game.ReplicatedStorage.Remotes; for _,c in ipairs(m:GetChildren()) do out.remotes[#out.remotes+1]=c.Name end table.sort(out.remotes) end
out.LP=game.Players.LocalPlayer
out.attrs=out.LP and (function() local t={} for _,k in ipairs{"Offline","Training","TutorialStep","Carrying","Capturing","DummyTier"} do t[k]=tostring(out.LP:GetAttribute(k)) end return t end)()
do local ok,res=pcall(function() return game.ReplicatedStorage.Remotes.IndexClaim and "exists" or "missing" end) out.IndexClaim=res end
return H:JSONEncode(out)