# Nemesis — Personal PvP Assistant

**A personal Kill on Sight list for World of Warcraft: Forever.** Nemesis helps you remember players and guilds you have chosen to track. When one becomes visible to the game in the open world, the addon can mark their nameplate, show their status in a nearby panel and play an alert. You can use it for characters of either faction, with no companion addon required.

The current test build is **0.1.2-alpha** for **WoW Forever 1.60.1** (Interface 16001). The annotated views below were recreated from the addon's UI layout with sample data. They show what to look for when opening the addon.

## Install and get started

1. Download the Forever ZIP from the [CurseForge listing](https://www.curseforge.com/wow/addons/nemesis-personal-pvp-assistant) after approval, or use the [GitHub Actions run](https://github.com/iMagicKey/nemesis/actions/runs/49115058177#artifacts) (download **Nemesis-publish-candidate** under **Artifacts** while signed into GitHub). If GitHub wraps the download in a second ZIP, open it and extract the Nemesis ZIP inside.
2. With the game closed, extract the `Nemesis` folder into the Forever client's `Interface/AddOns` directory. Check for `Interface/AddOns/Nemesis/Nemesis.toc`.
3. Enable **Nemesis** in the game's AddOns list and type `/kos` or `/nemesis`. Turn on enemy nameplates in WoW and show friendly nameplates if you also want to track friendly players.
4. Select a player and type `/kos add`, or open **Characters → Add** and enter the character's first name and surname. Add a guild under **Guilds** or open the current target's guild editor with `/kos guild`.

For updates, keep the same addon folder name. If your list matters to you, close the game and back up your `WTF/Account/<account>/SavedVariables/Nemesis.lua` and any `.bak` file before replacing the addon. That preserves the complete database, including settings and journals.

## Build a watchlist

![Recreated interface preview of the KoS list and entry editor](media/kos-editor-preview.png)

Maintain separate lists of **characters** and **guilds**. A character's own entry takes precedence over a matching guild entry. Use the editor to add a note, set priority from 1 to 3, and override the global sound, banner, flash, chat and marker settings. The editor can also use its own alert sound, marker layout and icon. Use **Undo removal** or `/kos undo` to restore the most recently deleted entry in the current session.

Left-click the minimap icon to open Nemesis, right-click for quick actions and Shift+left-click to toggle the nearby panel. You can move or hide the icon. Addon keybindings are available in the game's keybinding settings. The optional portrait menu is experimental.

## See who is nearby

![Recreated interface preview of the marker controls and nearby panel](media/detection-preview.png)

A marker can show the Nemesis icon, a standard skull, a border, or an icon and border together. The **Visual markers** page shows a fixed preview and lets you change icon size, vertical offset, opacity, pulse and the colors for hostile players, friendly players and guild matches.

The **Enemy panel** can appear automatically, stay visible, or use a manual override. Adjust width, scale, opacity, rows per page, position and sorting. By default an entry dims after **2 seconds** without confirmation and disappears from the panel **60 seconds** after last detection. The saved KoS entry stays in your list. A right-click opens its editor. A left-click can attempt to select an accessible unit outside combat. If the game declines the action, select its nameplate directly.

Alerts include **sound**, **banner**, **chat** and **edge flash**. Sound is enabled by default. Choose a signal, test the current alert settings and adjust the default cooldowns of **5 seconds globally** and **120 seconds per character**. Continuous detection does not repeat the alert.

## Review encounters and recent fights

![Recreated interface preview of recent fights and alert settings](media/fights-alerts-preview.png)

- **Encounter log** records sightings with a timestamp and zone and keeps a configurable history.
- **Recent fights** is experimental. It can show accessible incoming-damage entries from death recap or the game's damage meter. A meter name is a candidate. Check the name before using **+ KoS** to open the editor. When WoW exposes no data, you can still enter the name manually.
- **General settings** offers an account-wide or character-specific database and automatic, English or Russian UI language. Profiles stay separate. **Import / export** shares selected list fields in `NEMESIS1` text format. Imports add entries without replacing existing ones. Use the SavedVariables backup for a full copy.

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

Detection works in the open world using player units accessible to WoW's addon API. It does not expose hidden players or measure actual distance. Target selection requires a deliberate click outside combat and is also blocked while selecting a spell target or holding an item on the cursor. Nemesis keeps its data local and does not automate combat or add players to KoS automatically.

Nemesis has no dependency on EllesmereUI or Details!. In-game checks for the 0.1.2-alpha editor, row targeting and compatibility with those addons are still open. To report an issue, include the exact client build, enabled addons, reproduction steps and `/kos debug` output. Please leave your private KoS list out of the report. [GitHub Issues](https://github.com/iMagicKey/nemesis/issues)

[Русское руководство и команды](../Nemesis/README_RU.txt)
