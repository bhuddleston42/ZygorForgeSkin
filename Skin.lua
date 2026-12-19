local _,ns=...
ns.VERSION="1.1.1"
local queued,applying,overlay,base,main=false,false
local hooked=setmetatable({}, {__mode="k"})
local function media() return ForeverForge and ForeverForge.Media end
local function look()
    local m=media()
    if not m then return end
    local config=ForeverForge.Config
    if config and C_AddOns and C_AddOns.IsAddOnLoaded("ForeverForge_UI") then
        local ok,key=pcall(function()return config:GetStore("ui"):Get("look","suite")end)
        if ok and m.skins and m.skins[key] then return key end
    end
    return m.look
end
local function enabled()
    return not (ZygorForgeSkinDB and ZygorForgeSkinDB.disabled) and media()
        and ZygorGuidesViewer and ZygorGuidesViewer.CurrentSkinStyle
end
local function copy(c,a)
    return {c[1],c[2],c[3],a or c[4] or 1}
end
local function palette()
    local m=media()
    local p=m:Palette(look())
    return p,copy(p.accent or {1,.82,0,1}),copy(p.panel or {0,0,0,1},.9)
end
local plain={bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",
    edgeSize=1,tile=false,insets={left=1,right=1,top=1,bottom=1}}
local clear={bgFile="Interface\\Buttons\\WHITE8X8",edgeSize=0,insets={left=0,right=0,top=0,bottom=0}}
local transparent={0,0,0,0}
local function makeStyle(original)
    local p,gold,dark=palette()
    local header=copy(p.header or dark,.94)
    local edge=copy(p.divider or p.border or gold,.8)
    local style={
        WindowBackdrop=clear,WindowBackdropColor=transparent,WindowBackdropBorderColor=transparent,
        WindowBottomBackdrop=clear,WindowBottomBackdropColor=transparent,WindowBottomBackdropBorderColor=transparent,
        Backdrop=plain,BackdropColor=dark,BackdropBorderColor=edge,
        StepBackdrop=clear,StepBackdropColor=copy(dark,.18),StepBackdropBorderColor=transparent,
        StepBorderBackdrop=clear,StepBackdropPersistentBorder=true,
        SystemBarBackdropColor=header,SystemBarBackdropBorderColor=edge,
        TabBackdrop=clear,TabBackdropColor=transparent,TabsBackdrop=plain,
        TabsBackdropActive=header,TabsBackdropInactive=copy(dark,.8),
        TabsContainerBackdropActive=header,TabsContainerBackdropInactive=dark,TabsBorderColor=edge,
        TabsTextColor=copy(p.textBright or {1,1,1,1}),TabsTextColorOver=gold,
        MainBackdrop=plain,MainBackdropColor=dark,MainBackdropBorderColor=edge,
        FloatMenuBackdrop=plain,FloatMenuBackdropColor=copy(dark,.98),FloatMenuBackdropBorderColor=edge,
        FloatMenuSmallBackdrop=plain,FloatMenuSmallBackdropColor=copy(dark,.98),FloatMenuSmallBackdropBorderColor=edge,
        ButtonBackdrop1=plain,ButtonColor1=header,ButtonBorderColor1=edge,
        ButtonHighlightColor1=copy(gold,.18),ButtonTextColor1Out=copy(p.textBright or {1,1,1,1}),
        ButtonTextColor1Over=gold,
        ProgressBarBackdropColor=copy(dark,.9),ProgressBarCapsColor=dark,
        StepPaddingWidth=5,StepPaddingTop=3,StepPaddingBottom=3,
    }
    -- The inherited id, GetDir and all icon/font/behavior properties stay with
    -- the actual selected Zygor style. No custom skin ID enters saved profiles.
    return setmetatable(style,{__index=original})
end
local function hideDecoration()
    if not main then return end
    if main.panel then main.panel:Hide() end
    if main.header then main.header:Hide() end
    if main.title then main.title:Hide() end
    if main.logoHidden and main.frame.Controls and main.frame.Controls.Logo then
        if main.logoWasShown then main.frame.Controls.Logo:Show() end
        main.logoHidden=nil
    end
