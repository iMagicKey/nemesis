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
function F:SetScale(value) self.scale=value end
function F:SetTexture(path) self.texturePath=path end
function F:CreateTexture() return CreateFrame('Texture',nil,self) end; function F:CreateFontString() return CreateFrame('FontString',nil,self) end
function F:SetShown(v) if v then self:Show() else self:Hide() end end
function F:Show() self.shown=true end
function F:Hide()
 if not self.shown then return end
 self.shown=false
 if self.scripts.OnHide then self.scripts.OnHide(self) end
end
function F:IsShown() return self.shown end; function F:IsForbidden() return false end
function F:SetText(s) self.value=s end; function F:GetText() return self.value or '' end; function F:GetFont() return 'font',12 end; function F:SetSize(w,h) self.w=w;self.h=h end; function F:SetWidth(w) self.w=w end; function F:GetWidth() return self.w or 100 end; function F:GetHeight() return self.h or 100 end; function F:SetHeight(h) self.h=h end
function F:SetAttribute(k,v) self.attrs[k]=v end; function F:GetRegions() return end; function F:GetChecked() return self.checked end; function F:SetChecked(v) self.checked=v end
function F:SetPoint(...) self.point={...} end; function F:GetPoint() return table.unpack(self.point) end; function F:GetCenter() return 100,100 end; function F:GetFrameLevel() return 1 end
function F:SetParent(p) self.parent=p end; function F:SetScrollChild(c) self.child=c end
function F:SetVerticalScroll(offset) self.scrollOffset=offset end
function F:GetVerticalScroll() return rawget(self,'scrollOffset') or 0 end
function F:GetVerticalScrollRange() return math.max(0,(rawget(self,'child') and self.child:GetHeight() or 0)-self:GetHeight()) end
function F:SetEnabled(enabled) self.enabled=enabled end
function F:IsEnabled() return rawget(self,'enabled')~=false end
function F:EnableMouse(enabled) self.mouseEnabled=enabled end
local focusedInput
function F:SetFocus()
 if focusedInput then focusedInput:ClearFocus() end
 self.focused=true
 focusedInput=self
end
function F:ClearFocus()
 self.focused=false
 if focusedInput==self then focusedInput=nil end
