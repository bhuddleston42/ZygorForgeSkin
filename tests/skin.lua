local source=assert(arg[1]);local timers,frames,checks={},{},0
local function check(ok,why)assert(ok,why);checks=checks+1 end
local function noop()end
local function widget()
    local w={shown=true,scripts={},points={}}
    function w:SetPoint(...)self.points[#self.points+1]={...}end
    function w:SetAllPoints(target)self.allPoints=target end
    function w:SetFrameLevel(v)self.level=v end
    function w:GetFrameLevel()return self.level or 3 end
    function w:EnableMouse(v)self.mouse=v end
    function w:Show()self.shown=true end
    function w:Hide()self.shown=false end
    function w:IsShown()return self.shown end
    function w:SetText(v)assert(self.font or self.fontObject,"Font not set before text");self.text=v end
    function w:SetTextColor(...)self.color={...}end
    function w:SetFontObject(v)self.fontObject=v end
    function w:CreateFontString(_,_,template)local child=widget();child.parent=self;child.fontObject=template;return child end
    function w:RegisterEvent(e)self.events=self.events or {};self.events[e]=true end
    function w:UnregisterEvent(e)if self.events then self.events[e]=nil end end
    function w:SetScript(key,fn)self.scripts[key]=fn end
    frames[#frames+1]=w
    return w
end
CreateFrame=widget;SlashCmdList={};GameFontNormalLarge="NativeFont";print=noop
C_Timer={After=function(_,fn)timers[#timers+1]=fn end}
local function flush()
    local count=0
    while #timers>0 do count=count+1;assert(count<15,"skin refresh loop");local q=timers;timers={};for _,fn in ipairs(q)do fn()end end
end
function hooksecurefunc(owner,key,fn)
    local old=assert(owner[key]);owner[key]=function(...)local result=old(...);fn(...);return result end
end
local broker
LibStub=function()return {NewDataObject=function(_,name,obj)broker=obj end}end
local ns={}
assert(loadfile(source.."/Skin.lua"))("ZygorForgeSkin",ns)
flush();check(not ns.active,"no dependencies leaves the game unchanged")
local original={id="starlight",TitleButtons="Zygor/real-icons",QuestColor={1,0,0,1}}
function original:GetProp(key)return self[key]end
function original:GetDir()return self.id.."/"end
local logo=widget()
local frame={Border=widget(),Controls={Logo=logo},calls=0}
frame.Border.TitleBar=widget()
local messages={}
ZygorGuidesViewer={CurrentSkinStyle=original,db={profile={skin="default",skinstyle="starlight",fontsize=15,position="unchanged"}},Frame=frame}
function ZygorGuidesViewer:AddMessageHandler(key,fn)messages[key]=fn end
function ZygorGuidesViewer:SendMessage(key)if messages[key]then messages[key]()end end
function ZygorGuidesViewer:SetSkin(style)self.CurrentSkinStyle=style end
function ZygorGuidesViewer:OpenOptions()self.options=true end
function frame:ApplySkin()self.calls=self.calls+1;self.style=ZygorGuidesViewer.CurrentSkinStyle end
local nativeColor={1,.82,0,1}
local pal={accent=nativeColor,panel={.04,.04,.04,1},header={.06,.05,.03,1},textBright={1,1,1,1}}
local made=0
local m={look="classic",Palette=function()return pal end}
function m:CreatePanel(panel,kind,_,look)check(kind=="hud","native ForeverForge HUD border builder used");panel.native=true;panel.edge="native shading";panel.look=look;made=made+1 end
function m:SetPanelFillColor(panel,c)panel.fill=c end
function m:SetPanelBorderColor(panel,c)panel.edge=c end
function m:ApplyFont(title,role,size)title.font=role;title.size=size end
function m:ApplyLook(key)self.look=key end
function m:ApplyContrast()end
ForeverForge={Media=m}
for _,f in ipairs(frames)do if f.events and f.events.PLAYER_LOGIN then f.scripts.OnEvent(f,"PLAYER_LOGIN")end end
flush()
local styled=ZygorGuidesViewer.CurrentSkinStyle
check(ns.active and styled~=original,"runtime style overlay activated")
check(original.WindowBackdrop==nil and original.ProgressBarTextureColor==nil,"upstream style table unmodified")
check(styled:GetDir()==original:GetDir() and styled.TitleButtons==original.TitleButtons,"real Zygor assets and directory inherited")
check(styled.QuestColor==original.QuestColor,"quest state colors unmodified")
check(ZygorGuidesViewer.db.profile.skinstyle=="starlight" and ZygorGuidesViewer.db.profile.fontsize==15 and ZygorGuidesViewer.db.profile.position=="unchanged","saved style, text size and position preserved")
check(not logo.shown and made==1,"native border and matching gold title replace plain logo")
local title,panel
for _,w in ipairs(frames)do if w.text=="ZYGOR" then title=w end;if w.native then panel=w end end
check(title and title.parent:GetFrameLevel()>panel:GetFrameLevel(),"title font is initialized and its layer clears the native panel")
check(panel.edge=="native shading","native border shading is not replaced by a bright accent tint")
check(styled.ProgressBarTextureColor==original.ProgressBarTextureColor,"native progress coloration is retained")
check(nativeColor[4]==1 and pal.panel[4]==1,"ForeverForge shared palette never mutated")
frame:ApplySkin();check(made==1,"native skin refresh reuses decorative frames")
SlashCmdList.ZYGORFORGESKIN("off");flush()
check(not ns.active and ZygorGuidesViewer.CurrentSkinStyle==original and logo.shown,"off restores original selected style and logo")
SlashCmdList.ZYGORFORGESKIN("on");flush()
check(ns.active and made==1,"on reuses existing native border")
local replacement={id="starlight-glass",GetProp=original.GetProp,GetDir=original.GetDir,TitleButtons="Zygor/glass-icons"}
ZygorGuidesViewer:SetSkin(replacement);flush()
check(ZygorGuidesViewer.CurrentSkinStyle:GetDir()=="starlight-glass/" and ZygorGuidesViewer.CurrentSkinStyle.TitleButtons=="Zygor/glass-icons","skin changes inherit the new style rather than stale assets")
m:ApplyLook("other");flush();check(made==2,"changed ForeverForge theme rebuilds its own artwork")
C_AddOns={IsAddOnLoaded=function(name)return name=="ForeverForge_UI"end}
m.skins={blizzard={}}
ForeverForge.Config={GetStore=function(_,key)check(key=="ui","UI-specific look read from its public store");return {Get=function()return "blizzard"end}end}
messages.SKIN_UPDATED();flush()
check(made==3,"independent Forge UI look overrides the core look for a matching frame")
check(broker and broker.OnClick,"LibDataBroker control registered")
broker.OnClick(nil,"RightButton");check(ZygorGuidesViewer.options,"broker opens native Zygor options")
broker.OnClick(nil,"LeftButton");flush();check(not ns.active,"broker toggles styling off")
local db={sets={forge={addons={ZygorGuidesViewerForever=true,ForeverForge=true,Other=true}},daylight={addons={DaylightUI=true}},zygor={addons={ZygorGuidesViewerForever=true}}}}
SimpleAddonManager={GetDb=function()return db end}
assert(loadfile(source.."/Presets.lua"))()
local event=frames[#frames]
event.scripts.OnEvent()
check(db.sets.forge.addons.ZygorForgeSkin and db.sets.forge.addons.Other,"matching preset gains only the companion")
check(not db.sets.daylight.addons.ZygorForgeSkin and not db.sets.zygor.addons.ZygorForgeSkin,"unrelated UI presets preserved")
db.sets.forge.addons.ZygorForgeSkin=false;event.scripts.OnEvent()
check(db.sets.forge.addons.ZygorForgeSkin==false,"later deliberate preset edit preserved")
db.sets.future={addons={ZygorGuidesViewerForever=true,ForeverForge_UI=true}};event.scripts.OnEvent()
check(db.sets.future.addons.ZygorForgeSkin,"future matching presets handled")
io.write("Passed "..checks.." Zygor Forge Skin lifecycle, inheritance, artwork, controls and preset checks.\n")
