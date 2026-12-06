local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local out={rarity=tostring(S and S.Rarity),income=tostring(S and S.CustomIncome),enabled=tostring(S and S.Enabled),reel=tostring(S and S.ReelMode)}
return H:JSONEncode(out)