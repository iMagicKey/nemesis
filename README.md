# Nemesis — Personal PvP Assistant

Personal, standalone World of Warcraft: Forever addon. Development candidate: **0.1.3-beta**, Interface 16001 (client 1.60.1). The project is experimental, not Blizzard-certified.

See the [user guide and interface previews](docs/USER-GUIDE.md) or the [Russian quick start](Nemesis/README_RU.txt). For development, start with [AGENTS.md](AGENTS.md), [project specification](docs/PROJECT.md), [game-test status](docs/TESTING.md), and [CurseForge release procedure](docs/RELEASE.md). Do not treat mock tests as live client verification.

## Install
Extract the installation ZIP into the Forever client's Interface/AddOns directory so Nemesis/Nemesis.toc exists. Open with /kos or /nemesis. Back up WTF SavedVariables before replacing a version; keep the Nemesis folder and NemesisDB database name.

## Status
The owner tested 0.1.0-alpha in-game. The 0.1.2-alpha build includes the 0.1.1-alpha fixes and preserves existing KoS entries when editing them. It is the current public build. 0.1.3-beta adds identity checks for nearby row clicks. The owner confirmed the live editor and targeting scenarios, and CurseForge accepted the Beta upload. Moderation is pending confirmation. No automatic release on ordinary pushes. Public Beta requires confirmed critical fixes and owner-approved publishing configuration.

## Privacy and compliance
Local data only, no automatic attacks, no protected data workarounds, no background targeting. No external binaries in the addon. See AGENTS.md.
