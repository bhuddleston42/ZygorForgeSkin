local _, ns = ...
ns.RegisterProfiles({
    title="Zygor Forge Skin", note="Only the skin switch transfers. Guide selection and progress stay in Zygor.",
    defaults={enabled=true}, account=true,
    read=function() return {enabled=not (ZygorForgeSkinDB and ZygorForgeSkinDB.disabled)} end,
    write=function(v) SlashCmdList.ZYGORFORGESKIN(v.enabled and "on" or "off") end,
    panel={{"enabled","Forge skin"}},
})
