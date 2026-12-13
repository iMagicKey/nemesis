# Test and handoff status — 2026-12-13

## Verified by owner in live game (0.1.0-alpha)
- Target/quick addition to KoS works; markers show on players; dynamic panel displays opponent.
- Lost character turns gray; empty panel hides; KoS survives relog.
- Row click did NOT target character.
- Manual add dialog Save did nothing; title distorted, stray square reported, dialog could not be dragged and overlapped main window.
- Marker height/vertical position adjustment did not work; preview scrolled out of view.
- Sound not yet verified. Compatibility with EllesmereUI and Details! not formally verified.

## Local 0.1.1-alpha changes (not yet verified in game)
- Editor reworked: draggable title, explicit input/save, main frame temporarily hidden, full Forever names and legacy migration.
- Row hit area changed, diagnostics added; safe out-of-combat targeting only. No confirmed fix in actual client.
- Fixed marker preview, larger vertical offset range (-30 to +100), live panel preview.
- Recent fights page, + KoS, accessible C_DeathRecap and C_DamageMeter. Name-only meter candidates must be manually verified. Full classic Combat Log unavailable to addon; no direct log context menu confirmed.
- Local mock suite: 58/58 on Lua 5.4, rerun during handoff. This is not game verification.

## Local 0.1.2-alpha changes (2026-12-13)
- Reproduced an editor save overwriting a canonical entry when editing a legacy hyphenated entry with the same normalized name. The editor now saves to the original key, updates only editable fields and checks the active profile and original record before saving. See [Issue #1](https://github.com/iMagicKey/nemesis/issues/1).
- Lua 5.4 mock suite passed 70 checks. Register the live client results in #1 and keep the targeting check in #2 open. The editor fix still needs in-game validation.

## Next live pass (critical)
1. Install 0.1.2-alpha, back up NemesisDB, /console scriptErrors 1 and /reload.
2. Manual add in RU/EN: name field readable, no square, drag dialog, Save adds full first+last name, edit existing, cancel/undo, persistence. With a backed-up test profile containing both legacy and canonical keys, edit the legacy row and verify that the canonical row and both entries survive reload.
3. Target row outside combat while valid accessible nameplate present. Test multiple names/surnames and recycled plate tokens; never target wrong unit. In combat action must be blocked and explained. Collect /kos debug + Lua errors if broken.
4. Three marker presets, offset controls and fixed preview; live panel preview remains visible and exits cleanly.
5. PvP fight and death, both with opponent leaving: check recent fights, candidate labeling, + KoS and duplicate suppression. No automatic additions. Record if API returns nothing.
6. Verify sound, anti-spam, lost timer, auto-hide, guild/friendly matches, minimap and both UI languages.
7. Test with and without EllesmereUI and Details! (both installed by owner); look for taint, frame overlap, Lua errors, FPS. Capture client build and enabled addons. No need to share personal KoS database.

## Release gate
Critical Save and targeting regression must be addressed and verified (or limitations explicitly accepted by owner), safety tests green, no known severe UI errors. Keep Alpha until verified. Update this document with version, date, exact observed result, not guesses.
