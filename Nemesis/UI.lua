local _,N=...
local L=N.L
local bg={.075,.083,.10,1}; local panel={.12,.13,.16,1}; local edge={.23,.25,.30,1}; local muted={.62,.65,.71}; local accent={.78,.81,.88}; local red={1,.32,.34}
local function paint(f,c,b) if f.SetBackdrop then f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Buttons\\WHITE8X8',edgeSize=1}); f:SetBackdropColor(unpack(c)); f:SetBackdropBorderColor(unpack(b or edge)) end end
local function frame(parent,w,h,c,name) local f=CreateFrame('Frame',name,parent,'BackdropTemplate'); f:SetSize(w,h); paint(f,c or bg); return f end
local function text(parent,s,size,color) local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormal'); local font= f:GetFont(); local ru=L('save')=='Сохранить'; if ru then local ok,result=pcall(f.SetFont,f,'Fonts\\FRIZQT___CYR.TTF',size or 12,''); if not ok or result==false then f:SetFont(font,size or 12,'') end else f:SetFont(font,size or 12,'') end; f:SetTextColor(unpack(color or accent)); f:SetText(s or ''); f:SetJustifyH('LEFT'); return f end
local buttonThemes={
 close={fill={.21,.24,.31,1},hover={.32,.37,.47,1},border={.43,.48,.59,1},label={1,1,1}},
 primary={fill={.18,.39,.63,1},hover={.23,.48,.73,1},border={.39,.64,.88,1},label={1,1,1}},
 secondary={fill=panel,hover={.19,.22,.28,1},border=edge,label=accent},
 quiet={fill={.08,.09,.11,0},hover={.19,.22,.28,1},border={.23,.25,.30,0},label=accent},
 danger={fill={.25,.11,.15,1},hover={.38,.16,.21,1},border={.63,.27,.34,1},label={1,.75,.78}},
 selected={fill={.14,.23,.35,1},hover={.18,.30,.46,1},border={.31,.48,.68,1},label={.88,.94,1}},
}
local function button(parent,label,width,height,callback,template,style)
 local b=CreateFrame('Button',nil,parent,template or 'BackdropTemplate')
 b:SetSize(width,height or 26)
 b.selected=false
 b.hovered=false
 b:EnableMouse(true)
 b:RegisterForClicks('LeftButtonUp')
 local texture
 if b.SetBackdrop then paint(b,panel) else
  texture=b:CreateTexture(nil,'BACKGROUND')
  texture:SetAllPoints()
 end
 b.label=text(b,label,12)
 b.label:SetPoint('CENTER')
 function b:setStyle(value)
  self.style=value
  local theme=buttonThemes[value]
  local disabled=self:IsEnabled()==false
  local fill=disabled and panel or (self.hovered and theme.hover or theme.fill)
  if texture then texture:SetColorTexture(unpack(fill)) else
   self:SetBackdropColor(unpack(fill))
   self:SetBackdropBorderColor(unpack(disabled and edge or theme.border))
  end
  self.label:SetTextColor(unpack(disabled and muted or theme.label))
 end
 b:SetScript('OnEnter',function(self) self.hovered=true; self:setStyle(self.style) end)
 b:SetScript('OnLeave',function(self) self.hovered=false; self:setStyle(self.style) end)
 b:SetScript('OnEnable',function(self) self:setStyle(self.style) end)
 b:SetScript('OnDisable',function(self) self:setStyle(self.style) end)
 if callback then b:SetScript('OnClick',callback) end
 b:setStyle(style or 'secondary')
 return b
end
local function dropdownIndicator(button)
 local arrow=button:CreateTexture(nil,'ARTWORK')
 arrow:SetTexture('Interface\\AddOns\\Nemesis\\Media\\DropdownArrow')
 arrow:SetSize(14,14)
 arrow:SetPoint('RIGHT',-8,0)
 arrow:SetVertexColor(unpack(accent))
 button.label:ClearAllPoints()
 button.label:SetPoint('LEFT',10,0)
 button.label:SetPoint('RIGHT',arrow,'LEFT',-6,0)
 button.label:SetWordWrap(false)
