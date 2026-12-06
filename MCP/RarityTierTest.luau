local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local out={}
S.CustomIncome=""
-- filter Epic: tier Epic lolos, lain ditolak
S.Rarity="Epic"
out.epic_on_epic=g.LoopXCode_MatchesFilter({tier="Epic",rarity="Common",income=1e6})
out.epic_on_legendary=g.LoopXCode_MatchesFilter({tier="Legendary",rarity="Legendary",income=1e6})
out.epic_on_mythic=g.LoopXCode_MatchesFilter({tier="Mythic",rarity="Common",income=1e6})
out.epic_on_commonattr=g.LoopXCode_MatchesFilter({tier="Epic",rarity="Common",income=1e6})
-- Any nerima semua
S.Rarity="Any"
out.any=g.LoopXCode_MatchesFilter({tier="Puppy" and "Common",rarity="Common",income=1})
-- bersihin
S.Rarity="Any" S.CustomIncome=""
return H:JSONEncode(out)