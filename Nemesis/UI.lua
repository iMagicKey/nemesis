local _,N=...
local L=N.L
local bg={.075,.083,.10,1}; local panel={.12,.13,.16,1}; local edge={.23,.25,.30,1}; local muted={.62,.65,.71}; local accent={.78,.81,.88}; local red={1,.32,.34}
local function paint(f,c,b) if f.SetBackdrop then f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Buttons\\WHITE8X8',edgeSize=1}); f:SetBackdropColor(unpack(c)); f:SetBackdropBorderColor(unpack(b or edge)) end end
local function frame(parent,w,h,c) local f=CreateFrame('Frame',nil,parent,'BackdropTemplate'); f:SetSize(w,h); paint(f,c or bg); return f end
local function text(parent,s,size,color) local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormal'); local font= f:GetFont(); local ru=L('save')=='Сохранить'; if ru then local ok,result=pcall(f.SetFont,f,'Fonts\\FRIZQT___CYR.TTF',size or 12,''); if not ok or result==false then f:SetFont(font,size or 12,'') end else f:SetFont(font,size or 12,'') end; f:SetTextColor(unpack(color or accent)); f:SetText(s or ''); f:SetJustifyH('LEFT'); return f end
local function button(parent,s,w,h,fn,template) local b=CreateFrame('Button',nil,parent,template or 'BackdropTemplate'); b:SetSize(w,h or 26); b.selected=false; b:EnableMouse(true); b:RegisterForClicks('LeftButtonUp'); if b.SetBackdrop then paint(b,panel) else local t=b:CreateTexture(nil,'BACKGROUND'); t:SetAllPoints(); t:SetColorTexture(unpack(panel)) end; b.label=text(b,s,12); b.label:SetPoint('CENTER'); b:SetScript('OnEnter',function(self) self.label:SetTextColor(1,1,1) end); b:SetScript('OnLeave',function(self) self.label:SetTextColor(unpack(accent)) end); if fn then b:SetScript('OnClick',fn) end; return b end
local function input(parent,w,h) local e=CreateFrame('EditBox',nil,parent,'BackdropTemplate'); paint(e,{.045,.05,.065,1}); e:SetSize(w,h or 26); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal); if L('save')=='Сохранить' then pcall(e.SetFont,e,'Fonts\\FRIZQT___CYR.TTF',13,'') end; e:EnableMouse(true); e:SetTextInsets(6,6,0,0); e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end); return e end
local function tip(owner,lines) GameTooltip:SetOwner(owner,'ANCHOR_RIGHT'); for i,s in ipairs(lines) do if i==1 then GameTooltip:SetText(s) else GameTooltip:AddLine(s,.8,.8,.8,true) end end; GameTooltip:Show() end
local function drag(f,handle,onStop,locked) f:SetMovable(true); f:SetClampedToScreen(true); handle:EnableMouse(true); handle:RegisterForDrag('LeftButton'); handle:SetScript('OnDragStart',function() if not locked or not locked() then f:StartMoving() end end); handle:SetScript('OnDragStop',function() f:StopMovingOrSizing(); if onStop then onStop() end end) end
local function count(t) local i=0; for _ in pairs(t) do i=i+1 end; return i end
local function title(f,s,x,y) local t=text(f,s,20,{.93,.94,.96}); t:SetPoint('TOPLEFT',x or 16,y or -14); return t end
local function context(owner,items)
 if MenuUtil and MenuUtil.CreateContextMenu then MenuUtil.CreateContextMenu(owner,function(_,root) for _,v in ipairs(items) do root:CreateButton(v[1],v[2]) end end) else N.toggleMain() end
end
function N.quickMenu(owner) context(owner,{{L('quick'),function() N.targetAction('add') end},{L('advanced'),function() N.targetAction('edit') end},{L('removeTarget'),function() N.targetAction('remove') end},{L('addGuild'),function() N.targetAction('guild') end},{L('showPanel'),N.togglePanel},{L('open'),N.toggleMain}}) end
function N.registerMenus()
 if not Menu or not Menu.ModifyMenu then return end
 for _,tag in ipairs({'MENU_UNIT_PLAYER','MENU_UNIT_ENEMY_PLAYER','MENU_UNIT_PARTY','MENU_UNIT_RAID_PLAYER','MENU_UNIT_TARGET','MENU_UNIT_FOCUS'}) do
  pcall(Menu.ModifyMenu,tag,function(_,root,data)
   if not N.s.context or N.combat() or not N.openWorld() or not N.safe(data) or type(data)~='table' then return end
   local ok,unit=pcall(function() return data.unit end); if not ok or not N.safe(unit) or type(unit)~='string' then return end
   local id=N.identity(unit); if not id then return end
   local key=N.p.players[id.full] and id.full or id.key; local name=id.full~=id.key and id.name..'-'..id.realm or id.name
   root:CreateDivider(); root:CreateTitle('Nemesis'); if N.p.players[key] then root:CreateButton(L('remove'),function() N.remove('players',key) end) else root:CreateButton(L('quick'),function() N.add('players',name,{friendly=id.friendly}) end) end
   root:CreateButton(L('advanced'),function() N.edit('players',N.p.players[key] and key or nil,name) end); if id.guild then root:CreateButton(L('addGuild'),function() N.edit('guilds',id.guildKey,id.guild) end) end
  end)
 end
