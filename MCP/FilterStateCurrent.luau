local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage")
local out={rarity=tostring(S.Rarity),income=tostring(S.CustomIncome),parse5k=g.LoopXCode_ParseIncome("5k"),parse50K=g.LoopXCode_ParseIncome("50K"),all=g.LoopXCode_AllRarities}
return H:JSONEncode(out)