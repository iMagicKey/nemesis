# Nemesis — Personal PvP Assistant

**A personal Kill on Sight list for World of Warcraft: Forever.** Nemesis helps you remember players and guilds you have chosen to track. When one becomes visible to the game in the open world, the addon can mark their nameplate, show their status in a nearby panel and play an alert. You can use it for characters of either faction, with no companion addon required.

The steps below describe the **0.1.10-beta candidate** for **WoW Forever 1.60.1** (Interface 16001). The test build uses the Beta channel on CurseForge. The illustrations recreate the current interface with sample data outside the WoW client.

## Install and get started

1. Download the Forever ZIP for the version you want to test. Find published files on [CurseForge](https://www.curseforge.com/wow/addons/nemesis-personal-pvp-assistant) and candidate builds under [GitHub Actions](https://github.com/iMagicKey/nemesis/actions/workflows/ci.yml) in the **Nemesis-installation** artifact. If Actions wraps the download in a second ZIP, open it and extract the Nemesis ZIP inside.
2. With the game closed, extract the `Nemesis` folder into the Forever client's `Interface/AddOns` directory. Check for `Interface/AddOns/Nemesis/Nemesis.toc`.
3. Enable **Nemesis** in the game's AddOns list and type `/kos` or `/nemesis`. Turn on enemy nameplates in WoW and show friendly nameplates if you also want to track friendly players.
4. Select a player and type `/kos add`, or open **KoS → Characters → Add** and enter the character's first name and surname. Add a guild under **KoS → Guilds** or open the current target's guild editor with `/kos guild`.

For updates, keep the same addon folder name. If your list matters to you, close the game and back up your `WTF/Account/<account>/SavedVariables/Nemesis.lua` and any `.bak` file before replacing the addon. That preserves the complete database, including settings and journals.

## Build a watchlist

![Recreated interface preview of the KoS list and entry editor](media/kos-editor-preview.png)

Maintain separate lists of **characters** and **guilds**. A character's own entry takes precedence over a matching guild entry. Use the editor to add a note, set priority from 1 to 3, and override the global sound, banner, flash, chat and marker settings. The editor can also use its own alert sound, marker layout and icon. Search by name or note. Each KoS tab offers a quick add for the selected player or their guild. After adding a record, Nemesis shows its row and posts a local system message. Use **Restore: <name>** or `/kos undo` to restore the most recently deleted entry in the current profile and session.

The main window shows the list, encounter log and recent fights. Use **Settings** in the header to switch sections in the same window. Drag the title bar to move it and the bottom-right corner to resize it. Both sections use the same saved position and size. Close the active window with × or Esc. In the editor, closing or pressing Cancel discards unsaved changes.

Left-click the minimap icon to open Nemesis, right-click for quick actions and Shift+left-click to toggle the nearby panel. You can move or hide the icon. Addon keybindings are available in the game's keybinding settings. The optional portrait menu is experimental.

## See who is nearby

![Recreated interface preview of the marker controls and nearby panel](media/detection-preview.png)

A marker can show the Nemesis icon, a standard skull, a bordered KoS badge, or a bordered icon. The marker sits above the nameplate. The **Visual markers** page shows a fixed preview and lets you change icon size, vertical offset, opacity, pulse and the colors for hostile players, friendly players and guild matches.

The **Enemy panel** can appear automatically, stay visible, or use a manual override. Adjust width, scale, opacity, rows per page, position and sorting. Open the three-dot menu or right-click the header to configure, lock or unlock, or hide the panel. In panel settings, Show demo data fills the real widget with sample rows at the current size, scale and position. Drag its header in either mode to set the shared position. The position is saved across reloads. Leaving panel settings ends the demo. By default an entry dims after **2 seconds** without confirmation and disappears from the panel **60 seconds** after last detection. The saved KoS entry stays in your list. Right-click a player row to open its KoS editor. A left-click can attempt to select an accessible unit outside combat. If the game declines the action, select its nameplate directly.

Alerts include **sound**, **banner**, **chat** and **edge flash**. Sound is enabled by default. In **Settings → Notifications**, choose a built-in signal available in your client and press **Preview sound** to hear it. You can also adjust the default cooldowns of **5 seconds globally** and **120 seconds per character**. Continuous detection does not repeat the alert.

## Review encounters and recent fights

![Recreated interface preview of recent fights and alert settings](media/fights-alerts-preview.png)

- **Encounter log** records sightings with a timestamp and zone and keeps a configurable history. Each row shows the character and any guild recorded at the time. The sword manages that character, and the shield manages their guild. A plus adds the entry and a minus removes it while preserving the encounter. Configure recording and retention under **Settings → Logs**.
- **Recent fights** is experimental. It can show accessible incoming-damage entries from death recap or the game's damage meter. A meter name is a candidate. Check the name before using **Add to KoS** to open the editor. To enter a name manually, open KoS → Characters.
- **General settings** offers an account-wide or character-specific database and automatic, English or Russian UI language. Profiles stay separate. **Import / export** shares selected list fields in `NEMESIS1` text format. Use **Select all**, then Ctrl+C to copy. The import result reports how many entries were added or skipped. Imports add entries without replacing existing ones. Use the SavedVariables backup for a full copy.

Confirm before clearing either journal. See the [changelog](../Nemesis/CHANGELOG.txt) for version history.

## Commands at a glance

| Command | Action |
| --- | --- |
| `/kos`, `/nemesis` | Toggle the main window |
| `/kos add [name]`, `/kos edit [name]`, `/kos remove [name]` | Manage a named character or the current target |
| `/kos toggle` | Toggle the current target in KoS |
| `/kos guild [name]`, `/kos unguild <name>` | Add or remove a guild |
| `/kos panel`, `/kos settings`, `/kos battles` | Open or toggle the relevant UI |
| `/kos test`, `/kos undo`, `/kos debug` | Test alerts, undo a removal, or display diagnostics |

## What WoW controls

Detection uses visible nameplates, your current target and mouseover in the open world. A selected same-faction player stays active while the game exposes their identity, even with friendly nameplates disabled. It does not expose hidden players or measure actual distance. Target selection requires a deliberate click outside combat and is also blocked while selecting a spell target or holding an item on the cursor. Nemesis keeps its data local and does not automate combat or add players to KoS automatically.

Nemesis has no dependency on EllesmereUI or Details!. The 0.1.10-beta interface and compatibility with those addons still need [in-game testing](TESTING.md). To report an issue, include the exact client build, enabled addons, reproduction steps and `/kos debug` output. Please leave your private KoS list out of the report. [GitHub Issues](https://github.com/iMagicKey/nemesis/issues)

[Русское руководство и команды](../Nemesis/README_RU.txt)
