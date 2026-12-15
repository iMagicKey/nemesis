local _, N = ...
_G.Nemesis = N
N.version = '0.1.10-beta'
N.defaults = {language='auto', scope='account', mode='auto', preset='both', mark='logo', markSize=40, markOffset=12, pulse=false, markAlpha=1, activeColor={1,.32,.34}, lostColor={.49,.51,.55}, guildColor={.92,.65,.29}, friendlyColor={.75,.48,1}, panelScale=1, panelAlpha=.94, panelWidth=330, maxRows=8, locked=false, sound=true, soundType='alert', flash=false, banner=false, chat=false, lostAfter=60, grace=2, cooldown=120, globalCooldown=5, history=true, battleHistory=true, historyLimit=200, mainWidth=800, mainHeight=550, mainPosition={'CENTER','CENTER',0,0}, minimap=true, minimapAngle=215, context=true, sort='priority', position={'CENTER','CENTER',330,90}}
local ru = {
 overview='Обзор', players='Персонажи', guilds='Гильдии', history='Журнал встреч', visual='Визуальные метки', panel='Панель врагов', alerts='Уведомления', general='Общие настройки', transfer='Импорт / экспорт', add='Добавить', remove='Удалить', edit='Редактировать', save='Сохранить', cancel='Отмена', target='Текущая цель', guild='Гильдия', name='Имя / название', note='Комментарий', priority='Приоритет (1–3)', active='Обнаружен', lost='Потерян', none='Нет записей', nearby='Враги поблизости', search='Поиск', quick='Быстро добавить цель', advanced='Добавить / изменить цель', toggle='Добавить / удалить цель', addGuild='Добавить гильдию цели', removeTarget='Удалить цель', unknown='Нет доступной цели-игрока', invalid='Некорректное имя', exists='Запись уже существует', added='Добавлено', removed='Удалено', undo='Отменить удаление', restored='Восстановлено', ru='Русский', en='English', language='Язык', scope='База', account='Общая', character='Персонаж', auto='Авто', always='Постоянно', manual='Вручную / гибрид', both='Иконка и рамка', icon='Иконка', frame='Рамка', logo='Прицел Nemesis', skull='Череп', mark='Символ', markSize='Размер иконки', markOffset='Высота иконки', markAlpha='Прозрачность метки', pulse='Пульсация', mode='Режим панели', panelScale='Масштаб панели', panelAlpha='Прозрачность панели', panelWidth='Ширина панели', maxRows='Строк на странице панели', locked='Фиксировать панель', sound='Звук', soundType='Сигнал', alert='Тревога', chime='Колокольчик', drum='Барабан', flash='Вспышка', banner='Баннер', chat='Сообщение в чате', lostAfter='Удалять потерянного через (сек.)', grace='Подтверждение потери (сек.)', cooldown='Интервал на врага (сек.)', globalCooldown='Общий интервал (сек.)', historyLimit='Максимум записей журнала', minimap='Значок миникарты', context='Меню портрета (экспериментально)', sort='Сортировка', recent='По времени', alpha='По имени', test='Тест', clear='Очистить журнал', clearConfirm='Очистить весь журнал?', reset='Сбросить настройки', resetConfirm='Сбросить настройки интерфейса?', activeColor='Цвет врага', lostColor='Цвет потерянного', guildColor='Цвет гильдии', friendlyColor='Цвет союзника', showPanel='Показать / скрыть панель', targetBlocked='Выбор цели недоступен в бою', clickTarget='ЛКМ: выбрать цель вне боя', rightEdit='ПКМ: редактировать', combat='Бой: выбор цели отключён', detectionPaused='Обнаружение приостановлено', last='Последняя встреча', export='Экспорт', import='Импорт (добавить без замены)', importOK='Импортировано', importBad='Некорректный формат импорта', inherit='По умолчанию', on='Вкл.', off='Выкл.', alertText='Обнаружен личный враг', perSound='Звук записи', perBanner='Баннер записи', perFlash='Вспышка записи', perChat='Чат записи', perMark='Метка записи', diagnostics='Диагностика', help='ЛКМ: меню / ПКМ: быстрые действия / Shift+ЛКМ: панель', open='Открыть меню', count='Записей', encounters='Встречи', noGuild='Гильдия недоступна', unsupported='Функция недоступна на этом клиенте', seconds='с назад', page='Страница', preview='Предпросмотр', profileHint='База и журнал локальны. Автоматический обмен отсутствует.', safetyHint='Только открытый мир. Недоступные данные пропускаются. Выбор цели только вне боя.', toggleHint='Горячие клавиши назначаются в меню игры: Настройки / Клавиши / Nemesis.', enemy='Враг', friendly='Союзник', instance='Вне открытого мира', contextHint='Меню портрета применяется при следующем открытии.', noMatch='Запись не найдена', copy='Скопируйте текст вручную (Ctrl+C).', activeOnly='Активные', markEnabled='Метки включены', show='Показать', hide='Скрыть'}