end
function N.buildPanel()
 local f=frame(UIParent,330,100); f:SetFrameStrata('MEDIUM'); f:SetPoint('CENTER',UIParent,'CENTER',330,90); f:EnableMouse(true); N.enemyPanel=f
 local header=CreateFrame('Frame',nil,f); header:SetPoint('TOPLEFT'); header:SetPoint('TOPRIGHT'); header:SetHeight(38)
 local logo=header:CreateTexture(nil,'ARTWORK'); logo:SetTexture(N.logo); logo:SetSize(26,26); logo:SetPoint('LEFT',8,0)
 f.title=text(header,'NEMESIS',13,{.95,.96,.98}); f.title:SetPoint('LEFT',40,0)
 f.status=text(header,'',10,muted); f.status:SetPoint('RIGHT',-125,0)
 f.lockButton=button(header,'',86,23,function()
  N.s.locked=not N.s.locked
  if N.main and N.main:IsShown() and N.tab=='panel' then N.refreshMain() else N.renderPanel() end
 end)
 f.lockButton:SetPoint('RIGHT',-33,0)
 local close=button(header,'X',24,23,function() N.manualVisible=false; N.suppressed=true; N.previewPanel=nil; N.renderPanel() end); close:SetPoint('RIGHT',-4,0)
 drag(f,header,function() local a,_,b,x,y=f:GetPoint(1); N.s.position={a,b,x,y} end,function() return N.s.locked end)
 f.rows={}; for i=1,16 do
  local r=frame(f,310,36,panel); r:EnableMouse(true); r.name=text(r,'',13); r.name:SetPoint('TOPLEFT',12,-5); r.detail=text(r,'',10,muted); r.detail:SetPoint('BOTTOMLEFT',12,5); r.state=text(r,'',10); r.state:SetPoint('RIGHT',-36,0)
  local ok,b=pcall(button,r,'+',25,26,nil,'InsecureActionButtonTemplate'); if ok then
   r.target=b; b:ClearAllPoints(); b:SetAllPoints(r); b:SetFrameLevel(r:GetFrameLevel()+5); b:EnableMouse(true); b.label:SetText(''); if b.GetRegions then local regions={b:GetRegions()}; for _,region in ipairs(regions) do if region~=b.label and region.GetObjectType and region:GetObjectType()=='Texture' then region:Hide() end end end
   b:RegisterForClicks('LeftButtonUp','RightButtonUp')
   b:SetAttribute('useOnKeyDown',false)
   b:SetScript('PreClick',function(self,mouse)
    if N.combat() then return end
    local token=mouse=='LeftButton' and not r.demo and N.validTarget(r.entry) or nil
    self.expectedGUID=token and r.entry.guid or nil
    self:SetAttribute('type',token and 'target' or nil)
    self:SetAttribute('unit',token)
    if mouse=='LeftButton' and not token and not r.demo then N.msg(L('targetUnavailable')) end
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
   b:HookScript('OnClick',function(_,mouse) if mouse=='RightButton' and r.entry and not r.demo then N.edit(r.entry.kind,r.entry.kind=='players' and (N.p.players[r.entry.id.full] and r.entry.id.full or r.entry.id.key) or r.entry.id.guildKey) end end)
   b:SetScript('OnEnter',function(self) if r.entry then tip(self,{r.entry.id.name,N.combat() and L('targetBlocked') or L('clickTarget'),L('rightEdit'),r.entry.record.note or ''}) end end); b:SetScript('OnLeave',function() GameTooltip:Hide() end)
  else r:SetScript('OnMouseUp',function(_,mouse) if mouse=='RightButton' and r.entry and not r.demo then N.edit(r.entry.kind,r.entry.kind=='players' and (N.p.players[r.entry.id.full] and r.entry.id.full or r.entry.id.key) or r.entry.id.guildKey) end end) end
  r.cross=text(r,'+',18,muted); r.cross:SetPoint('RIGHT',-8,0); f.rows[i]=r
 end
 f.footer=text(f,'',10,muted); f.footer:SetPoint('BOTTOMLEFT',10,9); f.prev=button(f,'<',24,22,function() N.page=math.max(1,N.page-1); N.renderPanel() end); f.prev:SetPoint('BOTTOMRIGHT',-31,5); f.next=button(f,'>',24,22,function() N.page=N.page+1; N.renderPanel() end); f.next:SetPoint('BOTTOMRIGHT',-5,5); f:Hide()
end
function N.renderPanel()
 local f=N.enemyPanel; if not f then return end; local rows=N.rows(); local realCount=#rows; local active=0; for _,r in ipairs(rows) do if r.active then active=active+1 end end
 if realCount==0 then N.suppressed=false end; if realCount>0 and (N.previousCount or 0)==0 then N.previewPanel=nil; N.suppressed=false; if N.s.mode~='manual' then N.manualVisible=nil end end; N.previousCount=realCount
 local show; if N.s.mode=='manual' then show=N.manualVisible; if show==nil then show=#rows>0 end elseif N.s.mode=='always' then show=N.manualVisible~=false else show=#rows>0 and not N.suppressed; if #rows==0 then N.manualVisible=nil end end; if N.previewPanel then show=true end
 f:SetShown(show); f:SetWidth(N.s.panelWidth); f:SetScale(N.s.panelScale); f:SetAlpha(N.s.panelAlpha); f.status:SetText(active..' / '..#rows)
 f.lockButton.label:SetText(L(N.s.locked and 'unlockPanel' or 'lockPanel'))
 f.lockButton:SetBackdropBorderColor(unpack(N.s.locked and red or edge))
 local per=math.max(1,math.min(16,N.s.maxRows)); local pages=math.max(1,math.ceil(#rows/per)); N.page=math.min(pages,N.page); local displayed=math.min(per,math.max(0,#rows-(N.page-1)*per)); f:SetHeight(68+displayed*39)
 for i,r in ipairs(f.rows) do local e=i<=per and rows[(N.page-1)*per+i] or nil; r.entry=e; r.demo=false; r:SetShown(e~=nil); if e then local color=e.active and N.color(e.id,e.kind) or N.s.lostColor; r:ClearAllPoints(); r:SetPoint('TOPLEFT',f,'TOPLEFT',6,-38-(i-1)*39); r:SetWidth(N.s.panelWidth-12); r:SetBackdropColor(color[1]*.15+.04,color[2]*.15+.04,color[3]*.15+.04,1); r:SetBackdropBorderColor(color[1]*.55,color[2]*.55,color[3]*.55,1); r.name:SetText(e.id.name); r.name:SetTextColor(unpack(color)); r.detail:SetText((e.id.class or '')..(e.id.level and ' / '..e.id.level or '')..(e.id.guild and ' / '..e.id.guild or '')); r.detail:SetWidth(N.s.panelWidth-142); r.detail:SetWordWrap(false); r.state:SetText(e.active and L('active') or math.floor(GetTime()-e.last)..' '..L('seconds')); r.state:SetTextColor(unpack(color)); r.cross:SetTextColor(unpack(e.active and not N.combat() and accent or muted)) end end
 f.footer:SetText(N.combat() and L('combat') or (not N.openWorld() and L('detectionPaused') or L('page')..' '..N.page..'/'..pages)); f.prev:SetShown(pages>1); f.next:SetShown(pages>1)
 N.activeCount=active; if N.updatePanelPreview then N.updatePanelPreview() end; if N.mini then N.mini.glow:SetShown(N.activeCount>0) end
end
function N.togglePanel() if not N.enemyPanel then return end; N.manualVisible=not N.enemyPanel:IsShown(); N.suppressed=not N.manualVisible; N.previewPanel=N.manualVisible and N.s.mode=='auto' and #N.rows()==0 or nil; N.renderPanel() end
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
local function at(f,s,x,y,w,fn) local b=button(f,s,w,27,fn); b:SetPoint('TOPLEFT',x,-y); return b end
local function settingChanged(k) if k=='scope' then N.switchProfile() elseif k=='mode' then N.manualVisible=nil; N.suppressed=false; N.previewPanel=nil; N.renderPanel() elseif k=='minimap' then N.positionMini() else N.scan() end; if k=='language' then N.refreshMain() end end
local function check(f,k,y) local b=CreateFrame('CheckButton',nil,f,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',8,-y); b:SetChecked(N.s[k]); local t=text(f,L(k),13); t:SetPoint('LEFT',b,'RIGHT',5,0); b:SetScript('OnClick',function(self) N.s[k]=self:GetChecked() and true or false; settingChanged(k) end); return y+32 end
local function choice(f,k,y,values)
 line(f,L(k),y,13)
 local width=math.floor(516/#values)
 local buttons={}
 local function showSelection()
  for i,b in ipairs(buttons) do
   local selected=N.s[k]==values[i]
   b.selected=selected
   b.label:SetTextColor(unpack(selected and red or accent))
   b:SetBackdropBorderColor(unpack(selected and red or edge))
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
local function colorSetting(f,k,y) local t=line(f,L(k),y,13); local sw=at(f,'',360,y-5,66,function() if not ColorPickerFrame or not ColorPickerFrame.SetupColorPickerAndShow then return end; local old=N.copy(N.s[k]); local function apply() local r,g,b=ColorPickerFrame:GetColorRGB(); N.s[k]={r,g,b}; t:SetTextColor(r,g,b); N.scan() end; ColorPickerFrame:SetupColorPickerAndShow({r=old[1],g=old[2],b=old[3],hasOpacity=false,swatchFunc=apply,cancelFunc=function() N.s[k]=old; t:SetTextColor(unpack(old)); N.scan() end}) end); local tex=sw:CreateTexture(nil,'ARTWORK'); tex:SetPoint('TOPLEFT',4,-4); tex:SetPoint('BOTTOMRIGHT',-4,4); tex:SetColorTexture(unpack(N.s[k])); t:SetTextColor(unpack(N.s[k])); sw:SetScript('OnUpdate',function() tex:SetColorTexture(unpack(N.s[k])) end); return y+36 end
local rowsPerPage=12
local function listFooter(fixed)
 local footer=CreateFrame('Frame',nil,fixed)
 footer:SetPoint('BOTTOMLEFT')
 footer:SetPoint('BOTTOMRIGHT')
 footer:SetHeight(33)
 return footer
end
local function undoButton(parent,kind,x,y,width)
 local undo=N.undo
 if undo and undo.kind==kind and not N.p[kind][undo.key] then
  local b=at(parent,L('undoNamed'):format(undo.row.name or undo.key),x,y,width,N.restore)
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
local function records(main,fixed,list,kind,offset)
 local footer=listFooter(fixed)
 local countLabel=text(footer,'',12,muted)
 countLabel:SetPoint('LEFT',10,0)
 local search=input(fixed,338)
 search:SetPoint('TOPLEFT',10,-46)
 local hint=text(fixed,L('searchRecords'),11,muted)
 hint:SetPoint('BOTTOMLEFT',search,'TOPLEFT',0,2)
 local tabs={{'players',10},{'guilds',175}}
 for _,item in ipairs(tabs) do
  local category=item[1]
  local tab=at(fixed,L(category),item[2],0,156,function() N.openMain(category) end)
  tab.selected=category==kind
  tab.label:SetTextColor(unpack(tab.selected and red or accent))
  if category==kind then tab:SetBackdropBorderColor(unpack(red)) end
 end
 at(fixed,'+ '..L('add'),366,46,149,function() N.edit(kind) end)
 undoButton(footer,kind,154,3,242)
 local rows={}
 local empty=line(list,'',8,13,muted)
 local page,pages,prev,nextPage
 local pending=N.listReveal[kind]
 N.listReveal[kind]=nil
 local reveal=pending and pending.profile==N.p and pending.key or nil
 if reveal then N.searches[kind]='' end
 search:SetText(N.searches[kind] or '')
 local function update(scrollOffset)
  local query=search:GetText()
  N.searches[kind]=query
  local noteQuery=N.key(query)
  local nameQuery=N.entryKey(kind,query)
  local keys={}
  local entries=N.p[kind]
  for k,r in pairs(entries) do
   local displayKey=N.entryKey(kind,r.name or k)
   if not noteQuery or (nameQuery and displayKey and displayKey:find(nameQuery,1,true))
      or (N.key(r.note) or ''):find(noteQuery,1,true) then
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
    row.name:SetPoint('TOPRIGHT',-238,-5)
    row.name:SetWordWrap(false)
    row.note=text(row,'',10,muted)
    row.note:SetPoint('BOTTOMLEFT',9,5)
    row.note:SetPoint('BOTTOMRIGHT',-238,5)
    row.note:SetWordWrap(false)
    local edit=button(row,L('edit'),125,27,function() N.edit(kind,row.key) end)
    edit:SetPoint('RIGHT',-100,0)
    local remove=button(row,L('remove'),86,27,function() N.remove(kind,row.key) end)
    remove:SetPoint('RIGHT',-6,0)
    rows[i]=row
   end
   row.key=key
   row.name:SetText((data.name or key)..' / P'..(data.priority or 2))
   row.note:SetText(data.note or '')
   row:Show()
  end
  empty:SetText(L(next(entries) and 'noSearchResults' or 'none'))
  empty:SetShown(displayed==0)
  list:SetHeight(math.max(34,displayed*47))
  countLabel:SetText(L('count')..': '..#keys..'/'..count(entries)..' | '..page..'/'..pages)
  prev:SetEnabled(page>1)
  nextPage:SetEnabled(page<pages)
  local targetOffset=revealRow and revealRow*47-main.scroll:GetHeight() or scrollOffset or 0
  setListScroll(main,targetOffset)
 end
 prev=at(footer,'<',417,3,42,function() N.listPage[kind]=math.max(1,page-1); update() end)
 nextPage=at(footer,'>',465,3,42,function() N.listPage[kind]=math.min(pages,page+1); update() end)
 search:SetScript('OnTextChanged',function()
  N.listPage[kind]=1
  update()
 end)
 update(offset)
end
function N.revealEntry(kind,key)
 if N.listReveal then N.listReveal[kind]={profile=N.p,key=key} end
end
function N.edit(kind,key,defaultName)
 if not N.main then return end; if N.editor then N.editor:Hide() end
 local profile=N.p
 local added=false
 local old=key and profile[kind][key]; local restoreMain=N.main:IsShown(); if restoreMain then N.main:Hide() end; local r=old and N.copy(old) or {name=defaultName or '',note='',priority=2}; local f=frame(UIParent,510,565); f:SetFrameStrata('DIALOG'); f:SetPoint('CENTER'); f:SetFrameStrata('FULLSCREEN_DIALOG'); f:EnableMouse(true); N.editor=f; local head=CreateFrame('Frame',nil,f); head:SetPoint('TOPLEFT'); head:SetPoint('TOPRIGHT'); head:SetHeight(48); drag(f,head); local heading=title(head,(old and L('edit') or L('add'))..' / '..L(kind),16,-13); heading:SetWidth(430); heading:SetWordWrap(false); f:SetScript('OnHide',function() if added then N.openMain(kind) elseif restoreMain then N.main:Show(); N.refreshMain() end end); local x=button(f,'X',28,25,function() f:Hide() end); x:SetPoint('TOPRIGHT',-9,-10)
 local nameLabel=text(f,kind=='players' and L('nameHint') or L('name'),12); nameLabel:SetPoint('TOPLEFT',12,-53); nameLabel:SetWidth(465); local name=input(f,460); name:SetPoint('TOPLEFT',12,-73); name:SetText(r.name or ''); if old then name:Disable() end
 line(f,L('note'),108); local note=input(f,460); note:SetPoint('TOPLEFT',12,-128); note:SetMaxLetters(300); note:SetText(r.note or '')
 line(f,L('priority'),165); local priority=input(f,80); priority:SetPoint('TOPLEFT',12,-185); priority:SetNumeric(true); priority:SetText(tostring(r.priority or 2)); priority:SetMaxLetters(1)
 local fields={{'perSound','sound'},{'perBanner','banner'},{'perFlash','flash'},{'perChat','chat'},{'perMark','markEnabled'}}; for i,a in ipairs(fields) do local k=a[2]; local y=224+(i-1)*32; local t=text(f,L(a[1]),12); t:SetPoint('TOPLEFT',12,-y-5); local b; local function label() return L(r[k]==nil and 'inherit' or r[k] and 'on' or 'off') end; b=at(f,label(),310,y,155,function() if r[k]==nil then r[k]=true elseif r[k] then r[k]=false else r[k]=nil end; b.label:SetText(label()) end) end
 local b; local function presetLabel() return L(r.preset or 'inherit') end; line(f,L('visual'),393); b=at(f,presetLabel(),310,388,155,function() local values={'inherit','icon','frame','both'}; local idx=1; for i,v in ipairs(values) do if v==(r.preset or 'inherit') then idx=i end end; local v=values[idx%#values+1]; r.preset=v~='inherit' and v or nil; b.label:SetText(presetLabel()) end)
 local sb,mb; sb=at(f,L(r.soundType or 'inherit'),310,425,155,function() local values=N.soundChoices(); table.insert(values,1,'inherit'); local idx=1; for i,v in ipairs(values) do if v==(r.soundType or 'inherit') then idx=i end end; local v=values[idx%#values+1]; r.soundType=v~='inherit' and v or nil; sb.label:SetText(L(v)) end); line(f,L('soundType'),431); mb=at(f,L(r.mark or 'inherit'),310,461,155,function() local values={'inherit','logo','skull'}; local idx=1; for i,v in ipairs(values) do if v==(r.mark or 'inherit') then idx=i end end; local v=values[idx%#values+1]; r.mark=v~='inherit' and v or nil; mb.label:SetText(L(v)) end); line(f,L('mark'),467)
 local err=text(f,'',12,red); err:SetPoint('TOPLEFT',12,-493); err:SetWidth(470)
 local function save()
  if N.p~=profile or (old and profile[kind][key]~=old) then
   err:SetText(L('editorStale'))
   return
  end
  local p=tonumber(priority:GetText()) or 2
  r.priority=math.max(1,math.min(3,p))
  r.note=note:GetText()

  if old then
   -- Keep the original key, including legacy names that collide after normalization.
   old.priority=r.priority
   old.note=r.note
   for _,field in ipairs(fields) do
    local k=field[2]
    old[k]=r[k]
   end
   old.preset=r.preset
   old.soundType=r.soundType
   old.mark=r.mark
   N.msg(L('saved')..': '..(old.name or key),true)
   N.changed()
  else
   local n=name:GetText()
   local nk=N.entryKey(kind,n)
   if not nk then
    err:SetText(L('invalid'))
    return
   end
   if profile[kind][nk] then
    err:SetText(L('duplicate'))
    return
   end
   if not N.add(kind,n,r) then
    err:SetText(L('invalid'))
    return
   end
   added=true
  end
  f:Hide()
 end
 f.saveButton=at(f,L('save'),12,526,215,save)
 f.nameInput=name
 name:SetScript('OnEnterPressed',save)
 at(f,L('cancel'),245,526,215,function() f:Hide() end)
 f:Show()
end
local function encode(s) return (tostring(s or ''):gsub('[^%w%-%._ ]',function(c) return string.format('%%%02X',string.byte(c)) end)) end
local function decode(s) return (s:gsub('%%(%x%x)',function(x) return string.char(tonumber(x,16)) end)) end
function N.exportData() local rows={'NEMESIS1'}; for _,kind in ipairs({'players','guilds'}) do for _,r in pairs(N.p[kind]) do rows[#rows+1]=table.concat({kind,encode(r.name),tostring(r.priority or 2),encode(r.note)},'\t') end end; return table.concat(rows,'\n') end
function N.importData(s) if type(s)~='string' or #s>200000 or s:sub(1,8)~='NEMESIS1' then return nil end; local incoming={}; for line in s:gmatch('[^\r\n]+') do if line~='NEMESIS1' then local kind,n,p,note=line:match('^(%a+)\t([^\t]+)\t([123])\t([^\t]*)$'); if not kind or (kind~='players' and kind~='guilds') then return nil end; n=decode(n); note=decode(note); local key=N.entryKey(kind,n); if kind=='players' and key then n=N.playerName(n) end; if not key  or #note>1200 or #incoming>=2000 then return nil end; incoming[#incoming+1]={kind=kind,key=key,name=n,note=note,priority=tonumber(p)} end end; local total=0; for _,v in ipairs(incoming) do if not N.p[v.kind][v.key] then N.p[v.kind][v.key]={name=v.name,note=v.note,priority=v.priority,added=time()}; total=total+1 end end; N.changed(); return total end
local function journalPage(main,fixed,kind,total)
 local pages=math.max(1,math.ceil(total/rowsPerPage))
 local page=math.min(N.listPage[kind] or 1,pages)
 N.listPage[kind]=page
 local footer=listFooter(fixed)
 local pageLabel=text(footer,L('page')..' '..page..'/'..pages,12,muted)
 pageLabel:SetPoint('LEFT',10,0)
 local function turn(newPage)
  N.listPage[kind]=newPage
  main.scroll:SetVerticalScroll(0)
  N.refreshMain()
 end
 local prev=at(footer,'<',417,3,42,function() turn(page-1) end)
 local nextPage=at(footer,'>',465,3,42,function() turn(page+1) end)
 prev:SetEnabled(page>1)
 nextPage:SetEnabled(page<pages)
 return (page-1)*rowsPerPage+1,math.min(page*rowsPerPage,total)
end

local function journalRow(list,index,name,details,action,callback)
 local row=frame(list,515,51,panel)
 row:SetPoint('TOPLEFT',10,-(index-1)*55)
 row:SetPoint('TOPRIGHT',-10,-(index-1)*55)
 local label=text(row,name,14)
 label:SetPoint('TOPLEFT',8,-6)
 label:SetWidth(330)
 label:SetWordWrap(false)
 local summary=text(row,details,11,muted)
 summary:SetPoint('BOTTOMLEFT',8,7)
 summary:SetWidth(330)
 summary:SetWordWrap(false)
 local b=button(row,action,150,28,callback)
 b:SetPoint('RIGHT',-8,0)
 return b
end

local function encounterLog(main,fixed,list,offset)
 local entries=N.p.history
 local unique={}
 for _,e in ipairs(entries) do
  local key=N.playerKey(e.name or e.full)
  if key then unique[key]=true end
 end
 line(fixed,L('historyStats'):format(#entries,count(unique)),4,14)
 at(fixed,L('clear'),10,32,175,function() StaticPopup_Show('NEMESIS_CLEAR') end)
 undoButton(fixed,'players',198,32,312)
 local first,last=journalPage(main,fixed,'history',#entries)
 if #entries==0 then line(list,L('none'),8,13,muted) end
 for i=first,last do
  local e=entries[i]
  local name=e.name or e.full or ''
  local key=N.playerKey(name)
  local details=date('%d.%m %H:%M',e.stamp)..' / '..(e.zone or '')
  local action=N.p.players[key] and 'removeKos' or 'addKos'
  local function toggle()
   if N.p.players[key] then N.remove('players',key) else N.add('players',name) end
  end
  local b=journalRow(list,i-first+1,name,details,L(action),toggle)
  b:SetEnabled(key~=nil)
 end
 list:SetHeight(math.max(34,(last-first+1)*55))
 setListScroll(main,offset)
end

local function recentFights(main,fixed,list,offset)
 line(fixed,L('battleHelp'),4,12,muted)
 at(fixed,L('battleRefresh'),10,57,166,function() N.readBattles(true) end)
 at(fixed,L('battlePaste'),181,57,173,function() N.edit('players') end)
 at(fixed,L('clearBattles'),359,57,155,function() StaticPopup_Show('NEMESIS_CLEAR_BATTLES') end)
 local entries=N.p.battles
 local first,last=journalPage(main,fixed,'battles',#entries)
 if #entries==0 then line(list,L('battleEmpty'),8,13,muted) end
 for i=first,last do
  local e=entries[i]
  local key=N.playerKey(e.name)
  local details=L(e.verified and 'battleVerified' or 'battleCandidate')..' / '..date('%d.%m %H:%M',e.stamp)
  local function edit()
   N.edit('players',N.p.players[key] and key or nil,e.name)
  end
  local b=journalRow(list,i-first+1,e.name,details,L(N.p.players[key] and 'inKos' or 'addKos'),edit)
  b:SetEnabled(key~=nil)
 end
 list:SetHeight(math.max(34,(last-first+1)*55))
 setListScroll(main,offset)
end

local function dropdown(f,key,y,values)
 line(f,L(key),y,13)
 local toggle=at(f,L(N.s[key])..'  v',10,y+20,230)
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
   option.label:SetTextColor(unpack(option.selected and red or accent))
  end
 end
 for i,value in ipairs(values) do
  options[i]=at(menu,L(value),4,4+(i-1)*29,222,function()
   N.s[key]=value
   menu:Hide()
   toggle.label:SetText(L(value)..'  v')
   updateSelection()
   settingChanged(key)
  end)
 end
 updateSelection()
 return y+60
end

local function transferPage(fixed)
 line(fixed,L('copy'),8,12,muted)
 local scroll=CreateFrame('ScrollFrame',nil,fixed,'UIPanelScrollFrameTemplate')
 scroll:SetPoint('TOPLEFT',10,-37)
 scroll:SetPoint('BOTTOMRIGHT',-29,48)
 local e=CreateFrame('EditBox',nil,scroll)
 e:SetMultiLine(true)
 e:SetAutoFocus(false)
 e:SetFontObject(ChatFontNormal)
 e:SetWidth(math.max(470,scroll:GetWidth()))
 e:SetTextInsets(5,5,5,5)
 e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
 scroll:SetScrollChild(e)
 scroll:SetScript('OnSizeChanged',function(_,w) e:SetWidth(math.max(1,w)) end)
 e:SetText(N.exportData())
 local footer=listFooter(fixed)
 at(footer,L('selectAll'),10,3,175,function() e:SetFocus(); e:HighlightText() end)
 at(footer,L('import'),190,3,325,function()
  local n=N.importData(e:GetText())
  N.msg(n and (L('importOK')..': '..n) or L('importBad'),true)
 end)
end

function N.refreshMain()
 if not N.main or not N.main:IsShown() then return end
 local main=N.main
 local tab=N.tab
 local sameList=main.renderedTab==tab and (tab~='kos' or main.renderedKoSTab==N.kosTab)
 local offset=sameList and main.scroll:GetVerticalScroll() or 0
 main.renderedTab=tab
 main.renderedKoSTab=N.kosTab
 main.heading:SetText(L(tab))
 main.switch.label:SetText(L(main.settings and 'workspace' or 'configuration'))
 for i,button in ipairs(main.nav) do
  local key=main.tabs[i]
  button.label:SetText(L(key))
  button.selected=key==tab
  button.label:SetTextColor(unpack(button.selected and red or accent))
 end
 if main.settings then
  main.markerCaption:SetText(L('preview'))
  main.markerPreview:SetShown(tab=='visual')
  main.panelPreview:SetShown(tab=='panel')
 end
 local listTab=tab=='kos' or tab=='history' or tab=='battles'
 local content=clearContent(main)
 local controls=(listTab or tab=='overview' or tab=='transfer') and fixedContent(main) or nil
 main.scroll:SetShown(tab~='transfer')
 main.scroll:ClearAllPoints()
 local top=-110
 if tab=='visual' or tab=='panel' then top=-388
 elseif tab=='overview' then top=-288
 elseif tab=='kos' then top=-195
 elseif tab=='history' then top=-181
 elseif tab=='battles' then top=-203 end
 main.scroll:SetPoint('TOPLEFT',210,top)
 main.scroll:SetPoint('BOTTOMRIGHT',-30,listTab and 50 or 19)
 N.renderPanel()
 local f,y=content,8
 if tab=='kos' then records(main,controls,content,N.kosTab,offset); return
 elseif tab=='history' then encounterLog(main,controls,content,offset); return
 elseif tab=='battles' then recentFights(main,controls,content,offset); return
 elseif tab=='transfer' then transferPage(controls); return
 elseif tab=='overview' then
  line(controls,L('players')..': '..count(N.p.players)..'     '..L('guilds')..': '..count(N.p.guilds),8,17)
  line(controls,L('encounters')..': '..#N.p.history..'     '..L('nearby')..': '..count(N.seen),46,15)
  at(controls,L('quick'),10,82,246,function() N.targetAction('add') end)
  at(controls,L('advanced'),265,82,250,function() N.targetAction('edit') end)
  at(controls,L('addGuild'),10,118,246,function() N.targetAction('guild') end)
  at(controls,L('showPanel'),265,118,250,N.togglePanel)
  line(f,L('nearby'),y,16)
  y=y+30
  for i,e in ipairs(N.rows()) do
   if i>8 then break end
   line(f,e.id.name..' / '..L(e.active and 'active' or 'lost'),y,13,e.active and N.color(e.id,e.kind) or N.s.lostColor)
   y=y+24
  end
  line(f,L('safetyHint'),y+20,12,muted)
  f:SetHeight(y+85)
  setListScroll(main,offset)
  return
 elseif tab=='visual' then
  y=choice(f,'preset',y,{'icon','frame','both'}); y=choice(f,'mark',y,{'logo','skull'}); y=range(f,'markSize',y,16,96,4); local offsetSlider; y,offsetSlider=range(f,'markOffset',y,-30,100,2); at(f,'- 10',10,y,90,function() offsetSlider:SetValue(math.max(-30,N.s.markOffset-10)) end); at(f,'+ 10',110,y,90,function() offsetSlider:SetValue(math.min(100,N.s.markOffset+10)) end); y=y+36; y=range(f,'markAlpha',y,.2,1,.05); y=check(f,'pulse',y); for _,k in ipairs({'activeColor','friendlyColor','guildColor'}) do y=colorSetting(f,k,y) end

 elseif tab=='panel' then
  y=choice(f,'mode',y,{'auto','always','manual'}); y=choice(f,'sort',y,{'priority','alpha','recent'}); y=check(f,'locked',y); y=range(f,'panelScale',y,.6,1.6,.05); y=range(f,'panelAlpha',y,.3,1,.05); y=range(f,'panelWidth',y,280,500,10); y=range(f,'maxRows',y,3,16,1); y=range(f,'grace',y,1,5,1); y=range(f,'lostAfter',y,10,180,5); y=colorSetting(f,'lostColor',y); at(f,L('showPanel'),10,y,220,N.togglePanel); y=y+40
 elseif tab=='alerts' then
  for _,k in ipairs({'sound','banner','flash','chat'}) do y=check(f,k,y) end; y=dropdown(f,'soundType',y,N.soundChoices()); y=range(f,'cooldown',y,15,300,5); y=range(f,'globalCooldown',y,2,30,1); at(f,L('test'),10,y,160,function() N.alert({name='Darkblade',full='demo'},{sound=true},true) end); y=y+42
 elseif tab=='general' then
  y=dropdown(f,'language',y,{'auto','ru','en'}); line(f,L('activeProfile'):format(L(N.p==N.db.profiles.account and 'account' or 'character'),count(N.p.players),count(N.p.guilds)),y,14); y=y+33; y=choice(f,'scope',y,{'account','character'}); y=check(f,'minimap',y); y=check(f,'context',y); line(f,L('contextHint'),y,11,muted); y=y+30; line(f,L('profileHint'),y,12,muted); y=y+43; line(f,L('toggleHint'),y,12,muted); y=y+52; at(f,L('diagnostics'),10,y,210,N.debug); at(f,L('reset'),235,y,230,function() StaticPopup_Show('NEMESIS_RESET') end); y=y+45
 elseif tab=='journals' then
  y=check(f,'history',y)
  y=range(f,'historyLimit',y,50,1000,50)
  y=check(f,'battleHistory',y)
  line(f,L('battleHelp'),y,12,muted)
  y=y+60
 end; f:SetHeight(math.max(480,y+10))
end
function N.openMain(tab)
 if not N.workWindow then return end
 if tab=='players' or tab=='guilds' then
  N.kosTab=tab
  tab='kos'
 end
 tab=tab or N.workWindow.lastTab
 local window=N.workWindow
 for _,key in ipairs(settingsTabs) do
  if key==tab then window=N.settingsWindow; break end
 end
 if N.main~=window then N.main:Hide() end
 N.main=window
 N.tab=tab
 window.lastTab=tab
 window:Show()
 N.refreshMain()
end

function N.toggleMain()
 if not N.main then return end
 if N.main:IsShown() then N.main:Hide() else N.openMain() end
end

local function applyWindowSize(window)
 local maxWidth=math.max(800,UIParent:GetWidth())
 local maxHeight=math.max(550,UIParent:GetHeight())
 window:SetResizeBounds(800,550,maxWidth,maxHeight)
 window:SetSize(math.max(800,math.min(maxWidth,N.s[window.widthKey])),
                math.max(550,math.min(maxHeight,N.s[window.heightKey])))
end

local function buildWindow(tabs,settings)
 local f=frame(UIParent,800,550)
 f.settings=settings
 f.tabs=tabs
 f.lastTab=settings and 'general' or 'overview'
 f.widthKey=settings and 'settingsWidth' or 'mainWidth'
 f.heightKey=settings and 'settingsHeight' or 'mainHeight'
 f:SetFrameStrata('DIALOG')
 f:SetPoint('CENTER')
 f:EnableMouse(true)
 f:SetResizable(true)
 applyWindowSize(f)
 local header=CreateFrame('Frame',nil,f)
 header:SetPoint('TOPLEFT')
 header:SetPoint('TOPRIGHT')
 header:SetHeight(62)
 drag(f,header)
 local logo=header:CreateTexture(nil,'ARTWORK')
 logo:SetTexture(N.logo)
 logo:SetPoint('LEFT',14,0)
 logo:SetSize(44,44)
 local name=text(header,'NEMESIS',24,{.94,.95,.97})
 name:SetPoint('TOPLEFT',70,-10)
 local subtitle=text(header,'Personal PvP Assistant / '..N.version,11,muted)
 subtitle:SetPoint('TOPLEFT',70,-38)
 local close=button(header,'X',31,29,function() f:Hide() end)
 close:SetPoint('RIGHT',-13,0)
 f.switch=button(header,L(settings and 'workspace' or 'configuration'),145,29,function()
  N.openMain(settings and N.workWindow.lastTab or N.settingsWindow.lastTab)
 end)
 f.switch:SetPoint('RIGHT',close,'LEFT',-9,0)
 local sidebar=frame(f,190,477,{.085,.095,.115,1})
 sidebar:SetPoint('TOPLEFT',8,-64)
 sidebar:SetPoint('BOTTOMLEFT',8,9)
 f.nav={}
 for i,key in ipairs(tabs) do
  local b=at(sidebar,L(key),5,7+(i-1)*40,180,function() N.openMain(key) end)
  b.label:ClearAllPoints()
  b.label:SetPoint('LEFT',10,0)
  f.nav[i]=b
 end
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
  N.s[f.widthKey]=f:GetWidth()
  N.s[f.heightKey]=f:GetHeight()
 end
 grip:SetScript('OnMouseDown',function(_,mouse)
  if mouse=='LeftButton' then resizing=true; f:StartSizing('BOTTOMRIGHT') end
 end)
 grip:SetScript('OnMouseUp',stopResize)
 f:SetScript('OnHide',function() stopResize(); N.renderPanel() end)
 f:Hide()
 return f
end

local function buildPreviews(f)
 local demo=frame(f,540,270,panel); demo:SetPoint('TOPLEFT',210,-110); f.markerPreview=demo; local lab=text(demo,L('preview'),12,muted); lab:SetPoint('TOPLEFT',10,-8); f.markerCaption=lab
 local hp=frame(demo,112,18,{.20,.06,.07,1}); hp:SetPoint('BOTTOM',0,36); local nm=text(hp,'Darkblade',11); nm:SetPoint('CENTER'); local im=demo:CreateTexture(nil,'ARTWORK'); local kos=text(demo,'KoS',11,red); kos:SetPoint('BOTTOM',hp,'TOP',0,1)
 demo:SetScript('OnUpdate',function() local c=N.s.activeColor; local preset=N.s.preset; im:ClearAllPoints(); im:SetPoint('BOTTOM',hp,'TOP',0,N.s.markOffset+(preset=='both' and 14 or 0)); im:SetTexture(N.s.mark=='skull' and 'Interface\\TargetingFrame\\UI-RaidTargetingIcon_8' or N.logo); im:SetSize(N.s.markSize,N.s.markSize); im:SetShown(preset~='frame'); local alpha=N.s.markAlpha*(N.s.pulse and (.72+.28*math.sin(GetTime()*5)) or 1); im:SetAlpha(alpha); kos:SetShown(preset=='both'); kos:SetAlpha(alpha); kos:SetTextColor(unpack(c)); hp:SetBackdropBorderColor(unpack(preset=='icon' and edge or c)); end); demo:Hide()
 local outer=frame(f,540,270,panel); outer:SetPoint('TOPLEFT',210,-110); f.panelPreview=outer
 local caption=text(outer,L('preview')..' / '..L('previewHint'),12,muted); caption:SetPoint('TOPLEFT',10,-8)
 local sample=frame(outer,330,146); sample:SetPoint('CENTER',0,-8); local logo2=sample:CreateTexture(nil,'ARTWORK'); logo2:SetTexture(N.logo); logo2:SetSize(26,26); logo2:SetPoint('TOPLEFT',8,-6); local tt=text(sample,'NEMESIS',13); tt:SetPoint('TOPLEFT',40,-11); local stat=text(sample,'1 / 2',10,muted); stat:SetPoint('TOPRIGHT',-12,-12)
 local sampleRows={}; for i,name in ipairs({'Darkblade Ash','Silverwind Frost'}) do local r=frame(sample,310,36,panel); r:SetPoint('TOPLEFT',6,-38-(i-1)*39); local n=text(r,name,13); n:SetPoint('TOPLEFT',12,-5); local d=text(r,i==1 and 'Rogue' or 'Mage',10,muted); d:SetPoint('BOTTOMLEFT',12,5); local st=text(r,'',10); st:SetPoint('RIGHT',-15,0); sampleRows[i]={row=r,name=n,state=st} end
 local footer=text(sample,L('previewHint'),10,muted); footer:SetPoint('BOTTOMLEFT',10,9)
 function N.updatePanelPreview() if not outer:IsShown() then return end; local scale=math.min(N.s.panelScale,520/N.s.panelWidth,230/146); sample:SetScale(scale); sample:SetWidth(N.s.panelWidth); sample:SetAlpha(N.s.panelAlpha); footer:SetText(L('previewHint')); caption:SetText(L('preview')..' / '..L('previewHint')..(scale<N.s.panelScale and ' (fit)' or '')); for i,r in ipairs(sampleRows) do local c=i==1 and N.s.activeColor or N.s.lostColor; r.row:SetWidth(N.s.panelWidth-12); r.row:SetBackdropColor(c[1]*.15+.04,c[2]*.15+.04,c[3]*.15+.04,1); r.row:SetBackdropBorderColor(c[1]*.55,c[2]*.55,c[3]*.55,1); r.name:SetTextColor(unpack(c)); r.state:SetText(i==1 and L('active') or '12 '..L('seconds')); r.state:SetTextColor(unpack(c)) end end
 outer:Hide()
end

function N.buildMain()
 N.searches={}
 N.listPage={}
 N.listReveal={}
 N.kosTab='players'
 N.tab='overview'
 N.workWindow=buildWindow(workTabs,false)
 N.settingsWindow=buildWindow(settingsTabs,true)
 N.main=N.workWindow
 buildPreviews(N.settingsWindow)
end
function N.debug() local n=count(N.tokens); N.msg('API '..tostring(select(4,GetBuildInfo()))..' | nameplates='..n..' | KoS='..count(N.seen)..' | combat='..tostring(N.combat())..' | openWorld='..tostring(N.openWorld())..' | secrets='..tostring(type(issecretvalue)=='function')); for k,v in pairs(N.errors) do N.msg(k..': '..v) end end
function N.buildUI()
 N.buildPanel(); N.buildMain(); N.buildMinimap(); N.buildNotice(); local p=N.s.position; N.enemyPanel:ClearAllPoints(); N.enemyPanel:SetPoint(p[1],UIParent,p[2],p[3],p[4]); N.ready=true
 StaticPopupDialogs.NEMESIS_CLEAR_BATTLES={text=L('clearConfirm'),button1=YES,button2=NO,OnAccept=function() wipe(N.p.battles); N.refreshMain() end,timeout=0,whileDead=true,hideOnEscape=true}
 StaticPopupDialogs.NEMESIS_CLEAR={text=L('clearConfirm'),button1=YES,button2=NO,OnAccept=function() wipe(N.p.history); N.refreshMain() end,timeout=0,whileDead=true,hideOnEscape=true}
 StaticPopupDialogs.NEMESIS_RESET={text=L('resetConfirm'),button1=YES,button2=NO,OnAccept=function() N.db.settings=N.copy(N.defaults); N.s=N.db.settings; N.manualVisible=nil; N.suppressed=false; N.enemyPanel:ClearAllPoints(); N.enemyPanel:SetPoint('CENTER',UIParent,'CENTER',330,90); N.positionMini(); applyWindowSize(N.workWindow); applyWindowSize(N.settingsWindow); N.switchProfile() end,timeout=0,whileDead=true,hideOnEscape=true}
end
SLASH_NEMESIS1='/nemesis'; SLASH_NEMESIS2='/kos'; SlashCmdList.NEMESIS=function(msg)
 local cmd,arg=msg:match('^%s*(%S*)%s*(.-)%s*$'); cmd=cmd:lower(); if cmd=='' then N.toggleMain() elseif cmd=='add' then if arg=='' then N.targetAction('add') else N.add('players',arg) end elseif cmd=='remove' then if arg=='' then N.targetAction('remove') else N.remove('players',N.playerKey(arg) or '') end elseif cmd=='edit' then if arg=='' then N.targetAction('edit') else N.edit('players',N.playerKey(arg),arg) end elseif cmd=='guild' then if arg=='' then N.targetAction('guild') else N.add('guilds',arg) end elseif cmd=='unguild' then N.remove('guilds',N.key(arg) or '') elseif cmd=='toggle' then N.targetAction('toggle') elseif cmd=='panel' then N.togglePanel() elseif cmd=='settings' then N.openMain('general') elseif cmd=='test' then N.alert({name='Darkblade',full='demo'},{},true) elseif cmd=='battles' then N.openMain('battles') elseif cmd=='debug' then N.debug() elseif cmd=='undo' then N.restore() else N.msg('/kos add [name] | remove [name] | edit [name] | guild [name] | unguild [name] | toggle | panel | settings | test | debug | undo') end
end