end
local function input(parent,w,h) local e=CreateFrame('EditBox',nil,parent,'BackdropTemplate'); paint(e,{.045,.05,.065,1}); e:SetSize(w,h or 26); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal); if L('save')=='Сохранить' then pcall(e.SetFont,e,'Fonts\\FRIZQT___CYR.TTF',13,'') end; e:EnableMouse(true); e:SetTextInsets(6,6,0,0); e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end); return e end
local function tip(owner,lines) GameTooltip:SetOwner(owner,'ANCHOR_RIGHT'); for i,s in ipairs(lines) do if i==1 then GameTooltip:SetText(s) else GameTooltip:AddLine(s,.8,.8,.8,true) end end; GameTooltip:Show() end
local function buttonTip(b,key)
 b:HookScript('OnEnter',function() tip(b,{L(key)}) end)
 b:HookScript('OnLeave',function() if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
 b:HookScript('OnHide',function() if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
end
local function windowCloseButton(parent,window)
 local b=button(parent,'X',34,32,function() window:Hide() end,nil,'close')
 b:SetFrameLevel(parent:GetFrameLevel()+3)
 buttonTip(b,'closeWindow')
 return b
end
local function drag(f,handle,onStop,locked)
 local moving=false
 f:SetMovable(true)
 f:SetClampedToScreen(true)
 handle:EnableMouse(true)
 handle:RegisterForDrag('LeftButton')
 handle:SetScript('OnDragStart',function()
  if locked and locked() then return end
  moving=true
  f:StartMoving()
 end)
 local function stop()
  if not moving then return end
  moving=false
  f:StopMovingOrSizing()
  if onStop then onStop() end
 end
 handle:SetScript('OnDragStop',stop)
 return stop
end
local function syncEscapeWindow()
 local visible=(N.journalDialog and N.journalDialog:IsShown()) or (N.editor and N.editor:IsShown()) or (N.main and N.main:IsShown())
 N.escapeWindow:SetShown(visible)
end
local function count(t) local i=0; for _ in pairs(t) do i=i+1 end; return i end
local function title(f,s,x,y) local t=text(f,s,20,{.93,.94,.96}); t:SetPoint('TOPLEFT',x or 16,y or -14); return t end
local function unitMenu(root,unit,id,isPortrait)
 local entry=N.p.players[id.full]
 local expected={name=id.full,guid=N.playerGUID(unit),guildKey=id.guildKey,entry=entry,generation=N.profileGeneration}
 local function action(key,command)
  root:CreateButton(L(key),function()
   if isPortrait and (not N.s.context or N.combat() or not N.openWorld()) then
    N.msg(L('targetUnavailable'))
    return
   end
   N.targetAction(command,unit,expected)
  end)
 end
 root:CreateTitle(id.name)
 if entry then
  action('editTarget','edit')
  action('removeKos','remove')
 else
  action('addKos','add')
  action('reviewTarget','edit')
 end
 if id.guildKey then action(N.p.guilds[id.guildKey] and 'editTargetGuild' or 'addGuild','guild') end
end
function N.quickMenu(owner)
 if not (MenuUtil and MenuUtil.CreateContextMenu) then N.openMain(); return end
 MenuUtil.CreateContextMenu(owner,function(_,root)
  local id=N.identity('target')
  if id then unitMenu(root,'target',id,false); root:CreateDivider() end
  root:CreateButton(L('open'),function() N.openMain() end)
  root:CreateButton(L('showPanel'),N.togglePanel)
 end)
end
function N.registerMenus()
 if not Menu or not Menu.ModifyMenu then return end
 for _,tag in ipairs({'MENU_UNIT_PLAYER','MENU_UNIT_ENEMY_PLAYER','MENU_UNIT_PARTY','MENU_UNIT_RAID_PLAYER','MENU_UNIT_TARGET','MENU_UNIT_FOCUS'}) do
  pcall(Menu.ModifyMenu,tag,function(_,root,data)
   if not N.s.context or N.combat() or not N.openWorld() or not N.safe(data) or type(data)~='table' then return end
   local ok,unit=pcall(function() return data.unit end); if not ok or not N.safe(unit) or type(unit)~='string' then return end
   local id=N.identity(unit); if not id then return end
   root:CreateDivider()
   unitMenu(root,unit,id,true)
  end)
 end
end
local demoRows={
 {id={name='Darkblade Ash',full='darkblade ash',guild='Onyx Watch'},kind='players',active=true,record={priority=3},last=2},
 {id={name='Silverwind Frost',full='silverwind frost',friendly=true},kind='players',active=true,record={priority=1},last=3},
 {id={name='Ember Stone',full='ember stone',guild='Onyx Watch'},kind='guilds',active=true,record={priority=2},last=1},
 {id={name='Nightshade Vale',full='nightshade vale'},kind='players',active=false,record={priority=2},last=0},
}

local function setPanelDemo(enabled)
 N.demoPanel=enabled
 N.demoPage=1
 local panel=N.enemyPanel
 panel:SetFrameStrata(enabled and 'DIALOG' or 'MEDIUM')
 panel:SetFrameLevel(enabled and N.main:GetFrameLevel()+30 or panel.baseLevel)
 N.renderPanel()
end

local function changePanelPage(delta)
 local field=N.demoPanel and 'demoPage' or 'page'
 N[field]=math.max(1,N[field]+delta)
 N.renderPanel()
end

local function restorePanelPosition(panel)
 local saved=N.s.panelTopLeft
 panel:ClearAllPoints()
 if type(saved)=='table' and type(saved[1])=='number' and type(saved[2])=='number' then
  local anchor=panel.positionAnchor
  anchor:ClearAllPoints()
  anchor:SetPoint('TOPLEFT',UIParent,'TOPLEFT',saved[1],saved[2])
  panel:SetPoint('TOPLEFT',anchor,'TOPLEFT')
  panel.positionNeedsMigration=false
 else
  local legacy=N.s.position
  panel:SetPoint(legacy[1],UIParent,legacy[2],legacy[3],legacy[4])
  panel.positionNeedsMigration=true
 end
end

local function savePanelPosition(panel)
 local left,top=panel:GetLeft(),panel:GetTop()
 local rootLeft,rootTop=UIParent:GetLeft(),UIParent:GetTop()
 if not (left and top and rootLeft and rootTop) then return end
 local scale=panel:GetEffectiveScale()/UIParent:GetEffectiveScale()
 -- Store screen offsets on an unscaled anchor. Panel size only grows down and right.
 N.s.panelTopLeft={left*scale-rootLeft,top*scale-rootTop}
 restorePanelPosition(panel)
end

function N.buildPanel()
 local f=frame(UIParent,330,100); f:SetFrameStrata('MEDIUM'); f:EnableMouse(true); N.enemyPanel=f
 f.positionAnchor=CreateFrame('Frame',nil,UIParent)
 f.positionAnchor:SetSize(1,1)
 restorePanelPosition(f)
 f.baseLevel=f:GetFrameLevel()
 local header=CreateFrame('Frame',nil,f); header:SetPoint('TOPLEFT'); header:SetPoint('TOPRIGHT'); header:SetHeight(38)
 local logo=header:CreateTexture(nil,'ARTWORK'); logo:SetTexture(N.logo); logo:SetSize(26,26); logo:SetPoint('LEFT',8,0)
 f.title=text(header,'NEMESIS',13,{.95,.96,.98}); f.title:SetPoint('LEFT',40,0)
 f.status=text(header,'',10,muted); f.status:SetPoint('RIGHT',-72,0)
 f.lockButton=button(header,'',28,24,function()
  N.s.locked=not N.s.locked
  if N.main and N.main:IsShown() and N.tab=='panel' then N.refreshMain() else N.renderPanel() end
  if GameTooltip:IsOwned(f.lockButton) then tip(f.lockButton,{L(N.s.locked and 'unlockPanel' or 'lockPanel')}) end
 end,nil,'quiet')
 f.lockButton:SetPoint('RIGHT',-33,0)
 f.lockButton:HookScript('OnEnter',function(self) tip(self,{L(N.s.locked and 'unlockPanel' or 'lockPanel')}) end)
 f.lockButton:HookScript('OnLeave',function() GameTooltip:Hide() end)
 local pin=f.lockButton:CreateTexture(nil,'OVERLAY')
 pin:SetPoint('CENTER')
 pin:SetSize(20,20)
 pin:SetTexture('Interface\\AddOns\\Nemesis\\Media\\PanelPin')
 function f.lockButton:updatePin(locked)
  if self.pinLocked==locked then return end
  self.pinLocked=locked
  if locked then pin:SetTexCoord(0,.5,0,1) else pin:SetTexCoord(.5,1,0,1) end
  pin:SetVertexColor(unpack(locked and {.67,.83,1} or muted))
  self:setStyle(locked and 'selected' or 'quiet')
 end
 local close=button(header,'X',26,24,function()
  if N.demoPanel then
   setPanelDemo(false)
   N.refreshMain()
   return
  end
  N.manualVisible=false; N.suppressed=true; N.previewPanel=nil; N.renderPanel()
 end,nil,'close')
 close:SetPoint('RIGHT',-4,0)
 close:HookScript('OnEnter',function(self) tip(self,{L('panelClose')}) end)
 close:HookScript('OnLeave',function() GameTooltip:Hide() end)
 f.closeButton=close
 local stopDrag=drag(f,header,function() savePanelPosition(f) end,function() return N.s.locked end)
 f:SetScript('OnHide',function() stopDrag() end)
 f.rows={}; for i=1,16 do
  local r=frame(f,310,36,panel); r:EnableMouse(true); r.name=text(r,'',13); r.name:SetPoint('TOPLEFT',12,-5); r.detail=text(r,'',10,muted); r.detail:SetPoint('BOTTOMLEFT',12,5); r.state=text(r,'',10); r.state:SetPoint('RIGHT',-77,0)
  r.name:SetWordWrap(false); r.detail:SetWordWrap(false)
  local function editRecord()
   if r.demo then return end
   local entry=r.entry
   if not entry then return end
   local key=entry.kind=='players' and (N.p.players[entry.id.full] and entry.id.full or entry.id.key) or entry.id.guildKey
   if N.p[entry.kind][key]==entry.record then N.edit(entry.kind,key) end
  end
  r.editButton=button(r,L('panelEdit'),63,24,editRecord)
  r.editButton:SetPoint('RIGHT',-5,0)
  local ok,b=pcall(button,r,'',25,26,nil,'InsecureActionButtonTemplate'); if ok then
   r.target=b; b:ClearAllPoints(); b:SetPoint('TOPLEFT',r,'TOPLEFT'); b:SetPoint('BOTTOMRIGHT',r,'BOTTOMRIGHT',-72,0); b:SetFrameLevel(r:GetFrameLevel()+5); b:EnableMouse(true); if b.GetRegions then local regions={b:GetRegions()}; for _,region in ipairs(regions) do if region~=b.label and region.GetObjectType and region:GetObjectType()=='Texture' then region:Hide() end end end
   b:RegisterForClicks('LeftButtonUp','RightButtonUp')
   b:SetAttribute('useOnKeyDown',false)
   b:SetScript('PreClick',function(self,mouse)
    if r.demo or N.combat() then return end
    local token=mouse=='LeftButton' and N.validTarget(r.entry) or nil
    self.expectedGUID=token and r.entry.guid or nil
    self:SetAttribute('type',token and 'target' or nil)
    self:SetAttribute('unit',token)
    if mouse=='LeftButton' and not token then N.msg(L('targetUnavailable')) end
   end)
   b:SetScript('PostClick',function(self)
    local expected=self.expectedGUID
    self.expectedGUID=nil
    if N.combat() then return end
    self:SetAttribute('type',nil)
    self:SetAttribute('unit',nil)
    if expected and N.playerGUID('target')~=expected then
     N.errors.targetFailed=(N.errors.targetFailed or 0)+1
     N.msg(L('targetFailed'))
    end
   end)
   b:HookScript('OnClick',function(_,mouse) if mouse=='RightButton' then editRecord() end end)
   b:SetScript('OnEnter',function(self)
    if r.demo then return end
    local entry=r.entry
    if not entry then return end
    local hint=N.combat() and 'targetBlocked' or (not entry.active and 'targetLost' or (N.validTarget(entry) and 'clickTarget' or 'targetUnavailable'))
    tip(self,{entry.id.name,L(hint),L('rightEdit'),entry.record.note or ''})
   end)
   b:SetScript('OnLeave',function() GameTooltip:Hide() end)
  else r:SetScript('OnMouseUp',function(_,mouse) if mouse=='RightButton' then editRecord() end end) end
  f.rows[i]=r
 end
 f.footer=text(f,'',10,muted); f.footer:SetPoint('BOTTOMLEFT',10,9); f.prev=button(f,'<',24,22,function() changePanelPage(-1) end); f.prev:SetPoint('BOTTOMRIGHT',-31,5); f.next=button(f,'>',24,22,function() changePanelPage(1) end); f.next:SetPoint('BOTTOMRIGHT',-5,5); f:Hide()
end
function N.renderPanel()
 local f=N.enemyPanel; if not f then return end; local rows=N.rows(); local realCount=#rows; local active=0; for _,r in ipairs(rows) do if r.active then active=active+1 end end
 if realCount==0 then N.suppressed=false end
 if realCount>0 and (N.previousCount or 0)==0 then
  N.previewPanel=nil
  N.suppressed=false
  if N.s.mode~='manual' then N.manualVisible=nil end
 end
 N.previousCount=realCount
 local show
 if N.s.mode=='manual' then
  show=N.manualVisible
  if show==nil then show=realCount>0 end
 elseif N.s.mode=='always' then
  show=N.manualVisible~=false
 else
  show=realCount>0 and not N.suppressed
  if realCount==0 then N.manualVisible=nil end
 end
 local demo=N.demoPanel
 if demo then rows=N.sortRows(demoRows) end
 f:SetShown(show or N.previewPanel==true or demo==true)
 f:SetWidth(N.s.panelWidth)
 f:SetScale(N.s.panelScale)
 f:SetAlpha(N.s.panelAlpha)
 f.status:SetText(demo and L('demoBadge') or active..' / '..realCount)
 f.lockButton:updatePin(N.s.locked)
 local per=math.max(1,math.min(16,N.s.maxRows))
 local pages=math.max(1,math.ceil(#rows/per))
 local pageKey=demo and 'demoPage' or 'page'
 local page=math.min(pages,N[pageKey])
 N[pageKey]=page
 local displayed=math.min(per,math.max(0,#rows-(page-1)*per))
 f:SetHeight(68+displayed*39)
 if f.positionNeedsMigration then savePanelPosition(f) end
 for i,r in ipairs(f.rows) do
  local e=i<=per and rows[(page-1)*per+i] or nil
  r.demo=demo==true
  r.entry=not demo and e or nil
  r.editButton:SetEnabled(not demo)
  r:SetShown(e~=nil)
  if e then
   local color=e.active and N.color(e.id,e.kind) or N.s.lostColor
   r:ClearAllPoints()
   r:SetPoint('TOPLEFT',f,'TOPLEFT',6,-38-(i-1)*39)
   r:SetWidth(N.s.panelWidth-12)
   r:SetBackdropColor(color[1]*.15+.04,color[2]*.15+.04,color[3]*.15+.04,1)
   r:SetBackdropBorderColor(color[1]*.55,color[2]*.55,color[3]*.55,1)
   r.name:SetText(e.id.name)
   r.name:SetTextColor(unpack(color))
   r.name:SetWidth(N.s.panelWidth-181)
   r.detail:SetText((e.id.class or '')..(e.id.level and ' / '..e.id.level or '')..(e.id.guild and ' / '..e.id.guild or ''))
   r.detail:SetWidth(N.s.panelWidth-181)
   r.state:SetText(e.active and L('active') or (demo and 12 or math.floor(GetTime()-e.last))..' '..L('seconds'))
   r.state:SetTextColor(unpack(color))
   r.editButton.label:SetText(L('panelEdit'))
  end
 end
 local footer=demo and (L('previewHint')..'  '..page..'/'..pages)
  or (not N.openWorld() and L('detectionPaused') or (N.combat() and L('combat')
  or (realCount==0 and L('panelEmpty') or L('page')..' '..page..'/'..pages)))
 f.footer:SetText(footer)
 f.prev:SetShown(pages>1); f.prev:SetEnabled(page>1)
 f.next:SetShown(pages>1); f.next:SetEnabled(page<pages)
 N.activeCount=active
 if N.mini then N.mini.glow:SetShown(active>0) end
end
function N.togglePanel()
 if not N.enemyPanel then return end
 if N.demoPanel then setPanelDemo(false); N.refreshMain(); return end
 N.manualVisible=not N.enemyPanel:IsShown()
 N.suppressed=not N.manualVisible
 N.previewPanel=N.manualVisible and N.s.mode=='auto' and #N.rows()==0 or nil
 N.renderPanel()
end
function N.buildMinimap()
 if not Minimap then return end; local b=CreateFrame('Button','NemesisMinimapButton',Minimap,'BackdropTemplate'); b:SetSize(32,32); b:SetFrameStrata('MEDIUM'); b:RegisterForClicks('LeftButtonUp','RightButtonUp'); b:RegisterForDrag('LeftButton'); b:SetClampedToScreen(true); N.mini=b
 local ring=b:CreateTexture(nil,'BACKGROUND'); ring:SetAllPoints(); ring:SetTexture('Interface\\Minimap\\UI-Minimap-Background'); local logo=b:CreateTexture(nil,'ARTWORK'); logo:SetPoint('CENTER'); logo:SetSize(29,29); logo:SetTexture(N.logo); b.glow=b:CreateTexture(nil,'OVERLAY'); b.glow:SetAllPoints(); b.glow:SetTexture('Interface\\Buttons\\UI-ActionButton-Border'); b.glow:SetBlendMode('ADD'); b.glow:SetVertexColor(1,.2,.2); b.glow:Hide()
 b:SetScript('OnClick',function(self,mouse) if mouse=='RightButton' then N.quickMenu(self) elseif IsShiftKeyDown() then N.togglePanel() else N.toggleMain() end end)
 b:SetScript('OnEnter',function(self) tip(self,{'Nemesis',L('active')..': '..(N.activeCount or 0),L('help')}) end); b:SetScript('OnLeave',function() GameTooltip:Hide() end)
 b:SetScript('OnDragStart',function(self) self:SetScript('OnUpdate',function() local x,y=GetCursorPosition(); local scale=Minimap:GetEffectiveScale(); local cx,cy=Minimap:GetCenter(); if cx and cy then local dx,dy=x/scale-cx,y/scale-cy; N.s.minimapAngle=math.deg(math.atan2 and math.atan2(dy,dx) or math.atan(dy,dx)); N.positionMini() end end) end); b:SetScript('OnDragStop',function(self) self:SetScript('OnUpdate',nil) end); N.positionMini()
end
function N.positionMini() if not N.mini then return end; local a=math.rad(N.s.minimapAngle); N.mini:ClearAllPoints(); N.mini:SetPoint('CENTER',Minimap,'CENTER',math.cos(a)*(Minimap:GetWidth()/2+4),math.sin(a)*(Minimap:GetHeight()/2+4)); N.mini:SetShown(N.s.minimap) end
function N.buildNotice()
 local f=frame(UIParent,420,74,{.10,.06,.08,.95}); f:SetPoint('TOP',UIParent,'TOP',0,-180); f:SetFrameStrata('DIALOG'); f:EnableMouse(false); f.line=text(f,'',19,red); f.line:SetPoint('TOP',0,-12); f.sub=text(f,'',14); f.sub:SetPoint('BOTTOM',0,12); f:Hide(); N.notice=f
 local flash=CreateFrame('Frame',nil,UIParent); flash:SetAllPoints(); flash:SetFrameStrata('HIGH'); flash:EnableMouse(false); for _,p in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do local t=flash:CreateTexture(nil,'OVERLAY'); t:SetColorTexture(1,.05,.08,.45); if p=='TOP' or p=='BOTTOM' then t:SetPoint(p..'LEFT'); t:SetPoint(p..'RIGHT'); t:SetHeight(12) else t:SetPoint('TOP'..p); t:SetPoint('BOTTOM'..p); t:SetWidth(12) end end; flash:Hide(); N.flash=flash
end
function N.notify(id,r) if N.effective(r,'banner') then N.notice.line:SetText(L('alertText')); N.notice.sub:SetText(id.name); N.notice:Show(); N.notice.untilTime=GetTime()+3; N.notice:SetScript('OnUpdate',function(self) if GetTime()>=self.untilTime then self:Hide(); self:SetScript('OnUpdate',nil) end end) end; if N.effective(r,'flash') then N.flash:Show(); N.flash.start=GetTime(); N.flash:SetScript('OnUpdate',function(self) local d=GetTime()-self.start; if d>1 then self:Hide(); self:SetScript('OnUpdate',nil) else self:SetAlpha(1-d) end end) end end
local workTabs={'overview','kos','history','battles'}
local settingsTabs={'visual','panel','alerts','general','journals','transfer'}
local function clearContent(main)
 for _,key in ipairs({'content','fixed'}) do
  local old=main[key]
  if old then old:Hide(); old:SetParent(nil); main[key]=nil end
 end
 local f=CreateFrame('Frame',nil,main.scroll)
 f:SetSize(math.max(540,main.scroll:GetWidth()),1)
 main.scroll:SetScrollChild(f)
 main.content=f
 return f
end
local function fixedContent(main)
 local fixed=CreateFrame('Frame',nil,main)
 fixed:SetPoint('TOPLEFT',210,-110)
 fixed:SetPoint('BOTTOMRIGHT',-30,12)
 main.fixed=fixed
 return fixed
end
local function line(f,s,y,sz,c) local t=text(f,s,sz or 12,c); t:SetPoint('TOPLEFT',10,-y); t:SetWidth(518); t:SetWordWrap(true); return t end
local function at(f,s,x,y,w,fn,style)
 local b=button(f,s,w,27,fn,nil,style)
 b:SetPoint('TOPLEFT',x,-y)
 return b
end
local function settingChanged(k)
 if k=='scope' then N.switchProfile()
 elseif k=='mode' then N.manualVisible=nil; N.suppressed=false; N.previewPanel=nil; N.renderPanel()
 elseif k=='minimap' then N.positionMini()
 elseif k=='language' then N.refreshMain()
 else N.scan() end
 if N.updateMarkerPreview then N.updateMarkerPreview() end
end
local function check(f,k,y) local b=CreateFrame('CheckButton',nil,f,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',8,-y); b:SetChecked(N.s[k]); local t=text(f,L(k),13); t:SetPoint('LEFT',b,'RIGHT',5,0); b:SetScript('OnClick',function(self) N.s[k]=self:GetChecked() and true or false; settingChanged(k) end); return y+32 end
local function choice(f,k,y,values)
 line(f,L(k),y,13)
 local width=math.floor(516/#values)
 local buttons={}
 local function showSelection()
  for i,b in ipairs(buttons) do
   local selected=N.s[k]==values[i]
   b.selected=selected
   b:setStyle(selected and 'selected' or 'secondary')
  end
 end
 for i,value in ipairs(values) do
  buttons[i]=at(f,L(value),10+(i-1)*width,y+20,width-4,function()
   if N.s[k]==value then return end
   N.s[k]=value
   if k~='scope' then showSelection() end
   settingChanged(k)
  end)
 end
 showSelection()
 return y+58
end
local function range(f,k,y,lo,hi,step) local t=line(f,L(k)..': '..N.s[k],y,13); local s=CreateFrame('Slider',nil,f,'OptionsSliderTemplate'); s:SetPoint('TOPLEFT',14,-y-24); s:SetWidth(485); s:SetHeight(16); s:SetMinMaxValues(lo,hi); s:SetValueStep(step); s:SetObeyStepOnDrag(true); s:SetValue(N.s[k]); if s.Low then s.Low:SetText(tostring(lo)) end; if s.High then s.High:SetText(tostring(hi)) end; if s.Text then s.Text:SetText('') end; s:SetScript('OnValueChanged',function(_,v) v=math.floor(v/step+.5)*step; v=math.floor(v*100+.5)/100; N.s[k]=v; t:SetText(L(k)..': '..v); settingChanged(k) end); return y+63,s end
local function colorSetting(f,k,y)
 line(f,L(k),y,13)
 local sw=at(f,L('chooseColor'),357,y-5,163)
 sw.label:ClearAllPoints()
 sw.label:SetPoint('LEFT',37,0)
 local tex=sw:CreateTexture(nil,'ARTWORK')
 tex:SetSize(22,17)
 tex:SetPoint('LEFT',7,0)
 tex:SetColorTexture(unpack(N.s[k]))
 sw:SetScript('OnClick',function()
  local picker=ColorPickerFrame
  if not picker or not picker.SetupColorPickerAndShow then N.msg(L('unsupported')); return end
  local settings=N.s
  local old=N.copy(settings[k])
  local function apply(value)
   if N.s~=settings then return end
   settings[k]=value
   tex:SetColorTexture(unpack(value))
   N.scan()
   if N.updateMarkerPreview then N.updateMarkerPreview() end
  end
  picker:SetupColorPickerAndShow({
   r=old[1],g=old[2],b=old[3],hasOpacity=false,
   swatchFunc=function()
    local r,g,b=picker:GetColorRGB()
    apply({r,g,b})
   end,
   cancelFunc=function() apply(old) end,
  })
 end)
 return y+36
end
local rowsPerPage=12
local function listFooter(fixed)
 local footer=CreateFrame('Frame',nil,fixed)
 footer:SetPoint('BOTTOMLEFT')
 footer:SetPoint('BOTTOMRIGHT')
 footer:SetHeight(33)
 return footer
end
local function pageButtons(footer,previous,forward)
 local prev=at(footer,'<',417,3,42,previous)
 local nextPage=at(footer,'>',465,3,42,forward)
 buttonTip(prev,'previousPage')
 buttonTip(nextPage,'nextPage')
 return prev,nextPage
end
local function undoButton(parent,kind,x,y,width,reveal)
 local undo=N.undo
 if undo and undo.kind==kind and not N.p[kind][undo.key] then
  local profile=N.p
  local b=at(parent,L('undoNamed'):format(undo.row.name or undo.key),x,y,width,function()
   if N.p~=profile or N.undo~=undo or profile[kind][undo.key] then return end
   if reveal then N.revealEntry(kind,undo.key) end
   N.restore()
  end,'quiet')
  b.label:SetWidth(width-12)
  b.label:SetWordWrap(false)
  b.label:SetJustifyH('CENTER')
  b:SetScript('OnEnter',function() tip(b,{L('undoNamed'):format(undo.row.name or undo.key)}) end)
  b:SetScript('OnLeave',function() GameTooltip:Hide() end)
  b:SetScript('OnHide',function() if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
  return b
 end
end
local function setListScroll(main,offset)
 main.scroll:UpdateScrollChildRect()
 main.scroll:SetVerticalScroll(math.min(math.max(0,offset),main.scroll:GetVerticalScrollRange()))
end
local function selectedKoSEntry(kind)
 local id=N.identity('target')
 if not id then return nil,nil,L('unknown') end
 local summary=L('target')..': '..id.name..'   /   '..L('guild')..': '..(id.guildKey and id.guild or L('noGuild'))
 local key,name
 if kind=='guilds' then key,name=id.guildKey,id.guild else key,name=id.full,id.name end
 if not key then return nil,nil,summary end
 if N.p[kind][key] then return nil,nil,summary,L('exists') end
 return name,id.friendly,summary
end

function N.updateKoSTarget()
 local main=N.main
 if not main or not main:IsShown() or N.tab~='kos' or not rawget(main,'kosTarget') then return end
 local controls=main.kosTarget
 local name,_,status,reason=selectedKoSEntry(N.kosTab)
 controls.add:SetEnabled(name~=nil)
 controls.status:SetText(status)
 controls.reason:SetText(reason or '')
end

local function records(main,fixed,list,kind,offset)
 local footer=listFooter(fixed)
 local countLabel=text(footer,'',12,muted)
 countLabel:SetPoint('LEFT',10,0)
 local pageLabel=text(footer,'',12,muted)
 pageLabel:SetPoint('RIGHT',footer,'RIGHT',-140,0)
 local search=input(fixed,220)
 search:SetPoint('TOPLEFT',10,-46)
 local hint=text(fixed,L('searchRecords'),11,muted)
 hint:SetPoint('BOTTOMLEFT',search,'TOPLEFT',0,2)
 local tabs={{'players',10},{'guilds',175}}
 for _,item in ipairs(tabs) do
  local category=item[1]
  local tab=at(fixed,L(category),item[2],0,156,function() if category~=kind then N.openMain(category) end end)
  tab.selected=category==kind
  tab:setStyle(tab.selected and 'selected' or 'secondary')
 end
 at(fixed,L(kind=='players' and 'addCharacter' or 'addGuildName'),377,46,138,function() N.edit(kind) end,'primary')
 local addTarget=at(fixed,L(kind=='players' and 'addSelectedPlayer' or 'addSelectedGuild'),10,82,253,function()
  local name,friendly=selectedKoSEntry(kind)
  if name then N.add(kind,name,kind=='players' and {friendly=friendly} or nil) end
 end)
 local targetStatus=line(fixed,'',114,12,muted)
 local reason=text(fixed,'',11,muted)
 reason:SetPoint('LEFT',addTarget,'RIGHT',8,0)
 main.kosTarget={add=addTarget,status=targetStatus,reason=reason}
 N.updateKoSTarget()
 undoButton(footer,kind,114,3,190,true)
 local rows={}
 local empty=line(list,'',8,13,muted)
 local page,pages,prev,nextPage,clearSearch
 local pending=N.listReveal[kind]
 N.listReveal[kind]=nil
 local reveal=pending and pending.profile==N.p and pending.key or nil
 if reveal then N.searches[kind]='' end
 search:SetText(N.searches[kind] or '')
 local function update(scrollOffset)
  local query=search:GetText()
  N.searches[kind]=query
  local noteQuery=N.searchKey(query)
  local nameQuery=N.entryKey(kind,query)
  local keys={}
  local entries=N.p[kind]
  for k,r in pairs(entries) do
   local displayKey=N.entryKey(kind,r.name or k)
   if noteQuery=='' or (nameQuery and displayKey and displayKey:find(nameQuery,1,true))
      or N.searchKey(r.note):find(noteQuery,1,true) then
    keys[#keys+1]=k
   end
  end
  table.sort(keys)
  pages=math.max(1,math.ceil(#keys/rowsPerPage))
  page=math.min(N.listPage[kind] or 1,pages)
  local revealRow
  if reveal then
   for i,key in ipairs(keys) do
    if key==reveal then
     page=math.ceil(i/rowsPerPage)
     revealRow=(i-1)%rowsPerPage+1
     break
    end
   end
   reveal=nil
  end
  N.listPage[kind]=page
  local displayed=math.min(rowsPerPage,#keys-(page-1)*rowsPerPage)
  for _,row in ipairs(rows) do row:Hide() end
  for i=1,displayed do
   local key=keys[(page-1)*rowsPerPage+i]
   local data=entries[key]
   local row=rows[i]
   if not row then
    row=frame(list,515,43,panel)
    row:SetPoint('TOPLEFT',10,-(i-1)*47)
    row:SetPoint('TOPRIGHT',-10,-(i-1)*47)
    row.name=text(row,'',14)
    row.name:SetPoint('TOPLEFT',9,-5)
    row.name:SetPoint('TOPRIGHT',-257,-5)
    row.name:SetWordWrap(false)
    row.note=text(row,'',10,muted)
    row.note:SetPoint('BOTTOMLEFT',9,5)
    row.note:SetPoint('BOTTOMRIGHT',-257,5)
    row.note:SetWordWrap(false)
    local edit=button(row,L('edit'),117,27,function() N.edit(kind,row.key) end,nil,'secondary')
    edit:SetPoint('RIGHT',-127,0)
    local remove=button(row,L('removeKos'),114,27,function() N.remove(kind,row.key) end,nil,'danger')
    remove:SetPoint('RIGHT',-6,0)
    rows[i]=row
   end
   row.key=key
   row.name:SetText((data.name or key)..' / P'..(data.priority or 2))
   row.note:SetText(data.note or '')
   row:Show()
  end
  local emptyKey=next(entries) and 'noSearchResults' or (kind=='players' and 'emptyCharacters' or 'emptyGuilds')
  empty:SetText(L(emptyKey))
  empty:SetShown(displayed==0)
  list:SetHeight(math.max(34,displayed*47))
  local total=count(entries)
  local matches=#keys==total and tostring(total) or (#keys..'/'..total)
  countLabel:SetText(L('count')..': '..matches)
  pageLabel:SetText(L('page')..' '..page..'/'..pages)
  pageLabel:SetShown(pages>1)
  prev:SetShown(pages>1)
  nextPage:SetShown(pages>1)
  clearSearch:SetEnabled(query~='')
  prev:SetEnabled(page>1)
  nextPage:SetEnabled(page<pages)
  local targetOffset=revealRow and revealRow*47-main.scroll:GetHeight() or scrollOffset or 0
  setListScroll(main,targetOffset)
 end
 prev,nextPage=pageButtons(footer,
  function() N.listPage[kind]=math.max(1,page-1); update() end,
  function() N.listPage[kind]=math.min(pages,page+1); update() end)
 local function filterChanged()
  N.listPage[kind]=1
  update()
 end
 clearSearch=at(fixed,L('clearSearch'),241,46,127,function()
  search:SetText('')
  if N.searches[kind]~='' then filterChanged() end
  search:ClearFocus()
 end,'quiet')
 search:SetScript('OnTextChanged',filterChanged)
 update(offset)
end
function N.revealEntry(kind,key)
 if N.listReveal then N.listReveal[kind]={profile=N.p,key=key} end
end
local function editorSettingText(setting,value)
 if setting.options then return value or 'inherit' end
 return value==nil and 'inherit' or value and 'on' or 'off'
end

local editorSettings={
 {label='perSound',key='sound'},
 {label='perBanner',key='banner'},
 {label='perFlash',key='flash'},
 {label='perChat',key='chat'},
 {label='perMark',key='markEnabled'},
 {label='visual',key='preset',options={'icon','frame','both'}},
 {label='soundType',key='soundType',options=N.soundChoices},
 {label='mark',key='mark',options={'logo','skull'}},
}

local function buildEditor()
 local f=frame(UIParent,510,565,nil,'NemesisEntryEditor')
 f:SetPoint('CENTER')
 f:SetFrameStrata('DIALOG')
 f:EnableMouse(true)
 local head=CreateFrame('Frame',nil,f)
 head:SetPoint('TOPLEFT')
 head:SetPoint('TOPRIGHT')
 head:SetHeight(48)
 local stopDrag=drag(f,head)
 f.heading=title(head,'',16,-13)
 f.heading:SetWidth(420)
 f.heading:SetWordWrap(false)
 f.closeButton=windowCloseButton(head,f)
 f.closeButton:SetPoint('RIGHT',-13,0)

 f.nameLabel=text(f,'',12)
 f.nameLabel:SetPoint('TOPLEFT',12,-53)
 f.nameLabel:SetWidth(465)
 f.nameInput=input(f,486)
 f.nameInput:SetPoint('TOPLEFT',12,-73)
 f.noteLabel=line(f,'',108)
 f.noteInput=input(f,486)
 f.noteInput:SetPoint('TOPLEFT',12,-128)
 f.noteInput:SetMaxLetters(300)
 f.priorityLabel=line(f,'',165)
 f.priorityInput=input(f,80)
 f.priorityInput:SetPoint('TOPLEFT',12,-185)
 f.priorityInput:SetNumeric(true)
 f.priorityInput:SetMaxLetters(1)
 f.settingRows={}
 for i,setting in ipairs(editorSettings) do
  local y=224+(i-1)*33
  local label=text(f,'',12)
  label:SetPoint('TOPLEFT',12,-y-5)
  local b=at(f,'',310,y,188,function(self)
   local session=f.session
   if not session then return end
   local draft=session.draft
   local selected=editorSettingText(setting,draft[setting.key])
   local options={'inherit'}
   for _,option in ipairs(type(setting.options)=='function' and setting.options() or setting.options or {'on','off'}) do
    options[#options+1]=option
   end
   local function set(option)
    if f.session~=session then return end
    if option=='inherit' then
     draft[setting.key]=nil
    elseif setting.options then
     draft[setting.key]=option
    else
     draft[setting.key]=option=='on'
    end
    self.label:SetText(L(option))
   end
   if MenuUtil and MenuUtil.CreateContextMenu then
    MenuUtil.CreateContextMenu(self,function(_,root)
     for _,option in ipairs(options) do
      root:CreateRadio(L(option),function() return editorSettingText(setting,draft[setting.key])==option end,set,option)
     end
    end)
    return
   end
   for i,option in ipairs(options) do
    if option==selected then set(options[i%#options+1]); return end
   end
   set('inherit')
  end)
  dropdownIndicator(b)
  buttonTip(b,'editorChooseOption')
  f.settingRows[i]={label=label,button=b}
 end
 f.error=text(f,'',12,red)
 f.error:SetPoint('TOPLEFT',12,-492)
 f.error:SetWidth(486)
 f.error:SetWordWrap(true)
 local function save()
  local session=f.session
  if not session then return end
  local profile,kind,key,old=session.profile,session.kind,session.key,session.old
  if N.p~=profile or N.profileGeneration~=session.generation or (old and profile[kind][key]~=old) then
   f.error:SetText(L('editorStale'))
   return
  end
  local draft=session.draft
  draft.priority=math.max(1,math.min(3,tonumber(f.priorityInput:GetText()) or 2))
  draft.note=f.noteInput:GetText()

  if old then
   -- Keep the original key, including legacy names that collide after normalization.
   old.priority=draft.priority
   old.note=draft.note
   for _,setting in ipairs(editorSettings) do old[setting.key]=draft[setting.key] end
   N.msg(L('saved')..': '..(old.name or key),true)
   N.changed()
  else
   local name=f.nameInput:GetText()
   local newKey=N.entryKey(kind,name)
   if not newKey then
    f.error:SetText(L('invalid'))
    f.nameInput:SetFocus()
    return
   end
   if profile[kind][newKey] then
    f.error:SetText(L('duplicate'))
    f.nameInput:SetFocus()
    return
   end
   if not N.add(kind,name,draft) then
    f.error:SetText(L('invalid'))
    f.nameInput:SetFocus()
    return
   end
   session.savedNew=true
  end
  f:Hide()
 end
 f.saveButton=button(f,'',145,29,save,nil,'primary')
 f.saveButton:SetPoint('BOTTOMRIGHT',-12,10)
 f.cancelButton=button(f,'',133,29,function() f:Hide() end,nil,'secondary')
 f.cancelButton:SetPoint('RIGHT',f.saveButton,'LEFT',-10,0)
 local inputs={f.nameInput,f.noteInput,f.priorityInput}
 for i,edit in ipairs(inputs) do
  edit:SetScript('OnEscapePressed',function() f:Hide() end)
  edit:SetScript('OnEnterPressed',save)
  edit:SetScript('OnTabPressed',function()
   local step=IsShiftKeyDown() and -1 or 1
   local index=(i-1+step)%#inputs+1
   if index==1 and f.session.old then index=(index-1+step)%#inputs+1 end
   inputs[index]:SetFocus()
  end)
 end
 f:SetScript('OnHide',function(self)
  if self:IsShown() then return end
  stopDrag()
  for _,edit in ipairs(inputs) do edit:ClearFocus() end
  local session=f.session
  f.session=nil
  if not session then return end
  if session.savedNew and not session.stayOnPage then
   N.openMain(session.kind)
  elseif session.origin then
   session.origin:Show()
   N.refreshMain()
  end
  syncEscapeWindow()
 end)
 f:Hide()
 return f
end

function N.edit(kind,key,defaultName,options)
 if not N.main then return end
 if not N.editor then N.editor=buildEditor() end
 local f=N.editor
 local origin=f.session and f.session.origin
 if N.main:IsShown() then
  origin=N.main
  origin:Hide()
 end
 local profile=N.p
 local old=key and profile[kind][key]
 local draft=old and N.copy(old) or {name=defaultName or '',note='',priority=2}
 f.session={profile=profile,generation=N.profileGeneration,kind=kind,key=key,old=old,draft=draft,origin=origin,
            stayOnPage=options and options.stayOnPage}
 local player=kind=='players'
 f.heading:SetText(L(player and (old and 'editPlayer' or 'addPlayer') or (old and 'editGuild' or 'addGuildEntry')))
 f.nameLabel:SetText(L(player and 'nameHint' or 'name'))
 f.noteLabel:SetText(L('note'))
 f.priorityLabel:SetText(L('priority'))
 f.nameInput:SetText(draft.name or '')
 if old then f.nameInput:Disable() else f.nameInput:Enable() end
 f.noteInput:SetText(draft.note or '')
 f.priorityInput:SetText(tostring(draft.priority or 2))
 f.saveButton.label:SetText(L('save'))
 f.cancelButton.label:SetText(L('cancel'))
 for i,setting in ipairs(editorSettings) do
  local controls=f.settingRows[i]
  controls.label:SetText(L(setting.label))
  controls.button.label:SetText(L(editorSettingText(setting,draft[setting.key])))
 end
 f.error:SetText('')
 f:Show()
 syncEscapeWindow()
 local focus=old and f.noteInput or f.nameInput
 focus:SetFocus()
 if old or draft.name=='' then focus:SetCursorPosition(#focus:GetText()) else focus:HighlightText() end
end
local function encode(s)
 return (tostring(s or ''):gsub('[^%w%-%._ ]',function(c) return string.format('%%%02X',string.byte(c)) end))
end
local function decode(s)
 local escaped=s:gsub('%%(%x%x)','')
 if escaped:find('[%%|%c]') then return nil end
 return (s:gsub('%%(%x%x)',function(x) return string.char(tonumber(x,16)) end))
end
local maxTransferBytes=8*1024*1024
function N.exportData()
 local rows={'NEMESIS1'}
 for _,kind in ipairs({'players','guilds'}) do
  local keys={}
  for key in pairs(N.p[kind]) do keys[#keys+1]=key end
  table.sort(keys)
  for _,key in ipairs(keys) do
   local r=N.p[kind][key]
   rows[#rows+1]=table.concat({kind,encode(r.name),tostring(r.priority or 2),encode(r.note)},'\t')
  end
 end
 return table.concat(rows,'\n')
end
function N.importData(s)
 if type(s)~='string' or #s>maxTransferBytes then return nil end
 local header,body=s:match('^([^\r\n]+)[\r\n]*(.*)$')
 if header~='NEMESIS1' then return nil end

 local incoming={}
 for row in body:gmatch('[^\r\n]+') do
  local kind,name,priority,note=row:match('^(%a+)\t([^\t]+)\t([123])\t([^\t]*)$')
  if kind~='players' and kind~='guilds' then return nil end
  name,note=decode(name),decode(note)
  local key=N.entryKey(kind,name)
  if not key or not note or #note>1200 then return nil end
  if kind=='players' then name=N.playerName(name) end
  incoming[#incoming+1]={kind=kind,key=key,name=name,note=note,priority=tonumber(priority)}
 end

 local present={players={},guilds={}}
 for kind,keys in pairs(present) do
  for key in pairs(N.p[kind]) do
   local normalized=N.entryKey(kind,key)
   if normalized then keys[normalized]=true end
  end
 end
 local added,skipped=0,0
 for _,row in ipairs(incoming) do
  if present[row.kind][row.key] then
   skipped=skipped+1
  else
   N.p[row.kind][row.key]={name=row.name,note=row.note,priority=row.priority,added=time()}
   present[row.kind][row.key]=true
   added=added+1
  end
 end
 if added>0 then N.changed() end
 return added,skipped
end
local function journalPage(main,fixed,kind,total)
 local pages=math.max(1,math.ceil(total/rowsPerPage))
 local page=math.min(N.listPage[kind] or 1,pages)
 N.listPage[kind]=page
 local footer=listFooter(fixed)
 local countLabel=text(footer,L('count')..': '..total,12,muted)
 countLabel:SetPoint('LEFT',10,0)
 local pageLabel=text(footer,L('page')..' '..page..'/'..pages,12,muted)
 pageLabel:SetPoint('RIGHT',footer,'RIGHT',-140,0)
 pageLabel:SetShown(pages>1)
 local function turn(newPage)
  N.listPage[kind]=newPage
  main.scroll:SetVerticalScroll(0)
  N.refreshMain()
 end
 local prev,nextPage=pageButtons(footer,function() turn(page-1) end,function() turn(page+1) end)
 prev:SetShown(pages>1)
 nextPage:SetShown(pages>1)
 prev:SetEnabled(page>1)
 nextPage:SetEnabled(page<pages)
 return (page-1)*rowsPerPage+1,math.min(page*rowsPerPage,total)
end

local function journalRow(list,index,name,details,action,callback,style)
 local row=frame(list,515,51,panel)
 row:SetPoint('TOPLEFT',10,-(index-1)*55)
 row:SetPoint('TOPRIGHT',-10,-(index-1)*55)
 local label=text(row,name,14)
 label:SetPoint('TOPLEFT',8,-6)
 label:SetWidth(330)
 label:SetWordWrap(false)
 local summary=text(row,details,11,muted)
 summary:SetPoint('BOTTOMLEFT',8,action and 7 or 4)
 summary:SetWidth(330)
 summary:SetWordWrap(false)
 if not action then return row end
 local b=button(row,action,150,28,callback,nil,style)
 b:SetPoint('RIGHT',-8,0)
 return b
end

local function buildClearJournal()
 local overlay=frame(UIParent,1,1,{0,0,0,.45})
 overlay:SetAllPoints(UIParent)
 overlay:SetFrameStrata('FULLSCREEN_DIALOG')
 overlay:EnableMouse(true)
 overlay:EnableMouseWheel(true)
 local dialog=frame(overlay,410,166)
 dialog:SetPoint('CENTER')
 overlay.heading=title(dialog,'')
 overlay.message=text(dialog,'',13,accent)
 overlay.message:SetPoint('TOPLEFT',16,-52)
 overlay.message:SetSize(378,50)
 overlay.message:SetWordWrap(true)
 local close=windowCloseButton(dialog,overlay)
 close:SetPoint('TOPRIGHT',-10,-8)
 overlay.confirm=button(dialog,'',127,30,function()
  local request=overlay.request
  overlay:Hide()
  if not request or N.p~=request.profile or N.profileGeneration~=request.generation
     or N.p[request.kind]~=request.entries then return end
  wipe(request.entries)
  N.listPage[request.kind]=1
  N.refreshMain()
 end,nil,'danger')
 overlay.confirm:SetPoint('BOTTOMRIGHT',-13,11)
 overlay.cancel=button(dialog,'',112,30,function() overlay:Hide() end)
 overlay.cancel:SetPoint('RIGHT',overlay.confirm,'LEFT',-8,0)
 overlay:SetScript('OnHide',function()
  overlay.request=nil
  syncEscapeWindow()
 end)
 overlay:Hide()
 return overlay
end

local function confirmClearJournal(kind)
 local dialog=N.journalDialog
 local journal=L(kind)
 dialog.request={kind=kind,profile=N.p,generation=N.profileGeneration,entries=N.p[kind]}
 dialog.heading:SetText(journal)
 dialog.message:SetText(L('clearJournalConfirm'):format(journal))
 dialog.confirm.label:SetText(L('clear'))
 dialog.cancel.label:SetText(L('cancel'))
 dialog:Show()
 syncEscapeWindow()
end
local function journalTime(stamp)
 if type(stamp)=='number' and stamp>0 then
  local formatted=N.call(date,'%d.%m %H:%M',stamp)
  if formatted then return formatted end
 end
 return L('timeUnknown')
end
local function encounterAction(row,kind,name,offset)
 local key=N.entryKey(kind,name)
 local present=key and N.p[kind][key]
 local label=L(kind=='players' and (present and 'removeJournalPlayer' or 'addJournalPlayer')
                              or (present and 'removeJournalGuild' or 'addJournalGuild'))
 local b=button(row,present and '-' or '+',54,30,function()
  if not key then return end
  if N.p[kind][key] then N.remove(kind,key) else N.add(kind,name) end
 end,nil,present and 'danger' or 'primary')
 b:SetPoint('RIGHT',offset,0)
 b.label:ClearAllPoints()
 b.label:SetPoint('RIGHT',-6,0)
 local icon=b:CreateTexture(nil,'ARTWORK')
 icon:SetTexture('Interface\\AddOns\\Nemesis\\Media\\EncounterActions')
 icon:SetSize(20,20)
 icon:SetPoint('LEFT',6,0)
 if kind=='players' then icon:SetTexCoord(0,.5,0,1) else icon:SetTexCoord(.5,1,0,1) end
 icon:SetVertexColor(1,1,1,key and 1 or .4)
 b.encounterKind=kind
 b:SetEnabled(key~=nil)
 b:HookScript('OnEnter',function() tip(b,{label,key and name or L('noGuild')}) end)
 b:HookScript('OnLeave',function() if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
 b:HookScript('OnHide',function() if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
end

local function encounterLog(main,fixed,list,offset)
 local entries=N.p.history
 local unique={}
 for _,e in ipairs(entries) do
  local key=N.playerKey(e.name or e.full)
  if key then unique[key]=true end
 end
 line(fixed,L('historyStats'):format(#entries,count(unique)),4,14)
 local clear=at(fixed,L('clearEncounters'),10,32,175,function() confirmClearJournal('history') end,'quiet')
 clear:SetEnabled(#entries>0)
 if N.undo then undoButton(fixed,N.undo.kind,198,32,312) end
 local first,last=journalPage(main,fixed,'history',#entries)
 if #entries==0 then line(list,L('emptyEncounters'),8,13,muted) end
 for i=first,last do
  local e=entries[i]
  local name=e.name or e.full or ''
  local details=journalTime(e.stamp)
  if e.zone and e.zone~='' then details=details..' / '..e.zone end
  local guild=N.key(e.guild) and e.guild or nil
  local row=journalRow(list,i-first+1,name,details)
  local guildLabel=text(row,guild or L('noGuild'),11,muted)
  guildLabel:SetPoint('TOPLEFT',8,-21)
  guildLabel:SetWidth(330)
  guildLabel:SetWordWrap(false)
  encounterAction(row,'players',name,-68)
  encounterAction(row,'guilds',guild,-8)
 end
 list:SetHeight(math.max(34,(last-first+1)*55))
 setListScroll(main,offset)
end

local nextBattleStatus
local function recentFights(main,fixed,list,offset)
 local entries=N.p.battles
 line(fixed,L('battleHelp'),4,12,muted)
 local status=nextBattleStatus
 nextBattleStatus=nil
 if not N.s.battleHistory then status='battleRecordingOff' end
 if status then line(fixed,L(status),37,12) end
 local refresh=at(fixed,L('battleRefresh'),10,57,166,function()
  nextBattleStatus=N.readBattles(true)
  N.refreshMain()
 end,'primary')
 refresh:SetEnabled(N.s.battleHistory)
 local clear=at(fixed,L('clearFightLog'),359,57,155,function() confirmClearJournal('battles') end,'quiet')
 clear:SetEnabled(#entries>0)
 local first,last=journalPage(main,fixed,'battles',#entries)
 if #entries==0 then line(list,L('battleEmpty'),8,13,muted) end
 for i=first,last do
  local e=entries[i]
  local key=N.playerKey(e.name)
  local details=L(e.verified and 'battleVerified' or 'battleCandidate')..' / '..journalTime(e.stamp)
  local function edit()
   N.edit('players',N.p.players[key] and key or nil,e.name,{stayOnPage=true})
  end
  local existing=N.p.players[key]
  local b=journalRow(list,i-first+1,e.name or '',details,L(existing and 'editKos' or 'addKos'),edit,
   existing and 'secondary' or 'primary')
  b:SetEnabled(key~=nil)
 end
 list:SetHeight(math.max(34,(last-first+1)*55))
 setListScroll(main,offset)
end

local function dropdown(f,key,y,values)
 line(f,L(key),y,13)
 local toggle=at(f,L(N.s[key]),10,y+20,230)
 dropdownIndicator(toggle)
 local menu=frame(f,230,8+#values*29,panel)
 menu:SetPoint('TOPLEFT',toggle,'BOTTOMLEFT')
 menu:SetFrameLevel(toggle:GetFrameLevel()+5)
 menu:EnableMouse(true)
 menu:Hide()
 toggle:SetScript('OnClick',function() menu:SetShown(not menu:IsShown()) end)
 local options={}
 local function updateSelection()
  for i,option in ipairs(options) do
   option.selected=N.s[key]==values[i]
   option:setStyle(option.selected and 'selected' or 'quiet')
  end
 end
 for i,value in ipairs(values) do
  options[i]=at(menu,L(value),4,4+(i-1)*29,222,function()
   N.s[key]=value
   menu:Hide()
   toggle.label:SetText(L(value))
   updateSelection()
   settingChanged(key)
  end)
 end
 updateSelection()
 return y+60
end

local function transferPage(fixed,draft)
 line(fixed,L('transferGuide'),8,12,muted)
 local scroll=CreateFrame('ScrollFrame',nil,fixed,'UIPanelScrollFrameTemplate')
 scroll:SetPoint('TOPLEFT',10,-48)
 scroll:SetPoint('BOTTOMRIGHT',-29,71)
 local e=CreateFrame('EditBox',nil,scroll)
 e:SetMultiLine(true)
 e:SetAutoFocus(false)
 e:SetFontObject(ChatFontNormal)
 if L('save')=='Сохранить' then pcall(e.SetFont,e,'Fonts\\FRIZQT___CYR.TTF',13,'') end
 e:SetWidth(math.max(470,scroll:GetWidth()))
 e:SetTextInsets(5,5,5,5)
 e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
 e:SetScript('OnCursorChanged',function(_,_,y,_,h)
  local top=-y
  local offset=scroll:GetVerticalScroll()
  if top<offset then scroll:SetVerticalScroll(top)
  elseif top+h>offset+scroll:GetHeight() then
   scroll:SetVerticalScroll(math.min(scroll:GetVerticalScrollRange(),top+h-scroll:GetHeight()))
  end
 end)
 scroll:SetScrollChild(e)
 scroll:SetScript('OnSizeChanged',function(_,w) e:SetWidth(math.max(1,w)) end)
 e:SetText(draft or N.exportData())
 fixed.transferInput=e
 fixed.transferProfile=N.p
 local status=text(fixed,L('copy'),12,muted)
 status:SetPoint('BOTTOMLEFT',10,46)
 status:SetPoint('BOTTOMRIGHT',-10,46)
 status:SetJustifyH('LEFT')
 fixed.transferStatus=status
 local footer=listFooter(fixed)
 at(footer,L('selectAll'),10,3,112,function() e:SetFocus(); e:HighlightText() end)
 at(footer,L('loadExport'),130,3,145,function()
  e:SetText(N.exportData())
  scroll:SetVerticalScroll(0)
  status:SetText(L('copy'))
 end)
 local import=at(footer,L('import'),283,3,242,function()
  if fixed.transferProfile~=N.p then return end
  local added,skipped=N.importData(e:GetText())
  local current=N.main.fixed
  if current and current.transferProfile==N.p then
   current.transferStatus:SetText(added and L('importResult'):format(added,skipped) or L('importBad'))
  end
 end)
 if import.setStyle then import:setStyle('primary') end
end

function N.updateOverview()
 local main=N.main
 if not main or not main:IsShown() or N.tab~='overview' or not rawget(main,'overview') then return end
 local view=main.overview
 view.summary:SetText(L('players')..': '..count(N.p.players)..'     '..L('guilds')..': '..count(N.p.guilds)..'     '..L('encounters')..': '..#N.p.history)
 local rows=N.rows()
 view.empty:SetShown(#rows==0)
 for i,label in ipairs(view.rows) do
  local entry=rows[i]
  label:SetShown(entry~=nil)
  if entry then
   label:SetText(entry.id.name..'  ·  '..L(entry.active and 'active' or 'lost'))
   label:SetTextColor(unpack(entry.active and N.color(entry.id,entry.kind) or N.s.lostColor))
  end
 end
end

function N.refreshMain()
 if not N.main or not N.main:IsShown() then return end
 local main=N.main
 local tab=N.tab
 local sameList=main.renderedTab==tab and (tab~='kos' or main.renderedKoSTab==N.kosTab)
 local offset=sameList and main.scroll:GetVerticalScroll() or 0
 local transferDraft
 if tab=='transfer' and sameList and main.fixed and main.fixed.transferProfile==N.p then
  transferDraft=main.fixed.transferInput:GetText()
 end
 main.renderedTab=tab
 main.renderedKoSTab=N.kosTab
 main.heading:SetText(L(tab))
 main.switch.label:SetText(L(main.settings and 'workspace' or 'configuration'))
 main.workNav:SetShown(not main.settings)
 main.settingsNav:SetShown(main.settings)
 for key,button in pairs(main.nav) do
  button.label:SetText(L(key))
  button:setStyle(key==tab and 'selected' or 'quiet')
 end
 main.markerCaption:SetText(L('preview'))
 main.markerPreview:SetShown(tab=='visual')
 if tab~='panel' and N.demoPanel then setPanelDemo(false) end
 local listTab=tab=='kos' or tab=='history' or tab=='battles'
 local content=clearContent(main)
 local controls=(listTab or tab=='overview' or tab=='transfer') and fixedContent(main) or nil
 main.scroll:SetShown(tab~='transfer')
 main.scroll:ClearAllPoints()
 local top=-110
 if tab=='visual' then top=-314
 elseif tab=='overview' then top=-190
 elseif tab=='kos' then top=-280
 elseif tab=='history' then top=-181
 elseif tab=='battles' then top=-203 end
 main.scroll:SetPoint('TOPLEFT',210,top)
 main.scroll:SetPoint('BOTTOMRIGHT',-30,listTab and 50 or 19)
 N.renderPanel()
 local f,y=content,8
 if tab=='kos' then records(main,controls,content,N.kosTab,offset); return
 elseif tab=='history' then encounterLog(main,controls,content,offset); return
 elseif tab=='battles' then recentFights(main,controls,content,offset); return
 elseif tab=='transfer' then transferPage(controls,transferDraft); return
 elseif tab=='overview' then
  local view={rows={}}
  main.overview=view
  view.summary=line(controls,'',8,15)
  at(controls,L('showPanel'),10,38,230,N.togglePanel)
  line(f,L('nearby'),y,16)
  view.empty=line(f,L('panelEmpty'),38,13,muted)
  for i=1,8 do view.rows[i]=line(f,'',38+(i-1)*24,13) end
  line(f,L('safetyHint'),236,12,muted)
  f:SetHeight(286)
  N.updateOverview()
  setListScroll(main,offset)
  return
 elseif tab=='visual' then
  y=choice(f,'preset',y,{'icon','frame','both'}); y=choice(f,'mark',y,{'logo','skull'}); y=range(f,'markSize',y,16,96,4); local offsetSlider; y,offsetSlider=range(f,'markOffset',y,0,100,2); at(f,'- 10',10,y,90,function() offsetSlider:SetValue(math.max(0,N.s.markOffset-10)) end); at(f,'+ 10',110,y,90,function() offsetSlider:SetValue(math.min(100,N.s.markOffset+10)) end); y=y+36; y=range(f,'markAlpha',y,.2,1,.05); y=check(f,'pulse',y); for _,k in ipairs({'activeColor','friendlyColor','guildColor'}) do y=colorSetting(f,k,y) end

 elseif tab=='panel' then
  at(f,L(N.demoPanel and 'hidePanelDemo' or 'showPanelDemo'),10,y,236,function()
   setPanelDemo(not N.demoPanel)
   N.refreshMain()
  end,'primary')
  y=y+40
  y=choice(f,'mode',y,{'auto','always','manual'}); y=choice(f,'sort',y,{'priority','alpha','recent'}); y=check(f,'locked',y); y=range(f,'panelScale',y,.6,1.6,.05); y=range(f,'panelAlpha',y,.3,1,.05); y=range(f,'panelWidth',y,280,500,10); y=range(f,'maxRows',y,3,16,1); y=range(f,'grace',y,1,5,1); y=range(f,'lostAfter',y,10,180,5); y=colorSetting(f,'lostColor',y); at(f,L('showPanel'),10,y,220,N.togglePanel); y=y+40
 elseif tab=='alerts' then
  for _,k in ipairs({'sound','banner','flash','chat'}) do y=check(f,k,y) end
  y=dropdown(f,'soundType',y,N.soundChoices())
  at(f,L('testSound'),255,y-40,212,function() N.playAlertSound(N.s.soundType) end)
  y=range(f,'cooldown',y,15,300,5)
  y=range(f,'globalCooldown',y,2,30,1)
  local test=at(f,L('testAlerts'),10,y,228,function()
   if not (N.s.sound or N.s.banner or N.s.flash or N.s.chat) then N.msg(L('alertsDisabled')); return end
   N.alert({name=L('previewHint'),full='demo'},{},true)
  end)
  if test.setStyle then test:setStyle('primary') end
  y=y+42
 elseif tab=='general' then
  y=dropdown(f,'language',y,{'auto','ru','en'})
  line(f,L('activeProfile'):format(L(N.p==N.db.profiles.account and 'account' or 'character'),count(N.p.players),count(N.p.guilds)),y,14)
  y=choice(f,'scope',y+33,{'account','character'})
  y=check(f,'minimap',y)
  y=check(f,'context',y)
  line(f,L('contextHint'),y,11,muted)
  line(f,L('profileHint'),y+30,12,muted)
  line(f,L('toggleHint'),y+73,12,muted)
  y=y+125
  at(f,L('diagnosticsChat'),10,y,217,N.debug)
  local reset=at(f,L('reset'),235,y,230,function()
   StaticPopupDialogs.NEMESIS_RESET.text=L('resetConfirm')
   StaticPopup_Show('NEMESIS_RESET')
  end)
  if reset.setStyle then reset:setStyle('danger') end
  y=y+45
 elseif tab=='journals' then
  y=check(f,'history',y)
  y=range(f,'historyLimit',y,50,1000,50)
  y=check(f,'battleHistory',y)
  line(f,L('battleHelp'),y,12,muted)
  y=y+60
 end
 f:SetHeight(math.max(480,y+10))
 setListScroll(main,offset)
end
local settingsPages={}
for _,tab in ipairs(settingsTabs) do settingsPages[tab]=true end

function N.openMain(tab)
 local window=N.main
 if not window then return end
 N.journalDialog:Hide()
 if N.editor and N.editor:IsShown() then
  N.editor.session=nil
  N.editor:Hide()
 end
 if tab=='players' or tab=='guilds' then
  N.kosTab=tab
  tab='kos'
 end
 tab=tab or window.lastWorkTab
 N.tab=tab
 window.settings=settingsPages[tab]==true
 if window.settings then window.lastSettingsTab=tab else window.lastWorkTab=tab end
 window:Show()
 syncEscapeWindow()
 N.refreshMain()
end

function N.toggleMain()
 if not N.main then return end
 if N.journalDialog:IsShown() then
  N.journalDialog:Hide()
 elseif N.editor and N.editor:IsShown() then
  N.editor:Hide()
 elseif N.main:IsShown() then
  N.main:Hide()
 else
  N.openMain()
 end
end

local function applyWindowSize(window)
 local maxWidth=math.max(800,UIParent:GetWidth())
 local maxHeight=math.max(550,UIParent:GetHeight())
 window:SetResizeBounds(800,550,maxWidth,maxHeight)
 window:SetSize(math.max(800,math.min(maxWidth,N.s.mainWidth)),
                math.max(550,math.min(maxHeight,N.s.mainHeight)))
end

local function restoreWindowPosition(window)
 local p=N.s.mainPosition
 window:ClearAllPoints()
 window:SetPoint(p[1],UIParent,p[2],p[3],p[4])
end

local function buildWindow()
 local f=frame(UIParent,800,550,nil,'NemesisWorkspace')
 f.lastWorkTab='overview'
 f.lastSettingsTab='general'
 f:SetFrameStrata('DIALOG')
 restoreWindowPosition(f)
 f:EnableMouse(true)
 f:SetResizable(true)
 applyWindowSize(f)
 local header=CreateFrame('Frame',nil,f)
 header:SetPoint('TOPLEFT')
 header:SetPoint('TOPRIGHT')
 header:SetHeight(62)
 local stopDrag=drag(f,header,function()
  local point,_,relativePoint,x,y=f:GetPoint(1)
  if point and relativePoint and x and y then N.s.mainPosition={point,relativePoint,x,y} end
 end)
 local logo=header:CreateTexture(nil,'ARTWORK')
 logo:SetTexture(N.logo)
 logo:SetPoint('LEFT',14,0)
 logo:SetSize(44,44)
 local name=text(header,'NEMESIS',24,{.94,.95,.97})
 name:SetPoint('TOPLEFT',70,-10)
 local subtitle=text(header,'Personal PvP Assistant / '..N.version,11,muted)
 subtitle:SetPoint('TOPLEFT',70,-38)
 local close=windowCloseButton(header,f)
 f.closeButton=close
 close:SetPoint('RIGHT',-13,0)
 f.switch=button(header,L('configuration'),145,29,function()
  N.openMain(f.settings and f.lastWorkTab or f.lastSettingsTab)
 end,nil,'secondary')
 f.switch:SetPoint('RIGHT',close,'LEFT',-9,0)
 local sidebar=frame(f,190,477,{.085,.095,.115,1})
 sidebar:SetPoint('TOPLEFT',8,-64)
 sidebar:SetPoint('BOTTOMLEFT',8,9)
 f.nav={}
 local function makeNavigation(tabs)
  local group=CreateFrame('Frame',nil,sidebar)
  group:SetAllPoints(sidebar)
  for i,key in ipairs(tabs) do
   local b=at(group,L(key),5,7+(i-1)*40,180,function() N.openMain(key) end)
   b.label:ClearAllPoints()
   b.label:SetPoint('LEFT',10,0)
   f.nav[key]=b
  end
  return group
 end
 f.workNav=makeNavigation(workTabs)
 f.settingsNav=makeNavigation(settingsTabs)
 f.heading=text(f,'',21,{.94,.95,.97})
 f.heading:SetPoint('TOPLEFT',216,-72)
 local scroll=CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate')
 scroll:SetPoint('TOPLEFT',210,-110)
 scroll:SetPoint('BOTTOMRIGHT',-30,19)
 scroll:SetScript('OnSizeChanged',function(_,w)
  if f.content then f.content:SetWidth(math.max(540,w)) end
 end)
 f.scroll=scroll

 local grip=CreateFrame('Button',nil,f)
 grip:SetSize(19,19)
 grip:SetPoint('BOTTOMRIGHT',-3,3)
 grip:SetNormalTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up')
 grip:SetHighlightTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight')
 grip:SetPushedTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down')
 grip:EnableMouse(true)
 f.resizeGrip=grip
 local resizing=false
 local function stopResize()
  if not resizing then return end
  resizing=false
  f:StopMovingOrSizing()
  N.s.mainWidth=f:GetWidth()
  N.s.mainHeight=f:GetHeight()
 end
 grip:SetScript('OnMouseDown',function(_,mouse)
  if mouse=='LeftButton' then resizing=true; f:StartSizing('BOTTOMRIGHT') end
 end)
 grip:SetScript('OnMouseUp',stopResize)
 f:SetScript('OnHide',function(self)
  if self:IsShown() then return end
  if N.demoPanel then setPanelDemo(false) end
  if N.journalDialog then N.journalDialog:Hide() end
  stopDrag()
  stopResize()
  syncEscapeWindow()
  N.renderPanel()
 end)
 f:Hide()
 return f
end

local function buildPreviews(f)
 local demo=frame(f,540,196,panel); demo:SetPoint('TOPLEFT',210,-110); f.markerPreview=demo; local lab=text(demo,L('preview'),12,muted); lab:SetPoint('TOPLEFT',10,-8); f.markerCaption=lab
 local hp=frame(demo,112,18,{.20,.06,.07,1})
 hp:SetPoint('BOTTOM',0,22)
 local nm=text(hp,'Darkblade',11)
 nm:SetPoint('CENTER')
 local marker=N.createMarker(demo)
 demo:SetScript('OnUpdate',function()
  N.drawMarker(marker,hp,N.s.activeColor,N.s.preset,N.s.mark,.68)
 end)
 demo:Hide()

end

function N.buildMain()
 N.searches={}
 N.listPage={}
 N.listReveal={}
 N.kosTab='players'
 N.tab='overview'
 -- One escape entry prevents the editor and its restored window closing on the same key.
 local escapeWindow=CreateFrame('Frame','NemesisEscapeWindow',UIParent)
 escapeWindow:Hide()
 escapeWindow:SetScript('OnHide',function(self)
  if self:IsShown() then return end
  if N.journalDialog and N.journalDialog:IsShown() then
   N.journalDialog:Hide()
  elseif N.editor and N.editor:IsShown() then
   N.editor:Hide()
  elseif N.main and N.main:IsShown() then
   N.main:Hide()
  end
 end)
 N.escapeWindow=escapeWindow
 UISpecialFrames=UISpecialFrames or {}
 table.insert(UISpecialFrames,'NemesisEscapeWindow')
 N.main=buildWindow()
 N.journalDialog=buildClearJournal()
 buildPreviews(N.main)
end
function N.debug() local n=count(N.tokens); N.msg('API '..tostring(select(4,GetBuildInfo()))..' | nameplates='..n..' | KoS='..count(N.seen)..' | combat='..tostring(N.combat())..' | openWorld='..tostring(N.openWorld())..' | secrets='..tostring(type(issecretvalue)=='function')); for k,v in pairs(N.errors) do N.msg(k..': '..v) end end
function N.buildUI()
 N.buildPanel(); N.buildMain(); N.buildMinimap(); N.buildNotice(); N.ready=true
 StaticPopupDialogs.NEMESIS_RESET={
  text=L('resetConfirm'),button1=YES,button2=NO,timeout=0,whileDead=true,hideOnEscape=true,
  OnAccept=function()
   local scope=N.s.scope
   N.db.settings=N.copy(N.defaults)
   N.s=N.db.settings
   N.s.scope=scope
   N.manualVisible=nil
   N.suppressed=false
   N.previewPanel=nil
   restorePanelPosition(N.enemyPanel)
   N.positionMini()
   applyWindowSize(N.main)
   restoreWindowPosition(N.main)
   N.changed()
  end,
 }
end
SLASH_NEMESIS1='/nemesis'; SLASH_NEMESIS2='/kos'; SlashCmdList.NEMESIS=function(msg)
 local cmd,arg=msg:match('^%s*(%S*)%s*(.-)%s*$'); cmd=cmd:lower(); if cmd=='' then N.toggleMain() elseif cmd=='add' then if arg=='' then N.targetAction('add') else N.add('players',arg) end elseif cmd=='remove' then if arg=='' then N.targetAction('remove') else N.remove('players',N.playerKey(arg) or '') end elseif cmd=='edit' then if arg=='' then N.targetAction('edit') else N.edit('players',N.playerKey(arg),arg) end elseif cmd=='guild' then if arg=='' then N.targetAction('guild') else N.add('guilds',arg) end elseif cmd=='unguild' then N.remove('guilds',N.key(arg) or '') elseif cmd=='toggle' then N.targetAction('toggle') elseif cmd=='panel' then N.togglePanel() elseif cmd=='settings' then N.openMain('general') elseif cmd=='test' then N.alert({name='Darkblade',full='demo'},{},true) elseif cmd=='battles' then N.openMain('battles') elseif cmd=='debug' then N.debug() elseif cmd=='undo' then N.restore() else N.msg('/kos add [name] | remove [name] | edit [name] | guild [name] | unguild [name] | toggle | panel | settings | test | debug | undo') end
end
