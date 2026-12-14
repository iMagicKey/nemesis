local _,N=...
local L=N.L
local bg={.075,.083,.10,1}; local panel={.12,.13,.16,1}; local edge={.23,.25,.30,1}; local muted={.62,.65,.71}; local accent={.78,.81,.88}; local red={1,.32,.34}
local function paint(f,c,b) if f.SetBackdrop then f:SetBackdrop({bgFile='Interface\\Buttons\\WHITE8X8',edgeFile='Interface\\Buttons\\WHITE8X8',edgeSize=1}); f:SetBackdropColor(unpack(c)); f:SetBackdropBorderColor(unpack(b or edge)) end end
local function frame(parent,w,h,c) local f=CreateFrame('Frame',nil,parent,'BackdropTemplate'); f:SetSize(w,h); paint(f,c or bg); return f end
local function text(parent,s,size,color) local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormal'); local font= f:GetFont(); local ru=L('save')=='Сохранить'; if ru then local ok,result=pcall(f.SetFont,f,'Fonts\\FRIZQT___CYR.TTF',size or 12,''); if not ok or result==false then f:SetFont(font,size or 12,'') end else f:SetFont(font,size or 12,'') end; f:SetTextColor(unpack(color or accent)); f:SetText(s or ''); f:SetJustifyH('LEFT'); return f end
local function button(parent,s,w,h,fn,template) local b=CreateFrame('Button',nil,parent,template or 'BackdropTemplate'); b:SetSize(w,h or 26); b:EnableMouse(true); b:RegisterForClicks('LeftButtonUp'); if b.SetBackdrop then paint(b,panel) else local t=b:CreateTexture(nil,'BACKGROUND'); t:SetAllPoints(); t:SetColorTexture(unpack(panel)) end; b.label=text(b,s,12); b.label:SetPoint('CENTER'); b:SetScript('OnEnter',function(self) self.label:SetTextColor(1,1,1) end); b:SetScript('OnLeave',function(self) self.label:SetTextColor(unpack(accent)) end); if fn then b:SetScript('OnClick',fn) end; return b end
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
 local f=frame(UIParent,330,100); f:SetFrameStrata('MEDIUM'); f:SetPoint('CENTER',UIParent,'CENTER',330,90); N.enemyPanel=f
 local header=CreateFrame('Frame',nil,f); header:SetPoint('TOPLEFT'); header:SetPoint('TOPRIGHT'); header:SetHeight(38)
 local logo=header:CreateTexture(nil,'ARTWORK'); logo:SetTexture(N.logo); logo:SetSize(26,26); logo:SetPoint('LEFT',8,0)
 f.title=text(header,'NEMESIS',13,{.95,.96,.98}); f.title:SetPoint('LEFT',40,0)
 f.status=text(header,'',10,muted); f.status:SetPoint('RIGHT',-58,0)
 local settings=button(header,'...' ,24,23,function() N.openMain('panel') end); settings:SetPoint('RIGHT',-30,0)
 local close=button(header,'×',24,23,function() N.manualVisible=false; N.suppressed=true; N.previewPanel=nil; N.renderPanel() end); close:SetPoint('RIGHT',-4,0)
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
 f.footer=text(f,'',10,muted); f.footer:SetPoint('BOTTOMLEFT',10,9); f.prev=button(f,'‹',24,22,function() N.page=math.max(1,N.page-1); N.renderPanel() end); f.prev:SetPoint('BOTTOMRIGHT',-31,5); f.next=button(f,'›',24,22,function() N.page=N.page+1; N.renderPanel() end); f.next:SetPoint('BOTTOMRIGHT',-5,5); f:Hide()
