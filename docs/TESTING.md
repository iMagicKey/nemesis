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

## 0.1.3-beta candidate (2026-12-14)

- Reproduced a wrong-target case in the mock when a plate token was recycled for a different player with the same name. The click now requires a currently accessible player GUID matching the GUID observed for that row. The GUID is held in memory and is omitted from SavedVariables. Marks, detection and history still work when the GUID is unavailable.
- The Lua mock passed 83 checks, including same-name token reuse, matching alternate tokens, missing or restricted GUIDs, and post-click diagnostics. Real target selection and GUI behavior require a live Forever check.
### Live release checks reported by the owner (2026-12-14)

The owner reported that both requested Forever scenarios passed for the 0.1.3-beta candidate and authorized the Beta upload.

- [#1](https://github.com/iMagicKey/nemesis/issues/1) — manually add a character by first name and surname through the editor, then verify the entry persists after relogging.
- [#2](https://github.com/iMagicKey/nemesis/issues/2) — a click on an active nearby row selected the intended unit out of combat and was blocked in combat.

The report did not include the exact client build or enabled addon list. Keep the broader editor, unusual targeting conditions and compatibility checks open for separate verification.

## Remaining live coverage
1. Install the 0.1.3-beta candidate, back up NemesisDB, /console scriptErrors 1 and /reload.
2. Manual add in RU/EN: name field readable, no square, drag dialog, Save adds full first+last name, edit existing, cancel/undo, persistence. With a backed-up test profile containing both legacy and canonical keys, edit the legacy row and verify that the canonical row and both entries survive reload.
3. Target row outside combat while valid accessible nameplate present. Test multiple names/surnames and recycled plate tokens; the selected unit must match the row. When the game hides the player GUID, targeting should be unavailable and the marker should still work when the API permits it. In combat the action must be blocked. Collect /kos debug + Lua errors if broken.
4. Three marker presets, offset controls and fixed preview; live panel preview remains visible and exits cleanly.
5. PvP fight and death, both with opponent leaving: check recent fights, candidate labeling, + KoS and duplicate suppression. No automatic additions. Record if API returns nothing.
6. Verify sound, anti-spam, lost timer, auto-hide, guild/friendly matches, minimap and both UI languages.
7. Test with and without EllesmereUI and Details! (both installed by owner); look for taint, frame overlap, Lua errors, FPS. Capture client build and enabled addons. No need to share personal KoS database.

## Release gate
Critical Save and targeting regression must be addressed and verified (or limitations explicitly accepted by owner), safety tests green, no known severe UI errors. Use Beta for new CurseForge uploads and document pending verification. Update this document with version, date, exact observed result, not guesses.

## 0.1.4-beta candidate (2026-12-14)

The Lua suite checks the real addon's callbacks with mocked frames and saved data. It covers saving through a stale filter, named undo, list pagination, the encounter journal, profile isolation, language selection, resize persistence, transfer text, panel lock and sound selection. The GitHub Actions CI also checks Lua syntax, release metadata and the installation ZIP. Layout, hit detection, audio playback and interoperability require the Forever client.

Close the client and back up `WTF/Account/<account>/SavedVariables/Nemesis.lua` before upgrading. In Forever, enable Lua errors (`/console scriptErrors 1`) and `/reload`. Test with Nemesis alone first, then with both EllesmereUI and Details! enabled. Record the client build, UI scale, addon versions, first error and `/kos debug` output. Use test names or redact private names in screenshots.

| Scenario | Expected behavior |
| --- | --- |
| [#9](https://github.com/iMagicKey/nemesis/issues/9) NPC click-through | Put the work window, Settings, editor and enemy panel over an interactable NPC. Click the backgrounds and use several controls. The NPC does not receive those clicks. Click the NPC outside the addon and confirm dialogue still works. |
| [#10](https://github.com/iMagicKey/nemesis/issues/10) Saved character and guild | In RU and EN, apply a filter that excludes a new name. Add a character with a two-part name and a guild. Each appears immediately in its own tab and posts one system confirmation. Edit a note and override, search by name and note, delete, use named undo, relog and check persistence. |
| [#11](https://github.com/iMagicKey/nemesis/issues/11) Scrolling and resizing | Add enough records for multiple pages, use the wheel over the rows and move between pages. Tabs, filters and footer stay in place. Resize both windows at two UI scales; check for clipping at the minimum size and reload to verify the two sizes. |
| Journals | Scroll encounter rows, add then remove a character from KoS, and confirm statistics and logged encounters stay intact. Check recent fights with and without accessible data. Verify candidate labeling, fixed controls and manual entry. Check RU titles and rows for missing glyphs. |
| Settings and transfer | Verify the active profile and language dropdown. Switch to a character profile and back without mixing data. Confirm Select all preserves the text and only the text area scrolls. |
| Panel and alerts | Lock the panel, attempt to drag, then unlock and move it. Preview every offered sound, check Master volume, test a per-entry override and confirm an encounter respects sound enable and cooldown settings. Repeat the out-of-combat and combat targeting checks from #2. |

Keep issues #9, #10 and #11 open until their client results are recorded. The owner requested distribution through CurseForge on 2026-12-14 so they can perform these client checks from the Beta channel. No new in-game result has been reported.

## 0.1.5-alpha interface and detection review (2026-12-14)

| Scenario | Pass condition in WoW Forever |
| --- | --- |
| Same-faction target without friendly nameplates | Select a nearby same-faction player with a two-part name, add them to KoS and wait at least ten seconds. The row stays active. Turn nameplates on and off while holding the target. After clearing the target and moving the cursor away, the row goes gray after the configured grace period and expires after the retention period. Repeat alongside an accessible enemy and in an instance. |
| Window controls | Close the workspace and Settings with × and Esc. Open the editor from KoS, a journal, the minimap and the nearby panel. Verify Cancel and × discard the draft, Esc works while typing, Enter saves valid values, and focus returns to the expected window. Try closing mid-drag and at two UI scales in RU and EN. |
| Action hierarchy | In a journal, compare the filled Add to KoS button, the destructive Remove button and the neutral editing action. Verify undo restores the chosen player and leaves encounter history intact. Inspect tooltips on the pushpin, close and pagination controls. |
| Nearby panel | Confirm the pin changes orientation when locked, dragging is disabled only while locked, and the close control hides the current panel. Verify rows and page buttons at the minimum width. Repeat the earlier out-of-combat targeting checks. |
| Profile and transfer | Preview an alert with channels off and on, paste a malformed import, and retry with valid data. Check added and skipped counts. Open a journal clear prompt and switch profiles before confirming. Verify the other profile remains intact. |

This build was uploaded as Alpha. New uploads use Beta. Lua mock results are recorded in the installation ZIP.

## 0.1.6 follow-up (2026-12-15)

- Move and resize the window, toggle Settings and KoS, then reload. The position and dimensions should stay the same.
- Add a selected character from Characters and their guild from Guilds. Check the explanations when there is no target, no guild or a duplicate.
- In Encounters, check the recorded name and guild, distinguish the sword and shield in RU and EN, and use each to add, remove and undo without clearing the encounter. Older rows without a recorded guild should show the guild as unavailable.
- Open marker and panel previews at their highest scale or offset. Verify the samples fit and leave room for the controls. Verify Diagnostics prints to chat.

Client layout and rendering still require a live Forever check.

## 0.1.7-beta selector and encounter symbols

In both UI languages, open a KoS entry editor and the language and sound settings. Each dropdown should show its label and a chevron and still allow changing its value. In Encounters, add then remove a player and a guild. The sword and shield buttons should show `+` to add and `-` to remove. The layout and glyphs still need a check in Forever.

## 0.1.8-beta UI follow-up

- Check visible bordered close controls in the work window, editor, panel and journal confirmation.
- Switch between KoS Characters and Guilds with a selected player and verify the same name and guild are visible. Try missing target and missing guild.
- Open both journals. Confirm the clear dialog names the correct journal and Cancel, Escape and close preserve entries. Confirm only the selected journal clears.
- In panel settings, show demo data at scale 1.6 and adjust width, opacity, sort and position. Demo uses the same widget as live detection and exits on switching tabs or closing settings. Check demo rows cannot target or open an editor.
- The Lua mock exercises callbacks and configured scale. Window layering, clipping and click hit areas require a live WoW Forever check.

## 0.1.9-beta panel placement

In Forever, unlock the nearby panel and move it away from the center. Turn demo data on and off while the panel is always visible. Its top-left position should stay fixed as the contents and height change. Drag it in demo mode and change scale from 0.6 to 1.6. Switch back to live rows and reload the UI. The panel should retain the new position, subject to the client keeping it on-screen. Repeat in automatic mode with no live rows until a target appears.

The mock covers conversion to screen-relative coordinates, shared demo and live placement, scale changes and rebuilding from SavedVariables. The guide images are recreations with sample data.

In Forever, target stacked friendly and hostile nameplates and try all three marker presets at minimum height. Check the badge is above its own plate and leaves the name and health bar readable. Repeat with EllesmereUI enabled.

## 0.1.10-beta nearby panel actions

Open the panel menu using the three-dot button, then a right-click on the header. Verify Configure opens the panel settings, Lock and Unlock change dragging availability, and Hide follows the current visibility mode. During demo, Hide ends the sample display. Right-click on actual rows should still edit the matching KoS entry.