local en = {overview='Overview',players='Characters',guilds='Guilds',history='Encounter log',visual='Visual markers',panel='Enemy panel',alerts='Notifications',general='General settings',transfer='Import / export',add='Add',remove='Remove',edit='Edit',save='Save',cancel='Cancel',target='Current target',guild='Guild',name='Name',note='Note',priority='Priority (1–3)',active='Detected',lost='Lost',none='No entries',nearby='Nearby enemies',search='Search',quick='Quick add target',advanced='Add / edit target',toggle='Toggle target',addGuild='Add target guild',removeTarget='Remove target',unknown='No accessible player target',invalid='Invalid name',exists='Entry already exists',added='Added',removed='Removed',undo='Undo removal',restored='Restored',ru='Русский', en='English', language='Language',scope='Database',account='Account',character='Character',auto='Automatic',always='Always',manual='Manual / hybrid',both='Icon and border',icon='Icon',frame='Border',logo='Nemesis crosshair',skull='Skull',mark='Symbol',markSize='Icon size',markOffset='Icon height',markAlpha='Marker opacity',pulse='Pulse',mode='Panel mode',panelScale='Panel scale',panelAlpha='Panel opacity',panelWidth='Panel width',maxRows='Rows per panel page',locked='Lock panel',sound='Sound',soundType='Signal',alert='Alarm',chime='Chime',drum='Drum',flash='Screen flash',banner='Banner',chat='Chat message',lostAfter='Remove lost after (sec)',grace='Loss confirmation (sec)',cooldown='Per-enemy cooldown (sec)',globalCooldown='Global cooldown (sec)',historyLimit='Maximum log entries',minimap='Minimap icon',context='Portrait menu (experimental)',sort='Sort',recent='By time',alpha='By name',test='Test',clear='Clear log',clearConfirm='Clear the whole log?',reset='Reset settings',resetConfirm='Reset interface settings?',activeColor='Enemy color',lostColor='Lost color',guildColor='Guild color',friendlyColor='Friendly color',showPanel='Toggle enemy panel',targetBlocked='Targeting unavailable in combat',clickTarget='Left click: target out of combat',rightEdit='Right click: edit',combat='Combat: targeting disabled',detectionPaused='Detection paused',last='Last encounter',export='Export',import='Import (merge, no overwrite)',importOK='Imported',importBad='Invalid import format',inherit='Default',on='On',off='Off',alertText='Personal enemy detected',perSound='Entry sound',perBanner='Entry banner',perFlash='Entry flash',perChat='Entry chat',perMark='Entry marker',diagnostics='Diagnostics',help='LMB: menu / RMB: quick actions / Shift+LMB: panel',open='Open menu',count='Entries',encounters='Encounters',noGuild='Guild unavailable',unsupported='Unavailable on this client',seconds='s ago',page='Page',preview='Preview',profileHint='Database and log are local. No automatic sharing.',safetyHint='Open world only. Restricted data skipped. Targeting out of combat only.',toggleHint='Assign keys in game Options / Keybindings / Nemesis.',enemy='Enemy',friendly='Friendly',instance='Outside open world',contextHint='Portrait menu applies on next open.',noMatch='Entry not found',copy='Copy the text manually (Ctrl+C).',activeOnly='Active',markEnabled='Markers enabled',show='Show',hide='Hide'}
local extraRU={battles='Последние бои',battleHistory='Вести журнал боёв',battleHint='Только доступные данные о входящем уроне. Сводка смерти подтверждает игрока по GUID; данные счётчика требуют проверки имени.',battleEmpty='Нет доступных записей о нападавших.',battleRefresh='Обновить из игры',battlePaste='Ввести имя вручную',battleVerified='Сводка смерти: игрок',battleCandidate='Счётчик: проверьте имя',battleManual='Из лога вручную',inKos='В KoS',targetFailed='Игра не выбрала цель. Нажмите на её неймплейт.',targetUnavailable='Цель недоступна или ограничена API.',previewHint='Демонстрационные данные',duplicate='Такая запись уже существует',nameHint='Полное имя персонажа (имя и фамилия)',saved='Сохранено',editorStale='Запись или профиль изменились. Закройте и снова откройте редактор.',clearBattles='Очистить бои'}
local extraEN={battles='Recent fights',battleHistory='Record fights',battleHint='Only accessible incoming damage. Death recap confirms player GUID; verify meter names manually.',battleEmpty='No accessible attacker records.',battleRefresh='Refresh from game',battlePaste='Enter name manually',battleVerified='Death recap: player',battleCandidate='Meter: verify name',battleManual='Manual log entry',inKos='In KoS',targetFailed='Game did not select the target. Click its nameplate.',targetUnavailable='Target unavailable or restricted by API.',previewHint='Sample data',duplicate='Entry already exists',nameHint='Full character name (first and last name)',saved='Saved',editorStale='The entry or profile changed. Close and reopen the editor.',clearBattles='Clear fights'}
for k,v in pairs(extraRU) do ru[k]=v end; for k,v in pairs(extraEN) do en[k]=v end
local uiRU={
 kos='KoS', configuration='Настройки', workspace='К спискам', journals='Журналы',
 addedPlayer='Персонаж «%s» добавлен в KoS.', addedGuild='Гильдия «%s» добавлена в KoS.',
 undoNamed='Вернуть: %s', searchRecords='Поиск по имени или заметке', noSearchResults='По этому запросу ничего не найдено',
 historyStats='Встреч: %d / Уникальных персонажей: %d', addKos='Добавить в KoS', removeKos='Убрать из KoS',
 battleHelp='Вне боя можно обновить доступные данные о входящем уроне. Сводка смерти подтверждает игрока, а имя из счётчика нужно проверить.',
 lockPanel='Закрепить', unlockPanel='Открепить', activeProfile='База KoS: %s (%d персонажей, %d гильдий)',
 selectAll='Выделить всё', soundClick='Щелчок', soundTab='Вкладка персонажа', soundMenu='Открытие меню',
 panelEmpty='Пока никого не обнаружено', panelClose='Скрыть панель', panelEdit='Правка', targetLost='Игрок больше не виден',
 transferGuide='Скопируйте экспорт или замените текст кодом импорта. Импорт добавляет записи в текущую базу KoS.',
 loadExport='Обновить экспорт', importResult='Добавлено записей: %d. Пропущено совпадений: %d.',
 testSound='Прослушать сигнал', testAlerts='Проверить уведомления', alertsDisabled='Включите хотя бы один канал уведомлений.',
 chooseColor='Выбрать цвет', previewFit='Уменьшено для предпросмотра',
}
local uiEN={
 kos='KoS', configuration='Settings', workspace='Back to lists', journals='Logs',
 addedPlayer='Character "%s" added to KoS.', addedGuild='Guild "%s" added to KoS.',
 undoNamed='Restore: %s', searchRecords='Search names or notes', noSearchResults='No matches for this search',
 historyStats='Encounters: %d / Unique characters: %d', addKos='Add to KoS', removeKos='Remove from KoS',
 battleHelp='Refresh available incoming damage outside combat. A death recap confirms the player. Double-check any name from the damage meter.',
 lockPanel='Lock', unlockPanel='Unlock', activeProfile='KoS database: %s (%d characters, %d guilds)',
 selectAll='Select all', soundClick='Soft click', soundTab='Character tab', soundMenu='Open menu',
 panelEmpty='No enemies detected yet', panelClose='Hide panel', panelEdit='Edit', targetLost='Player is no longer visible',
 transferGuide='Copy the export or replace it with import text. Imports add entries to the active KoS database.',
 loadExport='Refresh export', importResult='Added %d entries. Skipped %d matches.',
 testSound='Preview sound', testAlerts='Test notifications', alertsDisabled='Enable at least one notification channel.',
 chooseColor='Choose color', previewFit='Scaled to fit preview',
}
for k,v in pairs(uiRU) do ru[k]=v end; for k,v in pairs(uiEN) do en[k]=v end
local listsRU={
 addCharacter='Добавить персонажа', addGuildName='Добавить гильдию', clearSearch='Сбросить поиск',
 emptyCharacters='В KoS пока нет персонажей. Нажмите «Добавить персонажа».',
 emptyGuilds='В KoS пока нет гильдий. Нажмите «Добавить гильдию».',
 emptyEncounters='Здесь появятся встречи с персонажами из KoS.',
 editKos='Изменить запись KoS', previousPage='Предыдущая страница', nextPage='Следующая страница',
 clearEncounters='Очистить встречи', clearFightLog='Очистить бои', clearJournalConfirm='Удалить все записи из журнала «%s» в текущем профиле?',
 battleRecordingOff='Запись боёв выключена. Включите её в настройках журналов.',
 battleInCombat='Обновите сводку после выхода из боя.', battleOutsideWorld='Обновление доступно в открытом мире.',
 battleNoUpdates='Новых доступных записей нет.', battleUpdated='Последние бои обновлены.',
 timeUnknown='Время неизвестно',
}
local listsEN={
 addCharacter='Add character', addGuildName='Add guild', clearSearch='Clear search',
 emptyCharacters='No characters in KoS. Choose Add character to create an entry.',
 emptyGuilds='No guilds in KoS. Choose Add guild to create an entry.',
 emptyEncounters='Encounters with characters from your KoS list will appear here.',
 editKos='Edit KoS entry', previousPage='Previous page', nextPage='Next page',
 clearEncounters='Clear encounters', clearFightLog='Clear fights', clearJournalConfirm='Delete all entries from %s in the current profile?',
 battleRecordingOff='Fight recording is off. Enable it in Logs settings.',
 battleInCombat='Refresh the fight log after leaving combat.', battleOutsideWorld='Refresh is available in the open world.',
 battleNoUpdates='No new accessible fight records.', battleUpdated='Recent fights updated.',
 timeUnknown='Time unknown',
}
for k,v in pairs(listsRU) do ru[k]=v end
for k,v in pairs(listsEN) do en[k]=v end
ru.closeWindow, en.closeWindow='Закрыть', 'Close'
ru.editorChooseOption, en.editorChooseOption='Выбрать вариант для этой записи', 'Choose an option for this entry'
ru.editPlayer, en.editPlayer='Изменить персонажа', 'Edit character'
ru.addPlayer, en.addPlayer='Добавить персонажа', 'Add character'
ru.editGuild, en.editGuild='Изменить гильдию', 'Edit guild'
ru.addGuildEntry, en.addGuildEntry='Добавить гильдию', 'Add guild'
ru.profileUnavailable, en.profileUnavailable='Профиль персонажа сейчас недоступен. Выбрана общая база.', 'Character profile is unavailable. The account profile is active.'
ru.undoEmpty, en.undoEmpty='Нет удалённой записи для восстановления.', 'There is no removed entry to restore.'
ru.targetChanged, en.targetChanged='Игрок, запись или профиль изменились. Откройте меню заново.', 'The player, entry or profile changed. Reopen the menu.'
ru.editTarget, en.editTarget='Изменить запись цели', 'Edit target entry'
ru.reviewTarget, en.reviewTarget='Открыть редактор для цели', 'Open editor for target'
ru.editTargetGuild, en.editTargetGuild='Изменить запись гильдии цели', 'Edit target guild entry'
ru.open, en.open='Открыть Nemesis', 'Open Nemesis'
function N.copy(v) if type(v)~='table' then return v end local t={} for k,x in pairs(v) do t[k]=N.copy(x) end return t end
function N.safe(v)
 if type(issecretvalue)=='function' then local ok,s=pcall(issecretvalue,v); if not ok or s then return false end end
 if type(canaccessvalue)=='function' then local ok,s=pcall(canaccessvalue,v); if not ok or not s then return false end end
 return true
