local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer local out={attrs={},training=nil}
for k,v in pairs(lp:GetAttributes()) do if tostring(k):lower():find("train") then out.attrs[k]=tostring(v) end end
out.training=lp:GetAttribute("Training") out.tut=lp:GetAttribute("TutorialStep") out.id=lp:GetAttribute("TrainTapId") out.untilT=lp:GetAttribute("TrainTapUntil")
out.serverTime=workspace:GetServerTimeNow()
return H:JSONEncode(out)