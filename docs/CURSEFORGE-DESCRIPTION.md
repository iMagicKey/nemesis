Nemesis is a personal Kill on Sight (KoS) watchlist for open-world PvP in **World of Warcraft: Forever 1.60.1** (Interface 16001). Track players from either faction and their guilds. The addon marks accessible matches above their nameplates, shows them in a nearby panel and can play an alert. The interface is available in English and Russian. Open it with `/kos` or `/nemesis`.

## Manage your KoS lists

Open **KoS → Characters** or **KoS → Guilds** to add the selected player or their guild, or enter a name manually. Both tabs show the current target and guild. Add notes and priorities, customize each entry’s marker and alerts, and undo the most recent removal. Player entries take precedence over guild matches.

![KoS list and entry editor recreated with sample data](https://raw.githubusercontent.com/iMagicKey/nemesis/main/docs/media/kos-editor-preview.png)

## Customize markers, panel and alerts

- Choose a Nemesis icon, skull, bordered KoS badge or bordered icon. Markers appear above the nameplate. Adjust their size, height, opacity and colors in Visual markers.
- Open the nearby panel menu with **...** or by right-clicking its header. Configure, lock, unlock or hide the panel. In panel settings, **Show demo data** fills the real widget with sample rows so you can adjust its scale, width, opacity and position. The panel shares its saved position between demo and live use.
- Choose sound, banner, chat or edge flash. Set global and per-player cooldowns to limit repeated alerts.

![Nearby panel settings and live demo recreated with sample data](https://raw.githubusercontent.com/iMagicKey/nemesis/main/docs/media/detection-preview.png)

## Review encounters and recent fights

The Encounter log records the player, available guild, time and zone. The sword and shield buttons manage player and guild KoS entries directly from the log. Recent fights shows incoming damage when the game exposes death recap or damage meter data. Verify names from the damage meter before adding a player to KoS. Confirm before clearing either journal.

![Recent fights and notification controls recreated with sample data](https://raw.githubusercontent.com/iMagicKey/nemesis/main/docs/media/fights-alerts-preview.png)

These illustrations recreate the interface with sample data outside the WoW client.

## Install and update

Download the latest **Beta for Forever** from [Files](https://www.curseforge.com/wow/addons/nemesis-personal-pvp-assistant/files). With WoW closed, extract the ZIP so the addon is at `Interface/AddOns/Nemesis/Nemesis.toc`. Enable it and type `/kos`. Use the Forever client's nameplate settings to show enemy or friendly nameplates as needed. Back up Nemesis SavedVariables to preserve your lists, settings and journals when updating.

Nemesis works with player units exposed by the game in the open world. The panel can attempt target selection after a deliberate click outside combat. Lists and journals are stored locally. The addon requires no companion addon.

[User guide and illustrated previews](https://github.com/iMagicKey/nemesis/blob/main/docs/USER-GUIDE.md) · [Русское руководство](https://github.com/iMagicKey/nemesis/blob/main/Nemesis/README_RU.txt) · [Changelog](https://github.com/iMagicKey/nemesis/blob/main/Nemesis/CHANGELOG.txt)