end
function N.call(fn,...)
 if type(fn)~='function' then return nil end
 local ok,a,b,c=pcall(fn,...); if not ok then return nil end
 if not N.safe(a) then a=nil end; if not N.safe(b) then b=nil end; if not N.safe(c) then c=nil end
 return a,b,c
end
function N.text(k) local lang=N.s and N.s.language or 'auto'; if lang=='auto' then lang=GetLocale and GetLocale()=='ruRU' and 'ru' or 'en' end; return (lang=='ru' and ru[k]) or en[k] or k end
N.L=N.text
function N.msg(s,system)
 local chat=DEFAULT_CHAT_FRAME or ChatFrame1
 if not chat then return end
 local message='|cffed6666Nemesis|r: '..s
 local color=system and ChatTypeInfo and ChatTypeInfo.SYSTEM
 if color then chat:AddMessage(message,color.r,color.g,color.b,color.id) else chat:AddMessage(message) end
end
local upper='АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ'; local lower='абвгдеёжзийклмнопрстуфхцчшщъыьэюя'; local map={} for i=1,#upper,2 do map[upper:sub(i,i+1)]=lower:sub(i,i+1) end
function N.key(s) if not N.safe(s) or type(s)~='string' then return nil end; s=s:gsub('^%s+',''):gsub('%s+$',''):gsub(' +',' '); if s=='' or #s>100 or s:find('[%c|]') then return nil end; return (s:lower():gsub('[\208\209][\128-\191]',map)) end
function N.searchKey(value)
 if not N.safe(value) or type(value)~='string' then return '' end
 value=value:gsub('^%s+',''):gsub('%s+$',''):gsub('%s+',' ')
 return (value:lower():gsub('[\208\209][\128-\191]',map))
