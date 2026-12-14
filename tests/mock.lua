unpack=table.unpack
function wipe(t) for k in pairs(t) do t[k]=nil end end
local t=1000; function GetTime() return t end; function time() return 1700000000+t end; date=os.date
local targeting=false; local cursorItem=false; function SpellIsTargeting() return targeting end; function CursorHasItem() return cursorItem end
local combat=false; function InCombatLockdown() return combat end
local inst=false; function IsInInstance() return inst,inst and 'pvp' or 'none' end
local secret={}; function issecretvalue(v) return v==secret end; function canaccessvalue(v) return v~=secret end
function GetLocale() return 'ruRU' end
function GetBuildInfo() return '1.60.1','71139','',16001 end
local units={player={name='Self',guid='Player-1'}}; function UnitExists(u) return units[u]~=nil end; function UnitIsPlayer(u) return units[u]~=nil end; function UnitIsUnit(a,b) return a==b end
function UnitName(u) local d=units[u]; if d then return d.name,d.realm end end; function UnitGUID(u) return units[u] and units[u].guid end
function GetGuildInfo(u) return units[u] and units[u].guild end; function UnitIsFriend(_,u) return units[u] and units[u].friendly or false end
function UnitClass() return 'Mage','MAGE' end; function UnitLevel() return 60 end; function GetRealZoneText() return 'Test zone' end
local sounds=0; function PlaySound() sounds=sounds+1;return true end
local F={}; F.__index=function(self,k) return F[k] or function() end end
function F:SetScript(k,v) self.scripts[k]=v end; function F:HookScript(k,v) self.scripts[k..'Hook']=v end
function F:CreateTexture() return CreateFrame('Texture',nil,self) end; function F:CreateFontString() return CreateFrame('FontString',nil,self) end
function F:SetShown(v) self.shown=not not v end; function F:Show() self.shown=true end; function F:Hide() self.shown=false end; function F:IsShown() return self.shown end; function F:IsForbidden() return false end
function F:SetText(s) self.value=s end; function F:GetText() return self.value or '' end; function F:GetFont() return 'font',12 end; function F:SetSize(w,h) self.w=w;self.h=h end; function F:SetWidth(w) self.w=w end; function F:GetWidth() return self.w or 100 end; function F:GetHeight() return self.h or 100 end; function F:SetHeight(h) self.h=h end
function F:SetAttribute(k,v) self.attrs[k]=v end; function F:GetRegions() return end; function F:GetChecked() return self.checked end; function F:SetChecked(v) self.checked=v end
function F:SetPoint(...) self.point={...} end; function F:GetPoint() return table.unpack(self.point) end; function F:GetCenter() return 100,100 end; function F:GetFrameLevel() return 1 end
function F:SetParent(p) self.parent=p end; function F:SetScrollChild(c) self.child=c end
function CreateFrame(kind,name,parent,template) local f=setmetatable({scripts={},attrs={},shown=true,parent=parent,kind=kind,children={}},F); if parent then table.insert(parent.children,f) end; if template=='OptionsSliderTemplate' then f.Low=CreateFrame('FontString');f.High=CreateFrame('FontString');f.Text=CreateFrame('FontString') end; if name then _G[name]=f end; return f end
-- Missing frame fields should be nil, not mock methods.
local original=F.__index; F.__index=function(self,k) if k=='content' or k=='icon' or k=='pager' or k=='point' or k=='value' or k=='checked' or k=='w' or k=='h' or k=='Low' or k=='High' or k=='Text' then return rawget(self,k) end; return original(self,k) end
UIParent=CreateFrame('Frame'); Minimap=CreateFrame('Frame'); GameTooltip=CreateFrame('Frame'); DEFAULT_CHAT_FRAME=CreateFrame('Frame'); SlashCmdList={}; StaticPopupDialogs={}; YES='Yes'; NO='No'; ChatFontNormal={}; function StaticPopup_Show() end
local plates={}; C_NamePlate={GetNamePlateForUnit=function(u) return plates[u] end,GetNamePlates=function() local a={} for _,p in pairs(plates) do a[#a+1]=p end return a end}
Menu={ModifyMenu=function() end}; MenuUtil={CreateContextMenu=function() end}
local N={}; assert(loadfile('Core.lua'))('Nemesis',N); assert(loadfile('Detection.lua'))('Nemesis',N); assert(loadfile('Battles.lua'))('Nemesis',N); assert(loadfile('UI.lua'))('Nemesis',N)
local function ev(e,u) N.eventFrame.scripts.OnEvent(N.eventFrame,e,u) end
local function plate(u,d) units[u]=d; local p=CreateFrame('Frame'); p.namePlateUnitToken=u; plates[u]=p; ev('NAME_PLATE_UNIT_ADDED',u) end
local function leave(u) units[u]=nil; plates[u]=nil; ev('NAME_PLATE_UNIT_REMOVED',u) end
local function step(s) t=t+s; N.scan() end
local checks=0; local function check(x,label) assert(x,label); checks=checks+1; print('PASS '..label) end
ev('ADDON_LOADED','Nemesis'); ev('PLAYER_LOGIN'); check(N.ready,'login builds UI')
check(N.key(' ТЕСТЁЖ ')==N.key('тестёж'),'Cyrillic case normalization'); check(N.key(secret)==nil,'secret name ignored')
check(N.add('players','Darkblade',{note='test'}),'add player'); check(not N.add('players','darkblade'),'case-insensitive duplicate')
plate('nameplate1',{name='Darkblade',guid='Player-2'}); check(N.seen.darkblade.active,'plate detection'); check(N.overlays.nameplate1~=nil,'marker allocated'); check(sounds==1,'one sound'); check(#N.p.history==1,'one history record'); check(N.enemyPanel:IsShown(),'auto panel visible')
step(1); check(sounds==1,'no repeat while active'); check(N.validTarget(N.seen.darkblade)=='nameplate1','target verified'); combat=true; check(N.validTarget(N.seen.darkblade)==nil,'combat blocks target'); combat=false
local rb=N.enemyPanel.rows[1].target; rb.scripts.PreClick(rb,'LeftButton'); check(rb.attrs.type=='target' and rb.attrs.unit=='nameplate1','click prepares target only'); rb.scripts.PostClick(rb); check(rb.attrs.type==nil,'target attributes cleared after click'); rb.scripts.PreClick(rb,'RightButton'); check(rb.attrs.type==nil,'right click does not target'); targeting=true; check(N.validTarget(N.seen.darkblade)==nil,'pending spell blocks target'); targeting=false; cursorItem=true; check(N.validTarget(N.seen.darkblade)==nil,'held item blocks target'); cursorItem=false

local observed=N.seen.darkblade
units.nameplate1.guid='Player-99'
rb.scripts.PreClick(rb,'LeftButton')
check(rb.attrs.type==nil and rb.attrs.unit==nil,'reused token with identical name cannot target a different GUID')
units.mouseover={name='Darkblade',guid='Player-88'}
check(N.validTarget(observed)==nil,'same-name fallback unit is rejected')
units.mouseover.guid='Player-2'
check(N.validTarget(observed)=='mouseover','same GUID can use a different accessible unit token')
units.mouseover=nil
for _,guid in ipairs({secret, '', 'Creature-2'}) do
 units.nameplate1.guid=guid
 check(N.validTarget(observed)==nil,'inaccessible or invalid player GUID blocks targeting')
end
units.nameplate1.guid=nil
check(N.validTarget(observed)==nil,'missing current GUID blocks targeting')
N.scan()
check(N.overlays.nameplate1~=nil and N.seen.darkblade.active,'marker and row remain available without a GUID')
units.nameplate1.guid='Player-2'
check(N.validTarget(observed)==nil,'missing observed GUID blocks targeting until refreshed')
N.scan()
check(N.validTarget(observed)=='nameplate1','accessible observed GUID restores targeting eligibility')
check(N.p.players.darkblade.guid==nil and N.p.history[1].guid==nil,'target GUID is not saved')

local failures=N.errors.targetFailed
rb.scripts.PreClick(rb,'LeftButton')
units.target={name='Darkblade',guid='Player-99'}
rb.scripts.PostClick(rb)
check(N.errors.targetFailed==failures+1,'post-click diagnostics catch a different same-name player')
rb.scripts.PreClick(rb,'LeftButton')
units.target.guid='Player-2'
rb.scripts.PostClick(rb)
check(N.errors.targetFailed==failures+1,'post-click diagnostics accept the same player')
units.target=nil
leave('nameplate1'); step(3); check(not N.seen.darkblade.active,'lost state'); plate('nameplate1',{name='Darkblade'}); check(N.seen.darkblade.active and sounds==1,'reappearance suppressed'); leave('nameplate1'); step(61); check(N.seen.darkblade==nil and not N.enemyPanel:IsShown(),'expiry + hide'); check(N.p.players.darkblade~=nil,'persistent KoS not removed')
N.add('guilds','Test Guild'); plate('nameplate2',{name='Other',guild='Test Guild',friendly=true}); check(N.seen.other.kind=='guilds','friendly guild detected'); N.add('players','Other'); check(N.seen.other.kind=='players','player precedence'); N.remove('players','other'); check(N.seen.other.kind=='guilds','fallback guild'); N.restore(); check(N.p.players.other~=nil,'undo removal')
plate('nameplate3',{name=secret,guild='Test Guild'}); check(N.overlays.nameplate3==nil,'restricted name ignored'); units.nameplate2.name='Replacement'; check(N.validTarget(N.seen.other)==nil,'reused token rejected'); units.nameplate2.name='Other'
inst=true; N.scan(); check(next(N.seen)==nil and next(N.overlays)==nil,'instance pause'); inst=false; N.scan(); check(N.seen.other~=nil,'resume open world')
local exported=N.exportData(); check(exported:match('^NEMESIS1'),'export'); check(N.importData(exported)==0,'duplicate import skipped'); check(N.importData('NEMESIS1\nplayers\tNew%20Name\t2\tx')==1,'two-part Forever name accepted'); check(N.importData('NEMESIS1\nplayers\tBad%7CName\t2\tx')==nil,'invalid import rejected'); check(N.importData('NEMESIS1\nplayers\tNewname\t3\tx')==1,'valid import merged')
for _,tab in ipairs({'overview','players','guilds','history','battles','visual','panel','alerts','general','transfer'}) do N.openMain(tab); check(N.main:IsShown(),'UI tab '..tab) end
N.edit('players','darkblade'); check(N.editor:IsShown(),'editor opens'); N.s.scope='character'; N.switchProfile(); check(N.p.players.darkblade==nil,'separate character profile'); N.s.scope='account'; N.switchProfile(); check(N.p.players.darkblade~=nil,'account restored')
N.edit('players'); local editor=N.editor; editor.nameInput:SetText('Manualtest Surname'); editor.saveButton.scripts.OnClick(editor.saveButton); check(N.p.players['manualtest surname']~=nil,'manual editor save'); check(not editor:IsShown(),'editor closes on successful save'); check(editor.nameInput:GetText()=='Manualtest Surname','manual name preserved')
N.openMain('visual'); check(N.main.markerPreview:IsShown(),'fixed marker preview visible'); N.openMain('panel'); check(N.main.panelPreview:IsShown(),'panel live preview visible')
C_DeathRecap={GetRecapEvents=function() return {{sourceGUID='Player-2',sourceName='Attacker',destGUID='Player-1',event='SPELL_DAMAGE',amount=10,timestamp=10},{sourceGUID='Creature-1',sourceName='Mob',destGUID='Player-1',event='SWING_DAMAGE',amount=10},{sourceGUID=secret,sourceName='Hidden',destGUID='Player-1',event='SPELL_DAMAGE',amount=10}} end}; N.readBattles(true); check(#N.p.battles==1 and N.p.battles[1].name=='Attacker' and N.p.battles[1].verified,'death recap only accessible player'); N.readBattles(true); check(#N.p.battles==1,'no duplicate recap rows'); combat=true; N.readBattles(true); combat=false
plate('nameplate4',{name='Manualtest',realm='Surname'}); check(N.seen['manualtest surname']~=nil,'Forever surname matches manual full name'); plate('nameplate5',{name='Manualtest',realm='Other'}); check(N.seen['manualtest other']==nil,'different surname not matched'); check(N.playerKey('Manualtest-Surname')==N.playerKey('Manualtest Surname'),'legacy hyphen normalized')

local legacy={name='Manualtest-Surname',note='legacy note',priority=3,added=42,sound=false}
local current=N.p.players['manualtest surname']
N.p.players['manualtest-surname']=legacy
N.edit('players','manualtest-surname')
editor=N.editor
for _,child in ipairs(editor.children) do
 if child.kind=='EditBox' and child:GetText()=='legacy note' then
  child:SetText('updated legacy note')
 elseif child.kind=='Button' and child.label:GetText()==N.L('off') then
  child.scripts.OnClick(child)
 end
end
editor.saveButton.scripts.OnClick(editor.saveButton)
check(N.p.players['manualtest surname']==current and current.note=='' and current.priority==2,'legacy editor preserves canonical neighbor')
check(N.p.players['manualtest-surname']==legacy and legacy.added==42 and not editor:IsShown(),'legacy editor saves original row')
check(legacy.note=='updated legacy note' and legacy.sound==nil,'editing updates the note and restores inherited sound')

N.edit('players','darkblade')
editor=N.editor
local darkblade=N.p.players.darkblade
darkblade.last=12345
darkblade.zone='New zone'
editor.saveButton.scripts.OnClick(editor.saveButton)
check(darkblade.last==12345 and darkblade.zone=='New zone','editing preserves encounter metadata updated while open')

N.edit('players','darkblade')
editor=N.editor
N.remove('players','darkblade')
editor.saveButton.scripts.OnClick(editor.saveButton)
check(N.p.players.darkblade==nil and editor:IsShown(),'stale editor cannot recreate a removed row')
N.restore()
check(N.p.players.darkblade==darkblade,'undo restores row after a rejected stale save')

N.s.language='en'
N.edit('players')
editor=N.editor
editor.nameInput:SetText('Darkblade')
editor.nameInput.scripts.OnEnterPressed(editor.nameInput)
check(editor:IsShown() and N.p.players.darkblade==darkblade,'duplicate Enter keeps editor open')
editor.nameInput:SetText('   ')
editor.saveButton.scripts.OnClick(editor.saveButton)
check(editor:IsShown(),'invalid input keeps editor open')
editor.nameInput:SetText('English Surname')
editor.nameInput.scripts.OnEnterPressed(editor.nameInput)
check(N.p.players['english surname']~=nil and not editor:IsShown(),'English full name saved by Enter')

N.s.language='ru'
N.edit('players')
editor=N.editor
editor.nameInput:SetText('Ёж Тестовый')
editor.saveButton.scripts.OnClick(editor.saveButton)
check(N.p.players['ёж тестовый']~=nil and not editor:IsShown(),'Russian full name saved by button')

N.edit('players')
editor=N.editor
editor.nameInput:SetText('Account Surname')
N.s.scope='character'
N.switchProfile()
editor.saveButton.scripts.OnClick(editor.saveButton)
check(N.p.players['account surname']==nil and editor:IsShown(),'editor cannot save into a different profile')
N.s.scope='account'
N.switchProfile()
check(N.p.players['account surname']==nil,'blocked cross-profile save preserves original profile')
print('TOTAL '..checks)
