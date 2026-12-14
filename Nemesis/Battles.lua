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
local function publicSignature(signature)
 -- Older builds saved the source GUID inside the recap signature.
 if type(signature)=='string' and signature:match('^recap:Player%-') then
  return 'recap:'..(signature:match(':([^:]+)$') or '0')
 end
 return signature
end
function N.sanitizeBattleLog(rows)
 if type(rows)~='table' then return end
 for _,row in ipairs(rows) do
  if type(row)=='table' then row.signature=publicSignature(row.signature) end
 end
end

local function record(name,verified,signature)
 local key=N.playerKey(name); if not key then return false end
 local rows=N.p.battles
 for i,row in ipairs(rows) do
  if N.playerKey(row.name)==key then
   -- An unverified name alone cannot replace or reorder a verified encounter.
   if (row.verified and not verified) or publicSignature(row.signature)==signature then return false end
   row.name=name
   row.verified=verified
   row.signature=signature
   row.stamp=time()
   table.remove(rows,i)
   table.insert(rows,1,row)
   return true
  end
 end
 table.insert(rows,1,{name=name,verified=verified,signature=signature,stamp=time()})
 while #rows>100 do table.remove(rows) end
 return true
end
local function recap()
 if not C_DeathRecap then return end
 local events=N.call(C_DeathRecap.GetRecapEvents); local own=N.call(UnitGUID,'player')
 local latest={}
 if type(own)~='string' then return end
 each(events,function(e)
  local guid,name,event,amount,dest=field(e,'sourceGUID'),field(e,'sourceName'),field(e,'event'),field(e,'amount'),field(e,'destGUID')
  if type(guid)=='string' and guid:match('^Player%-') and guid~=own and dest==own and type(event)=='string' and event:match('_DAMAGE$') and type(amount)=='number' and amount>0 and N.key(name) then
   local stamp=field(e,'timestamp')
   if type(stamp)~='number' or stamp~=stamp then stamp=0 end
   local key=N.playerKey(name)
   if key and (not latest[key] or stamp>latest[key].stamp) then latest[key]={name=name,stamp=stamp,key=key} end
  end
 end)
 local recaps={}
 for _,entry in pairs(latest) do recaps[#recaps+1]=entry end
 table.sort(recaps,function(a,b)
  if a.stamp==b.stamp then return a.key>b.key end
  return a.stamp<b.stamp
 end)
 local changed=false
 for _,entry in ipairs(recaps) do changed=record(entry.name,true,'recap:'..entry.stamp) or changed end
 return changed
end
local function meter()
 local dm=C_DamageMeter; local en=Enum and Enum.DamageMeterType; local st=Enum and Enum.DamageMeterSessionType
 if not dm or not en or not st or type(en.DamageTaken)~='number' then return end
 local own=N.call(UnitGUID,'player'); if type(own)~='string' then return end
 local changed=false
 local seen={}
 for _,sessionType in ipairs({st.Current,st.Expired}) do
  local data=N.call(dm.GetCombatSessionSourceFromType,sessionType,en.DamageTaken,own)
  each(field(data,'combatSpells'),function(spell)
   each(field(spell,'combatSpellDetails'),function(d)
    local name,cls,amt=field(d,'unitName'),field(d,'unitClassFilename'),field(d,'amount')
    -- These are name-only candidates, not verified player identities. Exclude known mobs/pets.
    if N.key(name) and type(cls)=='string' and cls~='' and field(d,'isMob')==false and field(d,'isPet')==false and type(amt)=='number' and amt>0 then
     local key=N.playerKey(name)
     if key and not seen[key] then
      seen[key]=true
      changed=record(name,false,'meter:'..sessionType..':'..key..':'..amt) or changed
     end
    end
   end)
  end)
 end
 return changed
end

function N.readBattles(manual,death)
 if not N.p or not N.s.battleHistory then return 'battleRecordingOff' end
 if N.combat() then return 'battleInCombat' end
 if not N.openWorld() then return 'battleOutsideWorld' end
 local changed=(death or manual) and recap()
 changed=meter() or changed
 if changed and not manual and N.main and N.main:IsShown() and N.tab=='battles' and N.refreshMain then
  N.refreshMain()
 end
 return changed and 'battleUpdated' or 'battleNoUpdates'
end

local f=CreateFrame('Frame'); N.battleFrame=f
for _,event in ipairs({'PLAYER_DEAD','PLAYER_REGEN_ENABLED'}) do pcall(f.RegisterEvent,f,event) end
f:SetScript('OnEvent',function(_,event)
 if not N.ready then return end
 local death=event=='PLAYER_DEAD'
 local profile,generation=N.p,N.profileGeneration
 local function collect()
  if N.p==profile and N.profileGeneration==generation then N.readBattles(false,death) end
 end
 if C_Timer and C_Timer.After then C_Timer.After(1,collect) else collect() end
end)