end
-- Forever's UnitName returns first name and surname, not realm.
function N.playerName(s) if not N.key(s) then return nil end; return (s:gsub('[_%-]+',' '):gsub('^%s+',''):gsub('%s+$',''):gsub(' +',' ')) end
function N.playerKey(s) return N.key(N.playerName(s)) end
function N.entryKey(kind,s) if kind=='players' then return N.playerKey(s) end; return N.key(s) end
function N.combat() return InCombatLockdown and InCombatLockdown() or false end
function N.openWorld() local a,b=N.call(IsInInstance); return a==false and (b=='none' or b==nil) end
function N.identity(unit)
 if type(unit)~='string' or not N.call(UnitExists,unit) or N.call(UnitIsPlayer,unit)~=true or N.call(UnitIsUnit,unit,'player')==true then return end
 local ok,name,surname=pcall(UnitName,unit); if not ok or not N.safe(name) or not N.safe(surname) then return end
 name=N.playerName(name); if not name then return end
 if not name:find(' ',1,true) and type(surname)=='string' and N.key(surname) then name=name..' '..surname end
 local full=N.playerKey(name); if not full then return end; local key=full
 local guild=N.call(GetGuildInfo,unit); local friendly=N.call(UnitIsFriend,'player',unit); local class,token=N.call(UnitClass,unit); local level=N.call(UnitLevel,unit)
 return {name=name,key=key,full=full,realm=nil,guild=type(guild)=='string' and guild or nil,guildKey=N.key(guild),friendly=friendly,class=type(class)=='string' and class or nil,level=type(level)=='number' and level>0 and level or nil,unit=unit}