end
local function decorate(frame)
    if not enabled() then hideDecoration();return end
    local m=media()
    if not frame.Border or not m.CreatePanel then return end
    if not main or main.frame~=frame then main={frame=frame} end
    local selected=look()
    if not main.panel or main.look~=selected then
        if main.panel then main.panel:Hide() end
        local panel=CreateFrame("Frame",nil,frame.Border,"BackdropTemplate")
        panel:SetPoint("TOPLEFT",frame.Border,"TOPLEFT",-3,3)
        panel:SetPoint("BOTTOMRIGHT",frame.Border,"BOTTOMRIGHT",3,-3)
        panel:SetFrameLevel(frame.Border:GetFrameLevel())
        panel:EnableMouse(false)
        m:CreatePanel(panel,"hud",nil,selected)
        main.panel,main.look=panel,selected
    end
    local _,gold,dark=palette()
    if m.SetPanelFillColor then m:SetPanelFillColor(main.panel,copy(dark,.9),true) end
    -- Keep ForeverForge's native border shading; a flat accent tint turns
    -- its weathered trim into a much brighter yellow outline.
    main.panel:Show()
    local bar=frame.Border.TitleBar
    if bar then
        if not main.title then
            main.header=CreateFrame("Frame",nil,frame)
            main.header:SetAllPoints(bar)
            main.header:EnableMouse(false)
            main.title=main.header:CreateFontString(nil,"OVERLAY","GameFontNormal")
            main.title:SetPoint("CENTER",main.header,"CENTER",0,-1)
        end
        main.header:SetFrameLevel(math.max(bar:GetFrameLevel(),main.panel:GetFrameLevel())+8)
        main.header:Show()
        if m.ApplyFont then m:ApplyFont(main.title,"display",15,nil,selected) else main.title:SetFontObject(GameFontNormalLarge) end
        main.title:SetText("ZYGOR")
        main.title:SetTextColor(unpack(gold));main.title:Show()
        local logo=frame.Controls and frame.Controls.Logo
        if logo then
            if not main.logoHidden then main.logoWasShown=logo:IsShown() end
            logo:Hide();main.logoHidden=true
        end
    end
end
local function apply()
    if applying then return end
    if InCombatLockdown and InCombatLockdown() then return end
    local z=ZygorGuidesViewer
    if not enabled() then
        if z and overlay and z.CurrentSkinStyle==overlay then
            z.CurrentSkinStyle=base
            if z.Frame and z.Frame.ApplySkin then z.Frame:ApplySkin() end
            if z.SendMessage then z:SendMessage("SKIN_UPDATED") end
        end
        overlay,base=nil,nil;ns.active=false;hideDecoration();return
    end
    if not z.Frame or not z.Frame.ApplySkin then return end
    applying=true
    base=z.CurrentSkinStyle==overlay and base or z.CurrentSkinStyle
    overlay=makeStyle(base)
    z.CurrentSkinStyle=overlay
    if not hooked[z.Frame] then
        hooked[z.Frame]=true
        hooksecurefunc(z.Frame,"ApplySkin",function(self)decorate(self)end)
    end
    z.Frame:ApplySkin()
    decorate(z.Frame)
    if z.SendMessage then z:SendMessage("SKIN_UPDATED") end
    applying=false
    ns.active=true
end
local function queue()
    if queued or applying then return end
    queued=true
    C_Timer.After(0,function()queued=false;apply()end)
end
local function install()
    ZygorForgeSkinDB=ZygorForgeSkinDB or {}
    local z,m=ZygorGuidesViewer,media()
    if z and not hooked[z] and z.SetSkin then
        hooked[z]=true
        hooksecurefunc(z,"SetSkin",queue)
        if z.AddMessageHandler then z:AddMessageHandler("SKIN_UPDATED",queue) end
    end
    if m and not hooked[m] then
        hooked[m]=true
        for _,key in ipairs({"ApplyLook","ApplyContrast"})do
            if type(m[key])=="function" then hooksecurefunc(m,key,queue) end
        end
    end
    queue()
end
local function command(input)
    ZygorForgeSkinDB=ZygorForgeSkinDB or {}
    local value=(input or ""):lower():match("^%s*(.-)%s*$")
    if value=="off" then ZygorForgeSkinDB.disabled=true
    elseif value=="on" then ZygorForgeSkinDB.disabled=nil
    else ZygorForgeSkinDB.disabled=not ZygorForgeSkinDB.disabled end
    queue()
    print("|cffffd100Zygor Forge Skin|r: "..(ZygorForgeSkinDB.disabled and "off" or "on (requires ForeverForge and Zygor)"))