end
local shiftDown=false
function IsShiftKeyDown() return shiftDown end
function F:HighlightText() self.highlighted=true end
function F:StartMoving() self.moving=true end
function F:StartSizing(direction) self.sizing=direction end
function F:StopMovingOrSizing() self.moving=false; self.sizing=false end
function CreateFrame(kind,name,parent,template) local f=setmetatable({scripts={},attrs={},shown=true,parent=parent,kind=kind,children={}},F); if parent then table.insert(parent.children,f) end; if template=='OptionsSliderTemplate' then f.Low=CreateFrame('FontString');f.High=CreateFrame('FontString');f.Text=CreateFrame('FontString') end; if name then _G[name]=f end; return f end
-- Missing frame fields should be nil, not mock methods.
local original=F.__index; F.__index=function(self,k) if k=='content' or k=='fixed' or k=='renderedTab' or k=='icon' or k=='pager' or k=='point' or k=='value' or k=='checked' or k=='w' or k=='h' or k=='Low' or k=='High' or k=='Text' or k=='session' then return rawget(self,k) end; return original(self,k) end
UIParent=CreateFrame('Frame'); Minimap=CreateFrame('Frame'); GameTooltip=CreateFrame('Frame'); DEFAULT_CHAT_FRAME=CreateFrame('Frame'); SlashCmdList={}; StaticPopupDialogs={}; YES='Yes'; NO='No'; ChatFontNormal={}; function StaticPopup_Show() end
local chat={}
ChatTypeInfo={SYSTEM={r=1,g=1,b=0,id=19}}
function DEFAULT_CHAT_FRAME:AddMessage(...) chat[#chat+1]={...} end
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
do
 local mark=N.overlays.nameplate1
 check(mark.point[1]=='BOTTOM' and mark.point[2]==plates.nameplate1 and mark.point[3]=='TOP'
       and mark.point[5]>0 and mark.icon:IsShown() and not mark.label:IsShown(),
       'combined marker stays above the plate without a second label over its name')
 local savedPreset,savedOffset=N.s.preset,N.s.markOffset
 N.s.preset,N.s.markOffset='frame',-20
 N.scan()
 check(mark.point[5]==8 and not mark.icon:IsShown() and mark.label:IsShown() and mark:GetWidth()==38,
       'border-only badge stays clear of the health bar even with a legacy negative offset')
 N.s.preset,N.s.markOffset=savedPreset,savedOffset
 N.scan()
end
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
do
 local started=t
 units.target={name='Friendly',realm='Sentinel',guid='Player-55',friendly=true}
 N.targetAction('add')
 local row=N.seen['friendly sentinel']
 check(row and row.active and row.id.friendly and row.token=='target','same-faction target without a plate is detected when added')
 local historyCount=#N.p.history
 N.eventFrame.scripts.OnUpdate(N.eventFrame,.5)
 step(6)
 check(row.active and row.last==t and t>started and #N.p.history==historyCount,'stationary selected target stays active after grace without additional encounter rows')
 plate('nameplate8',units.target)
 check(row.token=='nameplate8','visible plate supplies the observation when it exists')
 leave('nameplate8')
 check(row.active and row.token=='target','a disappearing nameplate hands off continuously to the selected target')
 units.mouseover=units.target
 units.target=nil
 ev('PLAYER_TARGET_CHANGED')
 step(5)
 check(row.active and row.token=='mouseover' and row.last==t,'mouse hover also stays active without repeated hover events')
 units.mouseover=nil
 ev('UPDATE_MOUSEOVER_UNIT')
 step(N.s.grace-.5)
 check(row.active,'last observation stays active through the configured grace')
 step(.5)
 check(not row.active and t-row.last==N.s.grace,'loss starts at the grace threshold after all sources disappear')
 step(N.s.lostAfter-N.s.grace)
 check(N.seen['friendly sentinel']==nil and N.p.players['friendly sentinel'],'expiry removes only the live row')
 N.remove('players','friendly sentinel')

 local createMenu=MenuUtil.CreateContextMenu
 local actions
 MenuUtil.CreateContextMenu=function(_,fn)
  actions={}
  fn(nil,{CreateTitle=function() end,CreateDivider=function() end,
          CreateButton=function(_,caption,callback) actions[caption]=callback end})
 end
 units.target={name='Darkblade',guid='Player-2'}
 N.quickMenu(N.mini)
 local remove=actions[N.L('removeKos')]
 units.target={name='Darkblade',guid='Player-99'}
 remove()
 check(N.p.players.darkblade~=nil,'quick-menu removal is bound to the inspected player even if the new target has the same name')
 units.target=nil
 N.quickMenu(N.mini)
 check(not actions[N.L('removeKos')] and not actions[N.L('addKos')] and actions[N.L('open')],'quick menu hides unavailable target actions')
 MenuUtil.CreateContextMenu=createMenu
end
local exported=N.exportData(); check(exported:match('^NEMESIS1'),'export'); check(N.importData(exported)==0,'duplicate import skipped'); check(N.importData('NEMESIS1\nplayers\tNew%20Name\t2\tx')==1,'two-part Forever name accepted'); check(N.importData('NEMESIS1\nplayers\tBad%7CName\t2\tx')==nil,'invalid import rejected'); check(N.importData('NEMESIS1\nplayers\tNewname\t3\tx')==1,'valid import merged')
for _,tab in ipairs({'overview','players','guilds','history','battles','visual','panel','alerts','general','transfer'}) do N.openMain(tab); check(N.main:IsShown(),'UI tab '..tab) end
N.edit('players','darkblade'); check(N.editor:IsShown(),'editor opens'); N.s.scope='character'; N.switchProfile(); check(N.p.players.darkblade==nil,'separate character profile'); N.s.scope='account'; N.switchProfile(); check(N.p.players.darkblade~=nil,'account restored')
N.edit('players'); local editor=N.editor; editor.nameInput:SetText('Manualtest Surname'); editor.saveButton.scripts.OnClick(editor.saveButton); check(N.p.players['manualtest surname']~=nil,'manual editor save'); check(not editor:IsShown(),'editor closes on successful save'); check(editor.nameInput:GetText()=='Manualtest Surname','manual name preserved')
N.openMain('visual'); check(N.main.markerPreview:IsShown(),'fixed marker preview visible'); N.openMain('panel'); check(not N.main.markerPreview:IsShown(),'panel settings do not show the embedded preview')
C_DeathRecap={GetRecapEvents=function() return {{sourceGUID='Player-2',sourceName='Attacker',destGUID='Player-1',event='SPELL_DAMAGE',amount=10,timestamp=10},{sourceGUID='Creature-1',sourceName='Mob',destGUID='Player-1',event='SWING_DAMAGE',amount=10},{sourceGUID=secret,sourceName='Hidden',destGUID='Player-1',event='SPELL_DAMAGE',amount=10}} end}; N.readBattles(true); check(#N.p.battles==1 and N.p.battles[1].name=='Attacker' and N.p.battles[1].verified,'death recap only accessible player'); N.readBattles(true); check(#N.p.battles==1,'no duplicate recap rows'); combat=true; N.readBattles(true); combat=false
plate('nameplate4',{name='Manualtest',realm='Surname'}); check(N.seen['manualtest surname']~=nil,'Forever surname matches manual full name'); plate('nameplate5',{name='Manualtest',realm='Other'}); check(N.seen['manualtest other']==nil,'different surname not matched'); check(N.playerKey('Manualtest-Surname')==N.playerKey('Manualtest Surname'),'legacy hyphen normalized')

local legacy={name='Manualtest-Surname',note='legacy note',priority=3,added=42,sound=false}
local current=N.p.players['manualtest surname']
N.p.players['manualtest-surname']=legacy
N.edit('players','manualtest-surname')
editor=N.editor
editor.noteInput:SetText('updated legacy note')
do
 local createMenu=MenuUtil.CreateContextMenu
 local options={}
 MenuUtil.CreateContextMenu=function(_,build)
  build(nil,{CreateRadio=function(_,label,selected,apply,value)
   options[label]={selected=selected,choose=function() apply(value) end}
  end})
 end
 local optionButton=editor.settingRows[1].button
 optionButton.scripts.OnClick(optionButton)
 check(options[N.L('off')].selected(),'editor exposes existing override in the dropdown')
 options[N.L('inherit')].choose()
 MenuUtil.CreateContextMenu=createMenu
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

local function findVisible(parent, predicate)
 for _,child in ipairs(parent.children) do
  if child.parent==parent and child:IsShown() then
   if predicate(child) then return child end
   local descendant=findVisible(child,predicate)
   if descendant then return descendant end
  end
 end
end
local function shownText(parent, value)
 return findVisible(parent,function(child) return child.kind=='FontString' and child:GetText()==value end)
end
local function shownSearch(parent)
 return findVisible(parent,function(child) return child.kind=='EditBox' end)
end

N.openMain('players')
local search=shownSearch(N.main)
search:SetText('unmatched filter')
search.scripts.OnTextChanged(search)
N.edit('players')
editor=N.editor
editor.nameInput:SetText('Westmarch Vale')
local beforeChat=#chat
editor.saveButton.scripts.OnClick(editor.saveButton)
check(N.main:IsShown() and shownText(N.main.scroll,'Westmarch Vale / P2'),'new character appears after save even with a previous filter')
check(#chat==beforeChat+1 and chat[#chat][1]:find('Персонаж «Westmarch Vale» добавлен в KoS.',1,true) and chat[#chat][5]==19,'character addition writes one localized system confirmation')
check(shownSearch(N.main) and not shownSearch(N.main.scroll),'character search is outside the scroll frame')
check(not shownText(N.main,'Вернуть: Westmarch Vale'),'undo is hidden before a removal')
search=shownSearch(N.main)
search:SetText('westmarch-vale')
search.scripts.OnTextChanged(search)
check(shownText(N.main.scroll,'Westmarch Vale / P2'),'character search accepts a legacy separator')
search:SetText('no match')
search.scripts.OnTextChanged(search)
check(shownText(N.main.scroll,N.L('noSearchResults')),'filter empty state differs from an empty list')

N.remove('players','westmarch vale')
check(shownText(N.main,'Вернуть: Westmarch Vale'),'undo identifies the removed character')
N.openMain('guilds')
check(not shownText(N.main,'Вернуть: Westmarch Vale') and not shownSearch(N.main.scroll),'guilds show their own controls outside scrolling')
local guildSearch=shownSearch(N.main)
guildSearch:SetText('not this guild')
guildSearch.scripts.OnTextChanged(guildSearch)
N.edit('guilds')
editor=N.editor
editor.nameInput:SetText('Silver Watch')
beforeChat=#chat
editor.saveButton.scripts.OnClick(editor.saveButton)
check(shownText(N.main.scroll,'Silver Watch / P2'),'new guild appears after save even with a previous filter')
check(#chat==beforeChat+1 and chat[#chat][1]:find('Гильдия «Silver Watch» добавлена в KoS.',1,true) and chat[#chat][5]==19,'guild addition writes one localized system confirmation')

local function shownButton(parent,label)
 return findVisible(parent,function(child)
  return child.kind=='Button' and type(rawget(child,'label'))=='table' and child.label:GetText()==label
 end)
end
local function click(control)
 assert(control and rawget(control,'enabled')~=false,'expected an enabled button')
 control.scripts.OnClick(control)
end

local work=N.main
click(shownButton(work.fixed,N.L('players')))
check(N.tab=='kos' and N.kosTab=='players' and N.main==work,'KoS switches between characters and guilds in the same window')
click(shownButton(work,'Вернуть: Westmarch Vale'))
check(N.p.players['westmarch vale']~=nil and not shownButton(work,'Вернуть: Westmarch Vale'),'named undo restores the correct character once')
for i=1,15 do N.add('players',('A Test %02d'):format(i)) end
N.add('players','Z Last Entry',{note='test-only marker'})
check(N.listPage.players>1 and shownText(work.scroll,'Z Last Entry / P2'),'a new entry is revealed on its own list page')
local fixed=work.fixed
work.scroll:SetVerticalScroll(27)
check(work.fixed==fixed and shownSearch(fixed) and not shownSearch(work.scroll),'scrolling record rows leaves filters and tabs in place')
search=shownSearch(fixed)
search:SetText('test-only marker')
search.scripts.OnTextChanged(search)
check(shownText(work.scroll,'Z Last Entry / P2') and N.listPage.players==1,'note search resets pagination and filters records')

N.p.history={
 {name='Journal Friend',guild='Journal Guild',stamp=time(),zone='Test zone'},
 {name='Journal Friend',stamp=time()-20,zone='Previous zone'},
}
N.openMain('history')
check(shownText(work.fixed,N.L('historyStats'):format(2,1)) and shownText(work.scroll,'Journal Friend'),'encounter summary is fixed above scrollable rows')
local function encounterButton(kind)
 return findVisible(work.scroll,function(control) return rawget(control,'encounterKind')==kind end)
end
check(shownText(work.scroll,'Journal Guild'),'encounter rows display the guild alongside the name')
check(encounterButton('players').style=='primary' and encounterButton('players').label:GetText()=='+','journal player add uses a plain plus')
click(encounterButton('players'))
check(N.p.players['journal friend'] and #N.p.history==2 and encounterButton('players').style=='danger' and encounterButton('players').label:GetText()=='-','journal player removal uses a plain minus')
click(encounterButton('players'))
check(not N.p.players['journal friend'] and #N.p.history==2 and encounterButton('players').style=='primary','removing from KoS preserves encounters')
click(shownButton(work.fixed,'Вернуть: Journal Friend'))
check(N.p.players['journal friend'] and encounterButton('players').style=='danger','journal undo refreshes player action')
click(encounterButton('guilds'))
check(N.p.guilds['journal guild'] and encounterButton('guilds').style=='danger' and encounterButton('guilds').label:GetText()=='-' and N.p.players['journal friend'],'guild action changes only the guild KoS list')
click(encounterButton('guilds'))
check(not N.p.guilds['journal guild'] and #N.p.history==2 and N.p.players['journal friend'],'guild removal preserves both encounters and player KoS entry')
click(shownButton(work.fixed,'Вернуть: Journal Guild'))
check(N.p.guilds['journal guild'] and encounterButton('guilds').style=='danger','journal undo can restore a guild')
for i=3,14 do N.p.history[i]={name='Journal '..i,stamp=time()} end
N.refreshMain()
click(shownButton(work.fixed,'>'))
check(shownText(work.scroll,'Journal 14') and shownText(work.fixed,N.L('historyStats'):format(14,13)),'journal pages can reach all retained entries without moving the summary')

N.p.battles={{name='Meter Candidate',stamp=time(),verified=false}}
N.openMain('battles')
check(shownButton(work.fixed,N.L('battleRefresh')) and not shownButton(work.fixed,N.L('addCharacter')) and not shownButton(work.scroll,N.L('battleRefresh')),'recent fights controls stay above the records')
check(shownText(work.scroll,'Meter Candidate') and shownText(work.scroll,N.L('battleCandidate')..' / '..date('%d.%m %H:%M',time())),'recent fights identify a candidate with its timestamp')

do
 N.openMain('players')
 N.add('players','Long Note',{note=string.rep('long ',35)..'КОНЕЦ | примечания'})
 local filter=shownSearch(work.fixed)
 filter:SetText('конец | примечания')
 filter.scripts.OnTextChanged(filter)
 check(shownText(work.scroll,'Long Note / P2'),'KoS search matches punctuation and Cyrillic in long notes')
 click(shownButton(work.fixed,N.L('clearSearch')))
 check(filter:GetText()=='' and N.listPage.players==1 and shownButton(work.fixed,'>'),'clear search restores the first unfiltered page')
 click(shownButton(work.scroll,N.L('removeKos')))
 local restore=findVisible(work.fixed,function(control)
  return type(rawget(control,'label'))=='table' and control.label:GetText():find('Вернуть:',1,true)==1
 end)
 check(restore~=nil,'KoS removal offers a named undo')
 local blank=shownSearch(work.fixed)
 blank:SetText('filtered away')
 blank.scripts.OnTextChanged(blank)
 click(restore)
 check(shownSearch(work.fixed):GetText()=='' and not shownText(work.scroll,N.L('noSearchResults')),'undo reveals a restored record hidden by the filter')

 N.openMain('history')
 local dialog=N.journalDialog
 click(shownButton(work.fixed,N.L('clearEncounters')))
 check(dialog:IsShown() and dialog.heading:GetText()==N.L('history') and #N.p.history==14,'encounter clear opens a named confirmation without deleting')
 click(dialog.cancel)
 check(not dialog:IsShown() and #N.p.history==14,'cancel preserves encounter entries')
 click(shownButton(work.fixed,N.L('clearEncounters')))
 NemesisEscapeWindow:Hide()
 check(not dialog:IsShown() and work:IsShown() and #N.p.history==14,'Escape dismisses only confirmation without deleting')
 click(shownButton(work.fixed,N.L('clearEncounters')))
 local account=N.p
 N.s.scope='character'
 N.switchProfile()
 N.p.history={{name='Character Encounter'}}
 click(dialog.confirm)
 check(#N.p.history==1 and #account.history==14,'clear confirmation cannot affect a different profile')
 N.s.scope='account'
 N.switchProfile()
 click(shownButton(work.fixed,N.L('clearEncounters')))
 click(dialog.confirm)
 check(#N.p.history==0 and shownText(work.scroll,N.L('emptyEncounters'))
  and rawget(shownButton(work.fixed,N.L('clearEncounters')),'enabled')==false,'clearing encounters resets pagination and disables the empty clear action')

 N.openMain('battles')
 combat=true
 click(shownButton(work.fixed,N.L('battleRefresh')))
 combat=false
 check(shownText(work.fixed,N.L('battleInCombat')),'manual fight refresh explains the combat restriction')
 N.s.battleHistory=false
 N.refreshMain()
 check(shownText(work.fixed,N.L('battleRecordingOff')) and rawget(shownButton(work.fixed,N.L('battleRefresh')),'enabled')==false,
  'disabled fight recording explains why refresh is unavailable')
 N.s.battleHistory=true
 N.refreshMain()
 click(shownButton(work.fixed,N.L('clearFightLog')))
 check(dialog:IsShown() and dialog.heading:GetText()==N.L('battles') and #N.p.battles==1,'recent fights asks before clearing its own log')
 click(dialog.cancel)
 check(#N.p.battles==1,'cancel preserves fight entries')
 local retained=N.copy(N.p.battles)
 click(shownButton(work.fixed,N.L('clearFightLog')))
 click(dialog.confirm)
 check(#N.p.battles==0 and not dialog:IsShown(),'confirm clears recent fights')
 N.p.battles=retained
 N.refreshMain()
 local addKos=shownButton(work.scroll,N.L('addKos'))
 click(addKos)
 local fightEditor=N.editor
 fightEditor.saveButton.scripts.OnClick(fightEditor.saveButton)
 check(N.tab=='battles' and N.p.players['meter candidate'] and shownButton(work.scroll,N.L('editKos')),
  'saving a fight candidate stays in the log and labels the next action as edit')
 local battleChanged=C_DeathRecap
 C_DeathRecap={GetRecapEvents=function() return {
  {sourceGUID='Player-9',sourceName='Recent Rival',destGUID='Player-1',event='SPELL_DAMAGE',amount=9,timestamp=30},
  {sourceGUID='Player-9',sourceName='Recent Rival',destGUID='Player-1',event='SWING_DAMAGE',amount=12,timestamp=20},
 } end}
 N.p.battles={}
 check(N.readBattles(true)=='battleUpdated' and #N.p.battles==1 and N.p.battles[1].signature=='recap:30',
  'recap records the latest available hit without a persisted GUID')
 check(N.readBattles(true)=='battleNoUpdates','refreshing the same multi-hit recap is idempotent')
 local first=N.p.battles[1]
 first.signature='recap:Player-9:30'
 N.sanitizeBattleLog(N.p.battles)
 check(first.signature=='recap:30','legacy saved recap signatures drop embedded GUIDs')
 C_DeathRecap=battleChanged
 local priorTimer=C_Timer
 local deferred
 C_Timer={After=function(_,fn) deferred=fn end}
 N.battleFrame.scripts.OnEvent(N.battleFrame,'PLAYER_DEAD')
 N.s.scope='character'
 N.switchProfile()
 N.p.battles={}
 deferred()
 check(#N.p.battles==0,'deferred fight collection cannot write to a different profile')
 N.s.scope='account'
 N.switchProfile()
 deferred()
 check(#N.p.battles==1,'deferred fight collection expires after switching away and back')
 C_Timer=priorTimer
end

do
 N.openMain('overview')
 check(shownButton(work.fixed,N.L('showPanel')) and not shownButton(work.fixed,N.L('addCharacter')),'Overview keeps the panel toggle and removes add controls')
 N.openMain('players')
 local add=shownButton(work.fixed,N.L('addSelectedPlayer'))
 check(add and not add:IsEnabled(),'selected-player action is disabled without a target')
 units.target={name='Selected',realm='Player',guid='Player-901',guild='Selected Guild'}
 ev('PLAYER_TARGET_CHANGED')
 check(add:IsEnabled(),'selected-player action updates on target change')
 local summary=work.kosTarget.status:GetText()
 check(summary:find('Selected Player',1,true) and summary:find('Selected Guild',1,true),'character tab names the selected player and guild')
 click(add)
 check(N.p.players['selected player'] and not shownButton(work.fixed,N.L('addSelectedPlayer')):IsEnabled(),'selected player is added and duplicate action disabled')
 N.openMain('guilds')
 check(work.kosTarget.status:GetText()==summary,'guild tab shows the same player and guild summary')
 click(shownButton(work.fixed,N.L('addSelectedGuild')))
 check(N.p.guilds['selected guild'],'selected guild is added on the guild tab')
 units.target={name='Guildless',guid='Player-902'}
 ev('PLAYER_TARGET_CHANGED')
 check(not shownButton(work.fixed,N.L('addSelectedGuild')):IsEnabled() and work.kosTarget.status:GetText():find(N.L('noGuild'),1,true),'guild action explains why a guildless target is unavailable')
 units.target=nil
 N.openMain('battles')
end

local settings=N.main
click(work.switch)
check(settings==work and work:IsShown() and N.tab==work.lastSettingsTab,'settings open in the same window')
N.openMain('general')
local account=N.p
click(shownButton(settings,N.L('character')))
check(N.s.scope=='character' and N.p~=account and not next(N.p.players),'choosing character activates isolated data')
check(shownText(settings,N.L('activeProfile'):format(N.L('character'),0,0)),'active profile label reflects the switch')
click(shownButton(settings,N.L('account')))
check(N.s.scope=='account' and N.p==account and N.p.players['journal friend'],'returning to account restores the original profile')
do
 local language=shownButton(settings,N.L('ru'))
 check(language.children[#language.children].texturePath=='Interface\\AddOns\\Nemesis\\Media\\DropdownArrow',
       'language dropdown uses the shared arrow texture')
 click(language)
end
click(shownButton(settings,N.L('en')))
check(N.s.language=='en' and settings.heading:GetText()==N.L('general'),'language dropdown refreshes visible labels')

N.openMain('journals')
check(shownText(settings,N.L('history')) and not shownButton(settings,N.L('clear')),'journal recording controls are in settings')
click(settings.switch)
check(N.main==work and N.tab=='battles' and work:IsShown(),'returning from settings restores the work page')
work.resizeGrip.scripts.OnMouseDown(work.resizeGrip,'LeftButton')
check(work.sizing=='BOTTOMRIGHT','resize starts from the bottom right corner')
work:SetSize(940,690)
work.resizeGrip.scripts.OnMouseUp(work.resizeGrip)
local headerBar=work.closeButton.parent
headerBar.scripts.OnDragStart()
work:SetPoint('TOPLEFT',UIParent,'TOPLEFT',42,-87)
headerBar.scripts.OnDragStop()
click(work.switch)
check(work:GetWidth()==940 and work:GetHeight()==690 and select(4,work:GetPoint())==42
 and N.s.mainWidth==940 and N.s.mainHeight==690 and N.s.mainPosition[4]==-87,'settings keeps and saves the frame size and position')
click(work.switch)
check(work:GetWidth()==940 and select(5,work:GetPoint())==-87,'return to lists preserves the resized and moved window')

N.openMain('transfer')
local inner=findVisible(settings,function(child) return child.kind=='ScrollFrame' end)
check(not settings.scroll:IsShown() and inner and inner.parent==settings.fixed,'transfer uses one text scroll area')
local transferInput=shownSearch(inner)
transferInput:SetText('Keep this text')
click(shownButton(settings.fixed,N.L('selectAll')))
check(transferInput.focused==true and transferInput.highlighted==true and transferInput:GetText()=='Keep this text','select all highlights existing text without replacing it')

local enemy=N.enemyPanel
N.s.mode='always'
N.s.locked=false
N.renderPanel()
local function panelActions(open)
 local original=MenuUtil.CreateContextMenu
 local actions={}
 MenuUtil.CreateContextMenu=function(_,build)
  build(nil,{CreateButton=function(_,label,callback) actions[label]=callback end})
 end
 open()
 MenuUtil.CreateContextMenu=original
 return actions
end
local header=enemy.menuButton.parent
do
 local actions=panelActions(function() click(enemy.menuButton) end)
 check(actions[N.L('configurePanel')] and actions[N.L('lockPanel')] and actions[N.L('panelClose')],'ellipsis opens settings, lock and hide actions')
 actions[N.L('lockPanel')]()
 header.scripts.OnDragStart()
 check(N.s.locked and rawget(enemy,'moving')~=true,'lock from the menu prevents dragging')
 actions=panelActions(function() header.scripts.OnMouseUp(header,'RightButton') end)
 check(actions[N.L('unlockPanel')] and not actions[N.L('lockPanel')],'right-click opens the same menu with the current unlock action')
 actions[N.L('configurePanel')]()
 check(N.tab=='panel' and N.main:IsShown(),'panel menu opens dedicated settings')
 actions[N.L('unlockPanel')]()
 header.scripts.OnDragStart()
 check(not N.s.locked and enemy.moving,'unlock from the menu re-enables dragging')
 actions[N.L('panelClose')]()
 check(not enemy:IsShown() and not enemy.moving,'hide from the menu hides the panel and ends dragging')
end
check(work.mouseEnabled and settings.mouseEnabled and enemy.mouseEnabled,'interactive window backgrounds capture mouse input')

SOUNDKIT={IG_MAINMENU_OPTION_CHECKBOX_ON=856,IG_CHARACTER_INFO_TAB=841}
local choices={}
for _,choice in ipairs(N.soundChoices()) do choices[choice]=true end
check(choices.soundClick and choices.soundTab and not choices.soundMenu,'sound options use available client constants')
local lastSound,channel
PlaySound=function(id,output) lastSound,channel=id,output; return true end
N.s.soundType='soundTab'
N.alert({name='Test',full='sound-test'},{sound=true},true)
check(lastSound==841 and channel=='Master','alert uses the selected sound kit')
N.alert({name='Test',full='sound-test'},{sound=true,soundType='soundClick'},true)
check(lastSound==856,'record sound overrides the global choice')
N.playAlertSound('soundMenu')
check(lastSound==8959,'unavailable sound falls back to the raid warning')

do
 N.openMain('history')
 local workWindow=N.main
 workWindow.closeButton.parent.scripts.OnDragStart()
 click(workWindow.closeButton)
 check(not workWindow:IsShown() and not workWindow.moving and not NemesisEscapeWindow:IsShown(),
       'workspace close stops dragging and dismisses the window')
 N.openMain('general')
 local configWindow=N.main
 click(configWindow.closeButton)
 check(not configWindow:IsShown() and not workWindow:IsShown(),'settings close dismisses the active window')

 N.openMain('history')
 N.edit('players',nil,'Draft Example')
 local form=N.editor
 local controls=#form.children
 for _,row in ipairs(form.settingRows) do
  check(row.button.label:GetText()==N.L('inherit')
        and row.button.children[#row.button.children].texturePath=='Interface\\AddOns\\Nemesis\\Media\\DropdownArrow',
        'editor dropdown uses translated text and a separate arrow texture')
 end
 check(form.nameInput.focused and form.nameInput.highlighted,'new editor focuses the prefilled name')
 form.nameInput.scripts.OnTabPressed()
 shiftDown=true
 form.noteInput.scripts.OnTabPressed()
 shiftDown=false
 check(form.nameInput.focused and not form.noteInput.focused,'Tab and Shift-Tab cycle entry fields')
 form.nameInput:SetText('Discard Me')
 click(form.closeButton)
 check(not form:IsShown() and not form.nameInput.focused and workWindow:IsShown()
       and N.tab=='history' and not N.p.players['discard me'],'editor cross discards the draft and restores the source page')

 N.edit('players',nil,'Escape From Edit')
 form.nameInput.scripts.OnEscapePressed()
 check(N.editor==form and #form.children==controls and not form:IsShown() and workWindow:IsShown(),
       'editor reuses its controls and field Escape returns to the source')
 N.edit('players')
 NemesisEscapeWindow:Hide()
 check(not form:IsShown() and workWindow:IsShown() and NemesisEscapeWindow:IsShown(),
       'game Escape closes only the editor on the first press')
 NemesisEscapeWindow:Hide()
 check(not workWindow:IsShown(),'game Escape closes the workspace on the next press')

 N.openMain('history')
 N.edit('players',nil,'Stay Example',{stayOnPage=true})
 click(form.saveButton)
 check(N.p.players['stay example'] and not form:IsShown() and N.tab=='history',
       'saving from a log keeps the user on the source page')
 N.edit('players',nil,'Navigate Elsewhere')
 N.openMain('general')
 check(configWindow:IsShown() and not form:IsShown() and N.tab=='general',
       'explicit navigation replaces the active editor without restoring the old page')
 N.edit('players',nil,'Cancel Me')
 click(form.cancelButton)
 check(configWindow:IsShown() and not N.p.players['cancel me'],'Cancel returns to the settings page')
 N.edit('players',nil,'Toggle Editor')
 SlashCmdList.NEMESIS('')
 check(configWindow:IsShown() and not form:IsShown(),'slash shortcut closes the editor before the workspace')
end

do
 local added,skipped=N.importData('NEMESIS1\nplayers\tTransfer Case\t2\tnew\nplayers\tDarkblade\t3\toverwrite')
 check(added==1 and skipped==1 and N.p.players.darkblade.note=='test','import reports duplicates and preserves existing notes')
 check(N.importData('NEMESIS1\nplayers\tPartial Case\t2\tnew\nguilds\tBad%ZZ\t2\t')==nil
       and not N.p.players['partial case'],'malformed import does not create partial records')
 N.s.scope='character'
 N.switchProfile()
 local scoped=N.p
 N.s.sound=false
 StaticPopupDialogs.NEMESIS_RESET.OnAccept()
 check(N.p==scoped and N.s.scope=='character' and N.s.sound==N.defaults.sound,'reset restores settings and keeps the selected profile')
 N.s.scope='account'
 N.switchProfile()
end

do
 local oldMode,oldScale,oldRows=N.s.mode,N.s.panelScale,N.s.maxRows
 local panel=N.enemyPanel
 N.s.mode='always'
 N.manualVisible=false
 N.s.panelScale=1.6
 N.s.maxRows=3
 local historyCount,battleCount,soundCount,chatCount=#N.p.history,#N.p.battles,sounds,#chat
 local originalPage=N.page
 function UIParent:GetLeft() return 0 end
 function UIParent:GetTop() return 1000 end
 function UIParent:GetEffectiveScale() return .8 end
 function panel:GetEffectiveScale() return .8*self.scale end
 local left,top=125,450
 function panel:GetLeft() return left end
 function panel:GetTop() return top end
 N.openMain('panel')
 check(math.abs(N.s.panelTopLeft[1]-200)<.001 and math.abs(N.s.panelTopLeft[2]+280)<.001
       and select(2,panel:GetPoint())==panel.positionAnchor,'legacy placement migrates from scaled coordinates to a fixed top-left anchor')
 check(not panel:IsShown(),'panel demo is opt-in')
 click(shownButton(N.main.scroll,N.L('showPanelDemo')))
 check(panel:IsShown() and panel.scale==1.6 and panel.status:GetText()==N.L('demoBadge'),'demo uses the real panel at the configured maximum scale')
 check(panel.rows[1].demo and not rawget(panel.rows[1],'entry') and not panel.rows[1].editButton:IsEnabled(),'demo rows have no live target or edit action')
 local target=panel.rows[1].target
 target.scripts.PreClick(target,'LeftButton')
 check(target.attrs.type==nil and sounds==soundCount and #chat==chatCount and #N.p.history==historyCount and #N.p.battles==battleCount,'demo never targets, alerts or records sample rows')
 click(panel.next)
 check(N.demoPage==2 and N.page==originalPage,'demo pagination preserves the live page')
 local header=panel.menuButton.parent
 N.s.locked=false
 header.scripts.OnDragStart()
 left,top=250,500
 header.scripts.OnDragStop()
 local saved=N.s.panelTopLeft
 check(math.abs(saved[1]-400)<.001 and math.abs(saved[2]+200)<.001 and select(2,panel:GetPoint())==panel.positionAnchor,
       'dragging the demo updates the shared position in screen units')
 N.s.panelScale=.6
 N.renderPanel()
 check(N.s.panelTopLeft==saved and math.abs(select(4,panel.positionAnchor:GetPoint())-400)<.001,
       'scale changes preserve the physical anchor')

 N.openMain('general')
 check(not N.demoPanel and not panel:IsShown(),'leaving settings restores normal panel visibility')
 N.openMain('panel')
 click(shownButton(N.main.scroll,N.L('showPanelDemo')))
 local actions=panelActions(function() click(panel.menuButton) end)
 actions[N.L('panelClose')]()
 check(not N.demoPanel and not panel:IsShown() and shownButton(N.main.scroll,N.L('showPanelDemo')),'panel close ends demo and refreshes the toggle')
 check(N.main.closeButton.style=='close' and N.editor.closeButton.style=='close','window close buttons use visible styling')
 N.manualVisible=true
 N.renderPanel()
 check(panel:IsShown() and not N.demoPanel and N.s.panelTopLeft==saved
       and select(2,panel:GetPoint())==panel.positionAnchor,'the live widget reappears at the dragged demo position')
 N.init()
 N.buildPanel()
 check(math.abs(select(4,N.enemyPanel.positionAnchor:GetPoint())-400)<.001 and math.abs(select(5,N.enemyPanel.positionAnchor:GetPoint())+200)<.001,
       'recreating the widget from saved settings restores the same location')

 N.s.mode,N.s.panelScale,N.s.maxRows=oldMode,oldScale,oldRows
end

print('TOTAL '..checks)
