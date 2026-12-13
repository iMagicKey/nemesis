# Nemesis — Personal PvP Assistant

Personal, standalone World of Warcraft: Forever addon. Current development version: **0.1.2-alpha**, Interface 16001 (client 1.60.1). The project is experimental, not Blizzard-certified.

Start with [AGENTS.md](AGENTS.md), [project specification](docs/PROJECT.md), [game-test status](docs/TESTING.md), and [CurseForge release procedure](docs/RELEASE.md). Do not treat mock tests as live client verification.

## Install
Extract the installation ZIP into the Forever client's Interface/AddOns directory so Nemesis/Nemesis.toc exists. Open with /kos or /nemesis. Back up WTF SavedVariables before replacing a version; keep the Nemesis folder and NemesisDB database name.

## Status
0.1.0-alpha was tested in-game by the owner; The 0.1.2-alpha build includes the 0.1.1-alpha fixes and preserves existing KoS entries when editing them. It awaits a new in-game test pass. No automatic release on ordinary pushes. Public Beta requires confirmed critical fixes and owner-approved publishing configuration.

## Privacy and compliance
Local data only, no automatic attacks, no protected data workarounds, no background targeting. No external binaries in the addon. See AGENTS.md.