end
ru.addSelectedPlayer, en.addSelectedPlayer='Добавить выбранную цель', 'Add selected player'
ru.addSelectedGuild, en.addSelectedGuild='Добавить гильдию выбранной цели', 'Add selected player’s guild'
ru.addJournalPlayer, en.addJournalPlayer='Добавить персонажа в KoS', 'Add player to KoS'
ru.removeJournalPlayer, en.removeJournalPlayer='Убрать персонажа из KoS', 'Remove player from KoS'
ru.addJournalGuild, en.addJournalGuild='Добавить гильдию в KoS', 'Add guild to KoS'
ru.removeJournalGuild, en.removeJournalGuild='Убрать гильдию из KoS', 'Remove guild from KoS'
ru.diagnosticsChat, en.diagnosticsChat='Вывести диагностику в чат', 'Print diagnostics to chat'

ru.configurePanel, en.configurePanel='Настроить', 'Configure'
ru.panelActions, en.panelActions='Действия панели', 'Panel actions'
ru.demoBadge, en.demoBadge='Демо', 'Demo'
ru.showPanelDemo, en.showPanelDemo='Показать демоданные', 'Show demo data'
ru.hidePanelDemo, en.hidePanelDemo='Скрыть демоданные', 'Hide demo data'

function N.init()
 NemesisDB=type(NemesisDB)=='table' and NemesisDB or {}; local db=NemesisDB; db.settings=type(db.settings)=='table' and db.settings or {}; N.s=db.settings
 for k,v in pairs(N.defaults) do if type(N.s[k])~=type(v) then N.s[k]=N.copy(v) end end
 N.s.markOffset=math.max(0,N.s.markOffset)
 local anchors={CENTER=true,TOP=true,BOTTOM=true,LEFT=true,RIGHT=true,
                TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true}
 local p=N.s.mainPosition
 if not anchors[p[1]] or not anchors[p[2]] or type(p[3])~='number' or type(p[4])~='number' then
  N.s.mainPosition=N.copy(N.defaults.mainPosition)
 end
 db.profiles=type(db.profiles)=='table' and db.profiles or {}; db.schema=1; N.db=db
 if N.sanitizeBattleLog then
  for _,profile in pairs(db.profiles) do
   if type(profile)=='table' and type(profile.battles)=='table' then N.sanitizeBattleLog(profile.battles) end
  end
 end
 N.profile()
