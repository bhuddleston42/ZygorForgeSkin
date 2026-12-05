-- Add the companion where both addons are selected. A later deliberate edit
-- is respected, and new presets receive it on their first observed load.
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent",function()
    local sam=SimpleAddonManager
    local db=sam and sam.GetDb and sam:GetDb()
    if not db or not db.sets then return end
    ZygorForgeSkinDB=ZygorForgeSkinDB or {}
    local seen=ZygorForgeSkinDB.presets or {};ZygorForgeSkinDB.presets=seen
    for name,preset in pairs(db.sets)do
        local addons=preset.addons
        if addons and addons.ZygorGuidesViewerForever and (addons.ForeverForge or addons.ForeverForge_UI) and not seen[name] then
            seen[name]={before=addons.ZygorForgeSkin}
            addons.ZygorForgeSkin=true
        end
    end
end)
