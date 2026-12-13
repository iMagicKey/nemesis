# Project specification / ТЗ

Nemesis — Personal PvP Assistant. Personal Kill on Sight addon for Blizzard World of Warcraft: Forever. Current target 1.60.1 (Interface 16001); verify future builds before changing compatibility metadata.

## Product
- Personal player KoS entries for opposing AND same faction, plus guild lists. Player-specific settings override guild settings. Account-wide database by default; optional character-specific profile. Local SavedVariables, import/export, no friend sync or external service.
- Quick add/remove by selected target, typed full name, context menu, bindings and slash commands. Quick add immediately; expanded editor for notes, priority, marker and notification overrides. Undo deletion. Handle Forever first name + surname, distinguish similarly named players, preserve older data.
- Detect only API-accessible player units (nameplates, target, mouseover); no inferred actual distance or hidden players. Marks shown locally in separate noninteractive overlay; avoid modifying other addon's frames. Three presets: icon, frame, both. Adjustable size, offset, opacity, color, pulse, choice of original Nemesis logo/skull. Fixed live preview at top of settings, scrolling controls below it.
- Nearby panel: always, automatic, hybrid/manual options. Active rows colored (default hostile red, friendly purple, guild orange), lost gray; configurable colors. Default grace 2 s, expire after 60 s; automatically hide empty panel in auto mode. Active rows above lost, sorting, scale, width, opacity, fonts, icons, position, lock. Live preview while settings open, demo rows never mutate data, trigger alerts or target units. Click row to select validated accessible target only via supported user action.
- Optional sound, banner, chat, edge flash; individual overrides. Default global cooldown 5 s, per-player 120 s, no repeated alerts while continuously present; no mass spam. Test button. Standard game sounds for now.
- Recent encounter journal: timestamps, zone, names, notes, bounded history, no duplicate plate flicker. Secondary feature.
- Recent fights: after combat/death, show accessible incoming damage player identities and clearly unverified candidates; user clicks + KoS or edits. No full protected combat log access, no automatic KoS. If unsupported, explain rather than fabricate. Desired UX: add from permitted combat recap/log UI when available; direct combat-log context integration remains to verify/implement.
- Main UI: overview, players, guilds, encounter history, recent fights, marker settings, panel settings, alerts, general, import/export. Minimal dark graphite, thin borders, readable text, EllesmereUI-compatible. Editor should not overlap main window; draggable, clear heading and name field, save feedback, cancel. RU/EN automatic GetLocale + manual override.
- Minimap: original geometric N/crosshair logo, quick access, tooltip, movable position, optional hide/lock. No skull as brand.
- Compatible with EllesmereUI and Details! Damage Meter, no dependency. World PvP focus, conservative disable in instances. Security cannot be disabled.

## Architecture
Nemesis/Nemesis.toc loads Core.lua (locale, data, identity, profiles, commands), Detection.lua (units, marks, panel state, notifications, targeting validation), Battles.lua (experimental accessible recap/meter), UI.lua (frames, editor, panels, menu). Bindings.xml provides keybinds. Media/Logo.tga is the game icon. Tests in tests/ use Lua 5.4 mock APIs. Read actual code for exact implementations and feature gaps.

## Commands
/kos or /nemesis; add [name], remove [name], edit, toggle, guild, panel, settings, test, undo, debug. Verify command behavior against source, not assumptions.

## Compliance references
- https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1
- https://www.blizzard.com/en-us/legal/08b946df-660a-40e4-a072-1fbde65173b1/blizzard-end-user-license-agreement
- https://worldofwarcraft.blizzard.com/en-us/news/24246290
- https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes/notes
No Blizzard certification or guarantee of enforcement outcomes. Revalidate documented APIs with the actual client. Free, readable code, no ads, donations prompts or abuse. Only lawful permitted API access.