end
function N.profile(loggedIn)
 local id='account'
 if N.s.scope=='character' then
  local guid=N.call(UnitGUID,'player')
  if type(guid)=='string' and guid:match('^Player%-.+') then
   id=guid
  else
   -- Older clients used the player name when they could not expose the GUID.
   local legacy=N.key(N.call(UnitName,'player'))
   if legacy and legacy~='account' and type(N.db.profiles[legacy])=='table' then
    id=legacy
   elseif loggedIn or N.ready then
    N.s.scope='account'
    N.msg(N.L('profileUnavailable'))
   end
  end
 end
 N.db.profiles[id]=type(N.db.profiles[id])=='table' and N.db.profiles[id] or {}
 local profile=N.db.profiles[id]
 if N.p~=profile then
  N.p=profile
  N.profileGeneration=(N.profileGeneration or 0)+1
  N.undo=nil
 end
 for _,k in ipairs({'players','guilds','history','battles'}) do
  if type(profile[k])~='table' then profile[k]={} end
 end
 -- Preserve existing KoS entries from 0.1.0, which used a hyphen for the second name.
 local migrated={}; for k,r in pairs(N.p.players) do local nk=type(r)=='table' and N.playerKey(r.name or k); if nk and nk~=k then migrated[#migrated+1]={k,nk,r} end end
 for _,m in ipairs(migrated) do if not N.p.players[m[2]] then m[3].name=N.playerName(m[3].name or m[1]); N.p.players[m[2]]=m[3]; N.p.players[m[1]]=nil end end
 return profile
end
function N.match(id) local r=N.p.players[id.full] or N.p.players[id.key]; if r then return r,'players' end; if id.guildKey then r=N.p.guilds[id.guildKey]; if r then return r,'guilds' end end end
function N.add(kind,name,values,overwrite)
 if kind=='players' then name=N.playerName(name) end; local key=N.entryKey(kind,name); if key then name=name:gsub('^%s+',''):gsub('%s+$',''):gsub(' +',' ') end; if not key or not N.p[kind] or (kind~='players' and kind~='guilds') then N.msg(N.L('invalid')); return false end
 if N.p[kind][key] and not overwrite then N.msg(N.L('exists')); return false end
 local existing=N.p[kind][key]
 local r=existing or {name=name,added=time(),priority=2,note=''}
 for k,v in pairs(values or {}) do r[k]=v end
 r.name=name
 N.p[kind][key]=r
 if N.undo and N.undo.kind==kind and N.undo.key==key then N.undo=nil end
 if existing then
  N.msg(N.L('saved')..': '..name,true)
 else
  N.msg(N.L(kind=='players' and 'addedPlayer' or 'addedGuild'):format(name),true)
  if N.revealEntry then N.revealEntry(kind,key) end
 end
 if N.changed then N.changed() end
 return true
end
function N.remove(kind,key)
 local r=N.p[kind][key]
 if not r then N.msg(N.L('noMatch')); return false end
 N.undo={kind=kind,key=key,row=r}
 N.p[kind][key]=nil
 N.msg(N.L('removed')..': '..r.name,true)
 if N.changed then N.changed() end
 return true
end
function N.restore()
 local undo=N.undo
 if not undo then N.msg(N.L('undoEmpty')); return false end
 N.undo=nil
 if N.p[undo.kind][undo.key] then
  N.msg(N.L('exists'))
  N.refreshMain()
  return false
 end
 N.p[undo.kind][undo.key]=undo.row
 N.msg(N.L('restored')..': '..undo.row.name,true)
 N.changed()
 return true
end
function N.targetAction(action,unit,expected)
 unit=unit or 'target'
 local id=N.identity(unit)
 if expected then
  if not id or N.profileGeneration~=expected.generation or id.full~=expected.name
   or (expected.guid and N.playerGUID(unit)~=expected.guid)
   or (action=='guild' and id.guildKey~=expected.guildKey)
   or (action=='remove' and N.p.players[id.full]~=expected.entry) then
   N.msg(N.L('targetChanged'))
   return
  end
 elseif not id then N.msg(N.L('unknown')); return end
 local key=id.full
 local entry=N.p.players[key]
 if action=='edit' then
  N.edit('players',entry and key or nil,id.name)
 elseif action=='guild' then
  if id.guildKey then N.edit('guilds',N.p.guilds[id.guildKey] and id.guildKey or nil,id.guild)
  else N.msg(N.L('noGuild')) end
 elseif action=='remove' or (action=='toggle' and entry) then
  N.remove('players',key)
 else
  N.add('players',id.name,{friendly=id.friendly})
 end
end
function N.effective(r,k) local v=r and r[k]; if v==true or v==false then return v end; return N.s[k] end
function N.color(id,kind) if kind=='guilds' then return N.s.guildColor elseif id.friendly then return N.s.friendlyColor else return N.s.activeColor end end
BINDING_HEADER_NEMESIS='Nemesis'; BINDING_NAME_NEMESIS_TOGGLE='Toggle current target in KoS'; BINDING_NAME_NEMESIS_ADD='Add current target'; BINDING_NAME_NEMESIS_PANEL='Toggle Nemesis panel'; BINDING_NAME_NEMESIS_MENU='Open Nemesis'