end
function N.renderPanel()
 local f=N.enemyPanel; if not f then return end; local rows=N.rows(); local realCount=#rows; local active=0; for _,r in ipairs(rows) do if r.active then active=active+1 end end
 if realCount==0 then N.suppressed=false end; if realCount>0 and (N.previousCount or 0)==0 then N.previewPanel=nil; N.suppressed=false; if N.s.mode~='manual' then N.manualVisible=nil end end; N.previousCount=realCount
 local show; if N.s.mode=='manual' then show=N.manualVisible; if show==nil then show=#rows>0 end elseif N.s.mode=='always' then show=N.manualVisible~=false else show=#rows>0 and not N.suppressed; if #rows==0 then N.manualVisible=nil end end; if N.previewPanel then show=true end
 f:SetShown(show); f:SetWidth(N.s.panelWidth); f:SetScale(N.s.panelScale); f:SetAlpha(N.s.panelAlpha); f.status:SetText(active..' / '..#rows)
 local per=math.max(1,math.min(16,N.s.maxRows)); local pages=math.max(1,math.ceil(#rows/per)); N.page=math.min(pages,N.page); local displayed=math.min(per,math.max(0,#rows-(N.page-1)*per)); f:SetHeight(68+displayed*39)
 for i,r in ipairs(f.rows) do local e=i<=per and rows[(N.page-1)*per+i] or nil; r.entry=e; r.demo=false; r:SetShown(e~=nil); if e then local color=e.active and N.color(e.id,e.kind) or N.s.lostColor; r:ClearAllPoints(); r:SetPoint('TOPLEFT',f,'TOPLEFT',6,-38-(i-1)*39); r:SetWidth(N.s.panelWidth-12); r:SetBackdropColor(color[1]*.15+.04,color[2]*.15+.04,color[3]*.15+.04,1); r:SetBackdropBorderColor(color[1]*.55,color[2]*.55,color[3]*.55,1); r.name:SetText(e.id.name); r.name:SetTextColor(unpack(color)); r.detail:SetText((e.id.class or '')..(e.id.level and ' · '..e.id.level or '')..(e.id.guild and ' · '..e.id.guild or '')); r.detail:SetWidth(N.s.panelWidth-142); r.detail:SetWordWrap(false); r.state:SetText(e.active and L('active') or math.floor(GetTime()-e.last)..' '..L('seconds')); r.state:SetTextColor(unpack(color)); r.cross:SetTextColor(unpack(e.active and not N.combat() and accent or muted)) end end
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
local tabs={'overview','players','guilds','history','battles','visual','panel','alerts','general','transfer'}
local function clearContent() local old=N.main.content; if old then old:Hide(); old:SetParent(nil) end; local f=CreateFrame('Frame',nil,N.main.scroll); f:SetSize(550,1); N.main.scroll:SetScrollChild(f); N.main.scroll:SetVerticalScroll(0); N.main.content=f; return f end
local function line(f,s,y,sz,c) local t=text(f,s,sz or 12,c); t:SetPoint('TOPLEFT',10,-y); t:SetWidth(518); t:SetWordWrap(true); return t end
local function at(f,s,x,y,w,fn) local b=button(f,s,w,27,fn); b:SetPoint('TOPLEFT',x,-y); return b end
local function settingChanged(k) if k=='scope' then N.switchProfile() elseif k=='mode' then N.manualVisible=nil; N.suppressed=false; N.previewPanel=nil; N.renderPanel() elseif k=='minimap' then N.positionMini() else N.scan() end; if k=='language' then N.refreshMain() end end
local function check(f,k,y) local b=CreateFrame('CheckButton',nil,f,'UICheckButtonTemplate'); b:SetSize(24,24); b:SetPoint('TOPLEFT',8,-y); b:SetChecked(N.s[k]); local t=text(f,L(k),13); t:SetPoint('LEFT',b,'RIGHT',5,0); b:SetScript('OnClick',function(self) N.s[k]=self:GetChecked() and true or false; settingChanged(k) end); return y+32 end
local function choice(f,k,y,values) line(f,L(k),y,13); local w=math.floor(516/#values); local buttons={}; for i,v in ipairs(values) do local b=at(f,L(v),10+(i-1)*w,y+20,w-4,function() N.s[k]=v; settingChanged(k); for j,b2 in ipairs(buttons) do b2.label:SetTextColor(unpack(N.s[k]==values[j] and red or accent)) end end); b.label:SetTextColor(unpack(N.s[k]==v and red or accent)); buttons[i]=b end; return y+58 end
local function range(f,k,y,lo,hi,step) local t=line(f,L(k)..': '..N.s[k],y,13); local s=CreateFrame('Slider',nil,f,'OptionsSliderTemplate'); s:SetPoint('TOPLEFT',14,-y-24); s:SetWidth(485); s:SetHeight(16); s:SetMinMaxValues(lo,hi); s:SetValueStep(step); s:SetObeyStepOnDrag(true); s:SetValue(N.s[k]); if s.Low then s.Low:SetText(tostring(lo)) end; if s.High then s.High:SetText(tostring(hi)) end; if s.Text then s.Text:SetText('') end; s:SetScript('OnValueChanged',function(_,v) v=math.floor(v/step+.5)*step; v=math.floor(v*100+.5)/100; N.s[k]=v; t:SetText(L(k)..': '..v); settingChanged(k) end); return y+63,s end
local function colorSetting(f,k,y) local t=line(f,L(k),y,13); local sw=at(f,'',360,y-5,66,function() if not ColorPickerFrame or not ColorPickerFrame.SetupColorPickerAndShow then return end; local old=N.copy(N.s[k]); local function apply() local r,g,b=ColorPickerFrame:GetColorRGB(); N.s[k]={r,g,b}; t:SetTextColor(r,g,b); N.scan() end; ColorPickerFrame:SetupColorPickerAndShow({r=old[1],g=old[2],b=old[3],hasOpacity=false,swatchFunc=apply,cancelFunc=function() N.s[k]=old; t:SetTextColor(unpack(old)); N.scan() end}) end); local tex=sw:CreateTexture(nil,'ARTWORK'); tex:SetPoint('TOPLEFT',4,-4); tex:SetPoint('BOTTOMRIGHT',-4,4); tex:SetColorTexture(unpack(N.s[k])); t:SetTextColor(unpack(N.s[k])); sw:SetScript('OnUpdate',function() tex:SetColorTexture(unpack(N.s[k])) end); return y+36 end
local function records(f,kind)
 local search=input(f,240); search:SetPoint('TOPLEFT',10,-8); search:SetText(N.searches[kind] or ''); local hint=text(f,L('search'),11,muted); hint:SetPoint('LEFT',search,'RIGHT',7,0)
 at(f,'+ '..L('add'),385,8,130,function() N.edit(kind) end); at(f,L('undo'),10,42,200,N.restore)
 local list=CreateFrame('Frame',nil,f); list:SetPoint('TOPLEFT',0,-80); list:SetWidth(540); local rows={}
 local function update()
  local q=N.key(search:GetText()) or ''; N.searches[kind]=search:GetText(); local keys={}; for k,r in pairs(N.p[kind]) do if q=='' or k:find(q,1,true) or (N.key(r.note) or ''):find(q,1,true) then keys[#keys+1]=k end end; table.sort(keys)
  local page=N.listPage[kind] or 1; local pages=math.max(1,math.ceil(#keys/12)); page=math.min(page,pages); N.listPage[kind]=page
  for _,r in ipairs(rows) do r:Hide() end
  for i=1,math.min(12,#keys-(page-1)*12) do local k=keys[(page-1)*12+i]; local data=N.p[kind][k]; local r=rows[i]; if not r then r=frame(list,515,43,panel); r:SetPoint('TOPLEFT',10,-(i-1)*47); r.name=text(r,'',14); r.name:SetPoint('TOPLEFT',9,-5); r.note=text(r,'',10,muted); r.note:SetPoint('BOTTOMLEFT',9,5); r.note:SetWidth(320); r.note:SetWordWrap(false); r.edit=button(r,L('edit'),85,27,function() N.edit(kind,r.key) end); r.edit:SetPoint('RIGHT',-94,0); r.del=button(r,'×',35,27,function() N.remove(kind,r.key) end); r.del:SetPoint('RIGHT',-6,0); rows[i]=r end; r.key=k; r.name:SetText(data.name..'  ·  P'..(data.priority or 2)); r.note:SetText(data.note or ''); r:Show() end
  if not list.pager then list.pager=text(list,'',12,muted); list.pager:SetPoint('TOPLEFT',10,-570); local prev=at(list,'‹',405,563,50,function() N.listPage[kind]=math.max(1,(N.listPage[kind] or 1)-1); update() end); local next=at(list,'›',462,563,50,function() N.listPage[kind]=(N.listPage[kind] or 1)+1; update() end) end
  list.pager:SetText(L('count')..': '..#keys..'   •   '..L('page')..' '..page..'/'..pages); f:SetHeight(690)
 end
 search:SetScript('OnTextChanged',function() N.listPage[kind]=1; update() end); update()
end
function N.edit(kind,key,defaultName)
 if not N.main then return end; if N.editor then N.editor:Hide() end
 local profile=N.p
 local old=key and profile[kind][key]; local restoreMain=N.main:IsShown(); if restoreMain then N.main:Hide() end; local r=old and N.copy(old) or {name=defaultName or '',note='',priority=2}; local f=frame(UIParent,510,565); f:SetFrameStrata('DIALOG'); f:SetPoint('CENTER'); f:SetFrameStrata('FULLSCREEN_DIALOG'); f:EnableMouse(true); N.editor=f; local head=CreateFrame('Frame',nil,f); head:SetPoint('TOPLEFT'); head:SetPoint('TOPRIGHT'); head:SetHeight(48); drag(f,head); local heading=title(head,(old and L('edit') or L('add'))..' · '..L(kind),16,-13); heading:SetWidth(430); heading:SetWordWrap(false); f:SetScript('OnHide',function() if restoreMain then N.main:Show(); N.refreshMain() end end); local x=button(f,'×',28,25,function() f:Hide() end); x:SetPoint('TOPRIGHT',-9,-10)
 local nameLabel=text(f,kind=='players' and L('nameHint') or L('name'),12); nameLabel:SetPoint('TOPLEFT',12,-53); nameLabel:SetWidth(465); local name=input(f,460); name:SetPoint('TOPLEFT',12,-73); name:SetText(r.name or ''); if old then name:Disable() end
 line(f,L('note'),108); local note=input(f,460); note:SetPoint('TOPLEFT',12,-128); note:SetMaxLetters(300); note:SetText(r.note or '')
 line(f,L('priority'),165); local priority=input(f,80); priority:SetPoint('TOPLEFT',12,-185); priority:SetNumeric(true); priority:SetText(tostring(r.priority or 2)); priority:SetMaxLetters(1)
 local fields={{'perSound','sound'},{'perBanner','banner'},{'perFlash','flash'},{'perChat','chat'},{'perMark','markEnabled'}}; for i,a in ipairs(fields) do local k=a[2]; local y=224+(i-1)*32; local t=text(f,L(a[1]),12); t:SetPoint('TOPLEFT',12,-y-5); local b; local function label() return L(r[k]==nil and 'inherit' or r[k] and 'on' or 'off') end; b=at(f,label(),310,y,155,function() if r[k]==nil then r[k]=true elseif r[k] then r[k]=false else r[k]=nil end; b.label:SetText(label()) end) end
 local b; local function presetLabel() return L(r.preset or 'inherit') end; line(f,L('visual'),393); b=at(f,presetLabel(),310,388,155,function() local values={'inherit','icon','frame','both'}; local idx=1; for i,v in ipairs(values) do if v==(r.preset or 'inherit') then idx=i end end; local v=values[idx%#values+1]; r.preset=v~='inherit' and v or nil; b.label:SetText(presetLabel()) end)
 local sb,mb; sb=at(f,L(r.soundType or 'inherit'),310,425,155,function() local values={'inherit','alert','chime','drum'}; local idx=1; for i,v in ipairs(values) do if v==(r.soundType or 'inherit') then idx=i end end; local v=values[idx%#values+1]; r.soundType=v~='inherit' and v or nil; sb.label:SetText(L(v)) end); line(f,L('soundType'),431); mb=at(f,L(r.mark or 'inherit'),310,461,155,function() local values={'inherit','logo','skull'}; local idx=1; for i,v in ipairs(values) do if v==(r.mark or 'inherit') then idx=i end end; local v=values[idx%#values+1]; r.mark=v~='inherit' and v or nil; mb.label:SetText(L(v)) end); line(f,L('mark'),467)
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
   N.msg(L('saved')..': '..(old.name or key))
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
function N.refreshMain()
 if not N.main or not N.main:IsShown() then return end; local main=N.main; main.heading:SetText(L(N.tab)); for i,b in ipairs(main.nav) do b.label:SetText(L(tabs[i])); b.label:SetTextColor(unpack(tabs[i]==N.tab and red or accent)) end
 local f=clearContent(); local y=8; local tab=N.tab; main.markerPreview:SetShown(tab=='visual'); main.panelPreview:SetShown(tab=='panel'); main.scroll:ClearAllPoints(); main.scroll:SetPoint('TOPLEFT',210,(tab=='visual' or tab=='panel') and -388 or -110); main.scroll:SetPoint('BOTTOMRIGHT',-30,15); N.renderPanel()
 if tab=='players' or tab=='guilds' then records(f,tab); return
 elseif tab=='overview' then
  line(f,L('players')..': '..count(N.p.players)..'     '..L('guilds')..': '..count(N.p.guilds),y,17); y=y+38; line(f,L('encounters')..': '..#N.p.history..'     '..L('nearby')..': '..count(N.seen),y,15); y=y+36
  at(f,L('quick'),10,y,246,function() N.targetAction('add') end); at(f,L('advanced'),265,y,250,function() N.targetAction('edit') end); y=y+36; at(f,L('addGuild'),10,y,246,function() N.targetAction('guild') end); at(f,L('showPanel'),265,y,250,N.togglePanel); y=y+50
  line(f,L('nearby'),y,16); y=y+30; for i,e in ipairs(N.rows()) do if i>8 then break end; line(f,e.id.name..'  ·  '..L(e.active and 'active' or 'lost'),y,13,e.active and N.color(e.id,e.kind) or N.s.lostColor); y=y+24 end
  y=y+20; line(f,L('safetyHint'),y,12,muted); y=y+65
 elseif tab=='history' then
  y=check(f,'history',y); y=range(f,'historyLimit',y,50,1000,50); at(f,L('clear'),10,y,170,function() StaticPopup_Show('NEMESIS_CLEAR') end); y=y+40; for i,e in ipairs(N.p.history) do if i>200 then break end; line(f,date('%d.%m %H:%M',e.stamp)..'  ·  '..e.name..'  ·  '..(e.zone or ''),y,12); y=y+25 end
 elseif tab=='battles' then
  y=check(f,'battleHistory',y); line(f,L('battleHint'),y,12,muted); y=y+58
  at(f,L('battleRefresh'),10,y,246,function() N.readBattles(true) end); at(f,L('battlePaste'),265,y,250,function() N.edit('players') end); y=y+36
  at(f,L('clearBattles'),10,y,246,function() StaticPopup_Show('NEMESIS_CLEAR_BATTLES') end); y=y+40
  if #N.p.battles==0 then line(f,L('battleEmpty'),y,13,muted); y=y+30 end
  for i,e in ipairs(N.p.battles) do if i>80 then break end; local row=frame(f,515,55,panel); row:SetPoint('TOPLEFT',10,-y); local nm=text(row,e.name,14); nm:SetPoint('TOPLEFT',8,-6); nm:SetWidth(330); nm:SetWordWrap(false); local dt=text(row,L(e.verified and 'battleVerified' or 'battleCandidate')..' · '..date('%d.%m %H:%M',e.stamp),10,muted); dt:SetPoint('BOTTOMLEFT',8,7); local exists=N.p.players[N.playerKey(e.name)]; local b=button(row,exists and L('inKos') or '+ KoS',90,28,function() N.edit('players',N.p.players[N.playerKey(e.name)] and N.playerKey(e.name) or nil,e.name) end); b:SetPoint('RIGHT',-8,0); y=y+60 end
 elseif tab=='visual' then
  y=choice(f,'preset',y,{'icon','frame','both'}); y=choice(f,'mark',y,{'logo','skull'}); y=range(f,'markSize',y,16,96,4); local offsetSlider; y,offsetSlider=range(f,'markOffset',y,-30,100,2); at(f,'- 10',10,y,90,function() offsetSlider:SetValue(math.max(-30,N.s.markOffset-10)) end); at(f,'+ 10',110,y,90,function() offsetSlider:SetValue(math.min(100,N.s.markOffset+10)) end); y=y+36; y=range(f,'markAlpha',y,.2,1,.05); y=check(f,'pulse',y); for _,k in ipairs({'activeColor','friendlyColor','guildColor'}) do y=colorSetting(f,k,y) end

 elseif tab=='panel' then
  y=choice(f,'mode',y,{'auto','always','manual'}); y=choice(f,'sort',y,{'priority','alpha','recent'}); y=check(f,'locked',y); y=range(f,'panelScale',y,.6,1.6,.05); y=range(f,'panelAlpha',y,.3,1,.05); y=range(f,'panelWidth',y,280,500,10); y=range(f,'maxRows',y,3,16,1); y=range(f,'grace',y,1,5,1); y=range(f,'lostAfter',y,10,180,5); y=colorSetting(f,'lostColor',y); at(f,L('showPanel'),10,y,220,N.togglePanel); y=y+40
 elseif tab=='alerts' then
  for _,k in ipairs({'sound','banner','flash','chat'}) do y=check(f,k,y) end; y=choice(f,'soundType',y,{'alert','chime','drum'}); y=range(f,'cooldown',y,15,300,5); y=range(f,'globalCooldown',y,2,30,1); at(f,L('test'),10,y,160,function() N.alert({name='Darkblade',full='demo'},{},true) end); y=y+42
 elseif tab=='general' then
  y=choice(f,'language',y,{'auto','ru','en'}); y=choice(f,'scope',y,{'account','character'}); y=check(f,'minimap',y); y=check(f,'context',y); line(f,L('contextHint'),y,11,muted); y=y+30; line(f,L('profileHint'),y,12,muted); y=y+43; line(f,L('toggleHint'),y,12,muted); y=y+52; at(f,L('diagnostics'),10,y,210,N.debug); at(f,L('reset'),235,y,230,function() StaticPopup_Show('NEMESIS_RESET') end); y=y+45
 elseif tab=='transfer' then
  line(f,L('copy'),y,12,muted); y=y+28; local sf=CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate'); sf:SetPoint('TOPLEFT',10,-y); sf:SetSize(480,290); local e=CreateFrame('EditBox',nil,sf); e:SetMultiLine(true); e:SetAutoFocus(false); e:SetFontObject(ChatFontNormal); e:SetWidth(465); e:SetHeight(280); e:SetTextInsets(5,5,5,5); e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end); sf:SetScrollChild(e); e:SetText(N.exportData()); y=y+310; at(f,L('export'),10,y,170,function() e:SetText(N.exportData()); e:HighlightText(); e:SetFocus() end); at(f,L('import'),190,y,325,function() local n=N.importData(e:GetText()); N.msg(n and (L('importOK')..': '..n) or L('importBad')) end); y=y+40
 end; f:SetHeight(math.max(480,y+10))
end
function N.openMain(tab) if not N.main then return end; N.tab=tab or N.tab or 'overview'; N.main:Show(); N.refreshMain() end
function N.toggleMain() if not N.main then return end; if N.main:IsShown() then N.main:Hide() else N.openMain() end end
function N.buildMain()
 local f=frame(UIParent,800,550); f:SetFrameStrata('DIALOG'); f:SetPoint('CENTER'); N.main=f; N.tab='overview'; N.searches={}; N.listPage={}
 local header=CreateFrame('Frame',nil,f); header:SetPoint('TOPLEFT'); header:SetPoint('TOPRIGHT'); header:SetHeight(62); drag(f,header)
 local logo=header:CreateTexture(nil,'ARTWORK'); logo:SetTexture(N.logo); logo:SetPoint('LEFT',14,0); logo:SetSize(44,44); local t=text(header,'NEMESIS',24,{.94,.95,.97}); t:SetPoint('TOPLEFT',70,-10); local sub=text(header,'Personal PvP Assistant  ·  '..N.version,11,muted); sub:SetPoint('TOPLEFT',70,-38); local close=button(header,'×',31,29,function() f:Hide() end); close:SetPoint('RIGHT',-13,0)
 local sidebar=frame(f,190,477,{.085,.095,.115,1}); sidebar:SetPoint('TOPLEFT',8,-64); f.nav={}; for i,key in ipairs(tabs) do local b=at(sidebar,L(key),5,7+(i-1)*40,180,function() N.openMain(key) end); b.label:ClearAllPoints(); b.label:SetPoint('LEFT',10,0); f.nav[i]=b end
 f.heading=text(f,'',21,{.94,.95,.97}); f.heading:SetPoint('TOPLEFT',216,-72); local scroll=CreateFrame('ScrollFrame',nil,f,'UIPanelScrollFrameTemplate'); scroll:SetPoint('TOPLEFT',210,-110); scroll:SetPoint('BOTTOMRIGHT',-30,15); f.scroll=scroll
 local demo=frame(f,540,270,panel); demo:SetPoint('TOPLEFT',210,-110); f.markerPreview=demo; local lab=text(demo,L('preview'),12,muted); lab:SetPoint('TOPLEFT',10,-8)
 local hp=frame(demo,112,18,{.20,.06,.07,1}); hp:SetPoint('BOTTOM',0,36); local nm=text(hp,'Darkblade',11); nm:SetPoint('CENTER'); local im=demo:CreateTexture(nil,'ARTWORK'); local kos=text(demo,'KoS',11,red); kos:SetPoint('BOTTOM',hp,'TOP',0,1)
 demo:SetScript('OnUpdate',function() local c=N.s.activeColor; local preset=N.s.preset; im:ClearAllPoints(); im:SetPoint('BOTTOM',hp,'TOP',0,N.s.markOffset+(preset=='both' and 14 or 0)); im:SetTexture(N.s.mark=='skull' and 'Interface\\TargetingFrame\\UI-RaidTargetingIcon_8' or N.logo); im:SetSize(N.s.markSize,N.s.markSize); im:SetShown(preset~='frame'); local alpha=N.s.markAlpha*(N.s.pulse and (.72+.28*math.sin(GetTime()*5)) or 1); im:SetAlpha(alpha); kos:SetShown(preset=='both'); kos:SetAlpha(alpha); kos:SetTextColor(unpack(c)); hp:SetBackdropBorderColor(unpack(preset=='icon' and edge or c)); end); demo:Hide()
 local outer=frame(f,540,270,panel); outer:SetPoint('TOPLEFT',210,-110); f.panelPreview=outer
 local caption=text(outer,L('preview')..' · '..L('previewHint'),12,muted); caption:SetPoint('TOPLEFT',10,-8)
 local sample=frame(outer,330,146); sample:SetPoint('CENTER',0,-8); local logo2=sample:CreateTexture(nil,'ARTWORK'); logo2:SetTexture(N.logo); logo2:SetSize(26,26); logo2:SetPoint('TOPLEFT',8,-6); local tt=text(sample,'NEMESIS',13); tt:SetPoint('TOPLEFT',40,-11); local stat=text(sample,'1 / 2',10,muted); stat:SetPoint('TOPRIGHT',-12,-12)
 local sampleRows={}; for i,name in ipairs({'Darkblade Ash','Silverwind Frost'}) do local r=frame(sample,310,36,panel); r:SetPoint('TOPLEFT',6,-38-(i-1)*39); local n=text(r,name,13); n:SetPoint('TOPLEFT',12,-5); local d=text(r,i==1 and 'Rogue' or 'Mage',10,muted); d:SetPoint('BOTTOMLEFT',12,5); local st=text(r,'',10); st:SetPoint('RIGHT',-15,0); sampleRows[i]={row=r,name=n,state=st} end
 local footer=text(sample,L('previewHint'),10,muted); footer:SetPoint('BOTTOMLEFT',10,9)
 function N.updatePanelPreview() if not outer:IsShown() then return end; local scale=math.min(N.s.panelScale,520/N.s.panelWidth,230/146); sample:SetScale(scale); sample:SetWidth(N.s.panelWidth); sample:SetAlpha(N.s.panelAlpha); caption:SetText(L('preview')..' · '..L('previewHint')..(scale<N.s.panelScale and ' (fit)' or '')); for i,r in ipairs(sampleRows) do local c=i==1 and N.s.activeColor or N.s.lostColor; r.row:SetWidth(N.s.panelWidth-12); r.row:SetBackdropColor(c[1]*.15+.04,c[2]*.15+.04,c[3]*.15+.04,1); r.row:SetBackdropBorderColor(c[1]*.55,c[2]*.55,c[3]*.55,1); r.name:SetTextColor(unpack(c)); r.state:SetText(i==1 and L('active') or '12 '..L('seconds')); r.state:SetTextColor(unpack(c)) end end
 outer:Hide(); f:SetScript('OnHide',function() N.renderPanel() end); f:Hide()
end
function N.debug() local n=count(N.tokens); N.msg('API '..tostring(select(4,GetBuildInfo()))..' | nameplates='..n..' | KoS='..count(N.seen)..' | combat='..tostring(N.combat())..' | openWorld='..tostring(N.openWorld())..' | secrets='..tostring(type(issecretvalue)=='function')); for k,v in pairs(N.errors) do N.msg(k..': '..v) end end
function N.buildUI()
 N.buildPanel(); N.buildMain(); N.buildMinimap(); N.buildNotice(); local p=N.s.position; N.enemyPanel:ClearAllPoints(); N.enemyPanel:SetPoint(p[1],UIParent,p[2],p[3],p[4]); N.ready=true
 StaticPopupDialogs.NEMESIS_CLEAR_BATTLES={text=L('clearConfirm'),button1=YES,button2=NO,OnAccept=function() wipe(N.p.battles); N.refreshMain() end,timeout=0,whileDead=true,hideOnEscape=true}
 StaticPopupDialogs.NEMESIS_CLEAR={text=L('clearConfirm'),button1=YES,button2=NO,OnAccept=function() wipe(N.p.history); N.refreshMain() end,timeout=0,whileDead=true,hideOnEscape=true}
 StaticPopupDialogs.NEMESIS_RESET={text=L('resetConfirm'),button1=YES,button2=NO,OnAccept=function() N.db.settings=N.copy(N.defaults); N.s=N.db.settings; N.manualVisible=nil; N.suppressed=false; N.enemyPanel:ClearAllPoints(); N.enemyPanel:SetPoint('CENTER',UIParent,'CENTER',330,90); N.positionMini(); N.switchProfile() end,timeout=0,whileDead=true,hideOnEscape=true}
end
SLASH_NEMESIS1='/nemesis'; SLASH_NEMESIS2='/kos'; SlashCmdList.NEMESIS=function(msg)
 local cmd,arg=msg:match('^%s*(%S*)%s*(.-)%s*$'); cmd=cmd:lower(); if cmd=='' then N.toggleMain() elseif cmd=='add' then if arg=='' then N.targetAction('add') else N.add('players',arg) end elseif cmd=='remove' then if arg=='' then N.targetAction('remove') else N.remove('players',N.playerKey(arg) or '') end elseif cmd=='edit' then if arg=='' then N.targetAction('edit') else N.edit('players',N.playerKey(arg),arg) end elseif cmd=='guild' then if arg=='' then N.targetAction('guild') else N.add('guilds',arg) end elseif cmd=='unguild' then N.remove('guilds',N.key(arg) or '') elseif cmd=='toggle' then N.targetAction('toggle') elseif cmd=='panel' then N.togglePanel() elseif cmd=='settings' then N.openMain('general') elseif cmd=='test' then N.alert({name='Darkblade',full='demo'},{},true) elseif cmd=='battles' then N.openMain('battles') elseif cmd=='debug' then N.debug() elseif cmd=='undo' then N.restore() else N.msg('/kos add [name] | remove [name] | edit [name] | guild [name] | unguild [name] | toggle | panel | settings | test | debug | undo') end
end
