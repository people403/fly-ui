local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local out={}
-- test 1: rarity filter asli
S.Rarity="Mythic" S.CustomIncome=""
out.mythic_low=g.LoopXCode_MatchesFilter({rarity="Common",tier="Divine",income=1e6})
out.mythic_high=g.LoopXCode_MatchesFilter({rarity="Mythic",tier="Common",income=1e6})
out.secret_on_mythic=(function() S.Rarity="Secret" local a=g.LoopXCode_MatchesFilter({rarity="Mythic",tier="Celestial",income=1e6}) S.Rarity="Mythic" return a end)()
-- test 2: ketik 5k ke TextBox Min Income
local box
for _,o in ipairs(gethui():GetDescendants()) do if o:IsA("TextBox") and tostring(o.PlaceholderText):find("5k",1,true) then box=o break end end
out.foundBox=box~=nil
if box then box.Text="5k" task.wait(0.1) end
out.incomeAfterTyping=tostring(S.CustomIncome)
out.parseAfter=g.LoopXCode_ParseIncome(S.CustomIncome)
-- bersihin
if box then box.Text="" end S.CustomIncome="" S.Rarity="Any"
return H:JSONEncode(out)