local _,N=...
N.seen={}; N.tokens={}; N.overlays={}; N.failedMarks={}; N.pool={}; N.lastAlert={}; N.lastGlobal=-1e9; N.lastEncounter={}; N.errors={}; N.page=1
local logo='Interface\\AddOns\\Nemesis\\Media\\Logo'
N.logo=logo
local function now() return GetTime() end
local function diagnostic(k) N.errors[k]=(N.errors[k] or 0)+1 end
local historyChanged=false
function N.clearMark(token)
 local f=N.overlays[token]; if not f then return end; N.overlays[token]=nil
 local ok=pcall(function() f:Hide(); f:SetScript('OnUpdate',nil); f:ClearAllPoints() end); if ok then N.pool[#N.pool+1]=f end
end
function N.plate(token)
 if not C_NamePlate or not C_NamePlate.GetNamePlateForUnit then return end
 local p=N.call(C_NamePlate.GetNamePlateForUnit,token); if not p then return end
 local ok,allowed=pcall(function() return not p:IsForbidden() and p:IsShown() end); if ok and N.safe(allowed) and allowed then return p end
end
function N.applyMark(token,id,r,kind)
 if N.failedMarks[token] or r.markEnabled==false then N.clearMark(token); return end
 local p=N.plate(token); if not p then N.clearMark(token); return end
 local f=N.overlays[token]
 local ok=pcall(function()
  if not f then
   f=table.remove(N.pool) or CreateFrame('Frame',nil,UIParent); f:EnableMouse(false); f:SetFrameStrata('HIGH');
   if not f.icon then
    f.icon=f:CreateTexture(nil,'OVERLAY'); f.label=f:CreateFontString(nil,'OVERLAY','GameFontNormalSmall'); f.edges={}; for i=1,4 do f.edges[i]=f:CreateTexture(nil,'OVERLAY') end
   end
   N.overlays[token]=f
  end
  f:ClearAllPoints(); f:SetPoint('CENTER',p,'CENTER'); f:SetSize(112,18); f:SetAlpha(N.s.markAlpha)
  local color=N.color(id,kind); local cr,cg,cb=unpack(color); local preset=r.preset or N.s.preset
  f.icon:ClearAllPoints(); f.icon:SetPoint('BOTTOM',f,'TOP',0,N.s.markOffset+(preset=='both' and 14 or 0)); f.icon:SetSize(N.s.markSize,N.s.markSize); f.icon:SetTexture((r.mark or N.s.mark)=='skull' and 'Interface\\TargetingFrame\\UI-RaidTargetingIcon_8' or logo); f.icon:SetVertexColor(1,1,1); f.icon:SetShown(preset~='frame')
  f.label:ClearAllPoints(); f.label:SetPoint('BOTTOM',f,'TOP',0,1); f.label:SetText('KoS'); f.label:SetTextColor(cr,cg,cb); f.label:SetShown(preset=='both')
  for i,t in ipairs(f.edges) do t:ClearAllPoints(); t:SetColorTexture(cr,cg,cb,.9); if i<=2 then t:SetPoint(i==1 and 'TOPLEFT' or 'BOTTOMLEFT',f,i==1 and 'TOPLEFT' or 'BOTTOMLEFT'); t:SetPoint(i==1 and 'TOPRIGHT' or 'BOTTOMRIGHT',f,i==1 and 'TOPRIGHT' or 'BOTTOMRIGHT'); t:SetHeight(2) else t:SetPoint(i==3 and 'TOPLEFT' or 'TOPRIGHT',f,i==3 and 'TOPLEFT' or 'TOPRIGHT'); t:SetPoint(i==3 and 'BOTTOMLEFT' or 'BOTTOMRIGHT',f,i==3 and 'BOTTOMLEFT' or 'BOTTOMRIGHT'); t:SetWidth(2) end; t:SetShown(preset~='icon') end
  if N.s.pulse then f:SetScript('OnUpdate',function(self) self:SetAlpha(N.s.markAlpha*(.72+.28*math.sin(GetTime()*5))) end) else f:SetScript('OnUpdate',nil) end
  f:Show()
 end)
 if not ok then diagnostic('marker'); N.failedMarks[token]=true; N.clearMark(token) end
end
local alertSounds={
 {'alert',8959}, {'chime',12867}, {'drum',8174},
 {'soundClick','IG_MAINMENU_OPTION_CHECKBOX_ON'},
 {'soundTab','IG_CHARACTER_INFO_TAB'},
 {'soundMenu','IG_MAINMENU_OPEN'},
}
local function soundID(value)
 if type(value)=='string' then value=SOUNDKIT and SOUNDKIT[value] end
 if N.safe(value) and type(value)=='number' then return value end
end
function N.soundChoices()
 local choices={}
 for _,sound in ipairs(alertSounds) do
  if soundID(sound[2]) then choices[#choices+1]=sound[1] end
 end
 return choices
end
function N.playAlertSound(key)
 local fallback=soundID('RAID_WARNING') or 8959
 local selected
 for _,sound in ipairs(alertSounds) do
  if sound[1]==key then selected=soundID(sound[2]); break end
 end
 local id=selected or fallback
 if not N.call(PlaySound,id,'Master') and id~=fallback then N.call(PlaySound,fallback,'Master') end
end
function N.alert(id,r,force)
 if not (N.effective(r,'sound') or N.effective(r,'chat') or N.effective(r,'banner') or N.effective(r,'flash')) then return end
 local t=now(); local key=id.full; if not force then if t-(N.lastAlert[key] or -1e9)<N.s.cooldown or t-N.lastGlobal<N.s.globalCooldown then return end; N.lastAlert[key]=t; N.lastGlobal=t end
 if N.effective(r,'sound') then N.playAlertSound(r.soundType or N.s.soundType) end
 if N.effective(r,'chat') then N.msg(N.L('alertText')..': '..id.name) end
 if N.notify and (N.effective(r,'banner') or N.effective(r,'flash')) then N.notify(id,r) end
end
function N.log(id,r,kind)
 if not N.s.history then return end
 local t=now(); if t-(N.lastEncounter[id.full] or -1e9)<N.s.lostAfter then return end; N.lastEncounter[id.full]=t
 local entry={name=id.name,full=id.full,guild=id.guildKey and id.guild or nil,kind=kind,stamp=time(),zone=N.call(GetRealZoneText) or '',note=r.note or ''}; table.insert(N.p.history,1,entry); while #N.p.history>N.s.historyLimit do table.remove(N.p.history) end
 r.last=entry.stamp; r.zone=entry.zone
 historyChanged=true
end
function N.playerGUID(unit)
 local guid=N.call(UnitGUID,unit)
 if type(guid)=='string' and guid:match('^Player%-.+') then return guid end
end
local function observe(token,observed,t,isPlate)
 local id=N.identity(token); local r,kind; if id then r,kind=N.match(id) end
 if not r then if isPlate then N.clearMark(token) end; return end
 if isPlate then N.applyMark(token,id,r,kind) end
 -- A nameplate, then the selected target, then mouseover supplies the row.
 -- A secondary observation must not replace the row's identity mid-scan.
 if observed[id.full] then return end
 observed[id.full]=true
 local e=N.seen[id.full]; local wasActive=e and e.active
 if not e then e={}; N.seen[id.full]=e end
 e.id=id; e.guid=N.playerGUID(token); e.record=r; e.kind=kind; e.last=t; e.active=true; e.token=token
 if not wasActive then N.log(id,r,kind); N.alert(id,r) end
end
function N.scan()
 if not N.p then return end
 local t=now()
 if not N.openWorld() then
  for token in pairs(N.overlays) do N.clearMark(token) end
  wipe(N.seen)
  if N.renderPanel then N.renderPanel() end
  if N.updateOverview then N.updateOverview() end
  return
 end
 local observed={}
 for token in pairs(N.tokens) do
  if N.plate(token) then observe(token,observed,t,true) else N.clearMark(token) end
 end
 -- A selected or hovered player can be accessible with no visible nameplate.
 observe('target',observed,t,false)
 observe('mouseover',observed,t,false)
 if N.updateKoSTarget then N.updateKoSTarget() end
 for key,e in pairs(N.seen) do
  local r,kind=N.match(e.id); if not r then N.seen[key]=nil else e.record=r;e.kind=kind; if t-e.last>=N.s.grace then e.active=false end; if not e.active and t-e.last>=N.s.lostAfter then N.seen[key]=nil end end
 end
 for k,v in pairs(N.lastAlert) do if t-v>math.max(600,N.s.cooldown) then N.lastAlert[k]=nil end end
 for k,v in pairs(N.lastEncounter) do if t-v>math.max(600,N.s.lostAfter) then N.lastEncounter[k]=nil end end
 if N.renderPanel then N.renderPanel() end
 if N.updateOverview then N.updateOverview() end
 if historyChanged then
  historyChanged=false
  if N.tab=='history' and N.refreshMain then N.refreshMain() end
 end
end
function N.sortRows(rows)
 table.sort(rows,function(a,b) if a.active~=b.active then return a.active end; if N.s.sort=='priority' and (a.record.priority or 2)~=(b.record.priority or 2) then return (a.record.priority or 2)>(b.record.priority or 2) end; if N.s.sort=='recent' and a.last~=b.last then return a.last>b.last end; return a.id.full<b.id.full end); return rows
end
function N.rows()
 local rows={}
 for _,e in pairs(N.seen) do rows[#rows+1]=e end
 return N.sortRows(rows)
end
function N.validTarget(e)
 if not e or not e.active or not e.guid or N.combat() or not N.openWorld() then return nil end
 -- Blizzard's target action can also complete spell/item targeting. Never do so here.
 if type(SpellIsTargeting)=='function' and N.call(SpellIsTargeting)~=false then return nil end
 if type(CursorHasItem)=='function' and N.call(CursorHasItem)~=false then return nil end
 local function verified(token)
  if N.playerGUID(token)~=e.guid then return false end
  local id=N.identity(token)
  return id and id.full==e.id.full and N.match(id)==e.record and (not token:match('^nameplate%d+$') or N.plate(token))
 end
 if e.token and verified(e.token) then return e.token end
 for token in pairs(N.tokens) do if verified(token) then return token end end
 for _,token in ipairs({'target','mouseover','focus'}) do if verified(token) then return token end end
end
function N.reseed()
 wipe(N.tokens); wipe(N.failedMarks); for token in pairs(N.overlays) do N.clearMark(token) end
 local plates=C_NamePlate and N.call(C_NamePlate.GetNamePlates); if type(plates)=='table' then for _,p in ipairs(plates) do local ok,u=pcall(function() return p.namePlateUnitToken end); if ok and N.safe(u) and type(u)=='string' and u:match('^nameplate%d+$') then N.tokens[u]=true end end end
end
function N.changed()
 N.scan(); if N.refreshMain then N.refreshMain() end
end
function N.switchProfile() for token in pairs(N.overlays) do N.clearMark(token) end; wipe(N.seen); wipe(N.lastAlert); wipe(N.lastEncounter); N.profile(); N.changed() end
local events=CreateFrame('Frame'); N.eventFrame=events
for _,event in ipairs({'ADDON_LOADED','PLAYER_LOGIN','PLAYER_ENTERING_WORLD','NAME_PLATE_UNIT_ADDED','NAME_PLATE_UNIT_REMOVED','PLAYER_TARGET_CHANGED','UPDATE_MOUSEOVER_UNIT','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','ZONE_CHANGED_NEW_AREA'}) do pcall(events.RegisterEvent,events,event) end
events:SetScript('OnEvent',function(_,event,unit)
 if event=='ADDON_LOADED' and unit=='Nemesis' then N.init(); return end
 if not N.p then return end
 if event=='PLAYER_LOGIN' then N.profile(true); N.buildUI(); N.reseed(); N.scan(); N.registerMenus(); N.msg('v'..N.version..' / /kos')
 elseif event=='PLAYER_ENTERING_WORLD' or event=='ZONE_CHANGED_NEW_AREA' then N.reseed(); wipe(N.seen); N.scan()
 elseif event=='NAME_PLATE_UNIT_ADDED' and N.safe(unit) and type(unit)=='string' and unit:match('^nameplate%d+$') then N.tokens[unit]=true; N.scan()
 elseif event=='NAME_PLATE_UNIT_REMOVED' and N.safe(unit) and type(unit)=='string' then N.tokens[unit]=nil; N.failedMarks[unit]=nil; N.clearMark(unit); N.scan()
 elseif event=='PLAYER_TARGET_CHANGED' or event=='UPDATE_MOUSEOVER_UNIT' then N.scan()
 elseif event=='PLAYER_REGEN_DISABLED' or event=='PLAYER_REGEN_ENABLED' then N.scan() end
end)
local elapsed=0; events:SetScript('OnUpdate',function(_,dt) if not N.ready then return end; elapsed=elapsed+dt; if elapsed>=.5 then elapsed=0; N.scan() end end)