end
SLASH_ZYGORFORGESKIN1="/zgforge"
SlashCmdList.ZYGORFORGESKIN=command
local broker=LibStub and LibStub("LibDataBroker-1.1",true)
if broker then broker:NewDataObject("Zygor Forge Skin",{
    type="launcher",label="Zygor Forge Skin",icon="Interface\\Icons\\INV_Misc_Book_09",
    OnClick=function(_,button)
        if button=="RightButton" then
            if ZygorGuidesViewer and ZygorGuidesViewer.OpenOptions then ZygorGuidesViewer:OpenOptions() end
        else command("") end
    end,
    OnTooltipShow=function(t)
        if not t.NumLines or t:NumLines()==0 then t:AddLine("Zygor Forge Skin") end
        local disabled=ZygorForgeSkinDB and ZygorForgeSkinDB.disabled
        if disabled then t:AddLine("Styling off",.8,.85,.9)
        elseif not media() then t:AddLine("Waiting for ForeverForge",1,.75,.3)
        elseif not enabled() then t:AddLine("Waiting for Zygor",1,.75,.3)
        elseif ns.active and ZygorGuidesViewer.CurrentSkinStyle==overlay then t:AddLine("Styling on",.55,1,.55)
        elseif InCombatLockdown and InCombatLockdown() then t:AddLine("Styling updates after combat",1,.75,.3)
        else t:AddLine("Applying styling…",.8,.85,.9) end
        t:AddLine("Left-click: toggle ForeverForge styling",1,1,1)
        if ZygorGuidesViewer and ZygorGuidesViewer.OpenOptions then t:AddLine("Right-click: Zygor options",1,1,1) end
    end,
})end
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED");events:RegisterEvent("PLAYER_LOGIN");events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent",install)
install()

-- BEGIN STEWARD SHORT COMMANDS 20261203
do
    local specs = {{target="ZYGORFORGESKIN",aliases={"/zs","/zfs"},label="Zygor Forge Skin",fallback="/zgforge"}}
    local function occupied(alias)
        local upper=alias:upper()
        for _,name in ipairs({"hash_SlashCmdList","hash_EmoteTokenList","hash_ChatTypeInfoList"}) do
            local cache=_G[name]
            if type(cache)=="table" and cache[upper]~=nil then return true end
        end
        -- Pending addon aliases and native secure/emote aliases may not yet
        -- have been imported into the client's dispatch caches.
        for name,value in pairs(_G) do
            if type(name)=="string" and (name:match("^SLASH_") or name:match("^EMOTE%d+_CMD%d+$"))
                and type(value)=="string" and not (issecretvalue and issecretvalue(value))
                and value:lower()==alias then return true end
        end
        return false
    end
    local done=false
    local function register()
        if done then return end
        done=true
        for _,spec in ipairs(specs) do
            local handler=SlashCmdList[spec.target]
            if type(handler)~="function" and type(hash_SlashCmdList)=="table" then
                handler=hash_SlashCmdList[spec.fallback:upper()]
            end
            -- An intentionally inactive companion must stay inactive.
            if type(handler)=="function" then
                local key="STEWARD_SHORT_"..spec.target
                local index,first=1,nil
                for _,alias in ipairs(spec.aliases) do
                    if not occupied(alias) then
                        _G["SLASH_"..key..index]=alias
                        first=first or alias;index=index+1
                    end
                end
                if first then
                    -- Globals precede the handler: native SlashCmdList may
                    -- import aliases immediately through its metatable.
                    SlashCmdList[key]=handler
                    if spec.chosen then spec.chosen(first) end
                elseif #spec.fallback>4 then
                    print(spec.label..": short commands are in use; use "..spec.fallback..".")
                end
            end
        end
    end
    local frame=CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:SetScript("OnEvent",function(self)
        self:UnregisterEvent("PLAYER_LOGIN")
        C_Timer.After(0,register)
    end)
    if IsLoggedIn and IsLoggedIn() then C_Timer.After(0,register) end
end
-- END STEWARD SHORT COMMANDS 20261203

