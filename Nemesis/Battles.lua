local _,N=...
-- Only ordinary, accessible game API values. Never inspect the protected combat log.
local function field(t,k)
 if not N.safe(t) or type(t)~='table' then return end
 local ok,v=pcall(function() return t[k] end); if ok and N.safe(v) then return v end
end
local function each(t,fn)
 if not N.safe(t) or type(t)~='table' then return end
 local ok=pcall(function() for _,v in ipairs(t) do if N.safe(v) and type(v)=='table' then fn(v) end end end)
 if not ok then N.errors.battleRead=(N.errors.battleRead or 0)+1 end
end
local function record(name,verified,signature)
 local key=N.playerKey(name); if not key then return end
 local rows=N.p.battles
 for i,r in ipairs(rows) do
  if N.playerKey(r.name)==key then
   if r.signature==signature then return end
   if verified or not r.verified then r.verified=verified; r.signature=signature; r.stamp=time() end
   table.remove(rows,i); table.insert(rows,1,r); return
  end
 end
 table.insert(rows,1,{name=name,verified=verified,signature=signature,stamp=time()}); while #rows>100 do table.remove(rows) end
end
local function recap()
 if not C_DeathRecap then return end
 local events=N.call(C_DeathRecap.GetRecapEvents); local own=N.call(UnitGUID,'player')
 if type(own)~='string' then return end
 each(events,function(e)
  local guid,name,event,amount,dest=field(e,'sourceGUID'),field(e,'sourceName'),field(e,'event'),field(e,'amount'),field(e,'destGUID')
  if type(guid)=='string' and guid:match('^Player%-') and guid~=own and dest==own and type(event)=='string' and event:match('_DAMAGE$') and type(amount)=='number' and amount>0 and N.key(name) then
   local stamp=field(e,'timestamp'); if type(stamp)~='number' then stamp=0 end
   record(name,true,'recap:'..guid..':'..stamp)
  end
 end)
end
local function meter()
 local dm=C_DamageMeter; local en=Enum and Enum.DamageMeterType; local st=Enum and Enum.DamageMeterSessionType
 if not dm or not en or not st or type(en.DamageTaken)~='number' then return end
 local own=N.call(UnitGUID,'player'); if type(own)~='string' then return end
 for _,sessionType in ipairs({st.Current,st.Expired}) do
  local data=N.call(dm.GetCombatSessionSourceFromType,sessionType,en.DamageTaken,own)
  each(field(data,'combatSpells'),function(spell)
   each(field(spell,'combatSpellDetails'),function(d)
    local name,cls,amt=field(d,'unitName'),field(d,'unitClassFilename'),field(d,'amount')
    -- These are name-only candidates, not verified player identities. Exclude known mobs/pets.
    if N.key(name) and type(cls)=='string' and cls~='' and field(d,'isMob')==false and field(d,'isPet')==false and type(amt)=='number' and amt>0 then
     record(name,false,'meter:'..sessionType..':'..name..':'..amt)
    end
   end)
  end)
 end
end
function N.readBattles(manual,death)
 if not N.p or not N.s.battleHistory or N.combat() or not N.openWorld() then return end
 if death or manual then recap() end; meter()
 if N.main and N.main:IsShown() and N.tab=='battles' and N.refreshMain then N.refreshMain() end
end
local f=CreateFrame('Frame'); N.battleFrame=f
for _,event in ipairs({'PLAYER_DEAD','PLAYER_REGEN_ENABLED'}) do pcall(f.RegisterEvent,f,event) end
f:SetScript('OnEvent',function(_,event)
 if not N.ready then return end
 local death=event=='PLAYER_DEAD'
 if C_Timer and C_Timer.After then C_Timer.After(1,function() N.readBattles(false,death) end) else N.readBattles(false,death) end
end)
