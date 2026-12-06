local H=game:GetService("HttpService")
local out={screens={},handles={}}
for _,o in ipairs(gethui():GetChildren()) do if o:IsA("ScreenGui") then out.screens[#out.screens+1]=o.Name end end
for _,k in ipairs{"LoopXCode_StealCfg","LoopXCode_ApplyAutoSteal","LoopXCode_EquipBestSpeed","LoopXCode_HardenCfg","LoopXCode_HardenToggle","LoopXCode_ESPConfig","LoopXCode_SkipTutorial","LoopXCode_UIWindow"} do out.handles[k]=type(getgenv()[k]) end
return H:JSONEncode(out)