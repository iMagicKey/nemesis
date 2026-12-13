# CurseForge publishing runbook

## One-time owner setup
1. Create World of Warcraft addon project in https://authors.curseforge.com/ (PvP; English/Russian; use original logo). Project name Nemesis — Personal PvP Assistant, summary below. Confirm license choice (MIT proposed, not presumed approved).
2. Record numeric project ID and the exact supported game version ID for Forever 1.60.1. Do not confuse TOC interface 16001 with CurseForge numeric version ID. Check author portal and authenticated GET https://wow.curseforge.com/api/game/versions (X-Api-Token) for current version mapping. Do not guess.
3. In CurseForge account API Tokens create an **author upload token**, not the Core API key. In GitHub repo Settings → Secrets and variables → Actions create secret CF_API_TOKEN and repository variables CF_PROJECT_ID and CF_GAME_VERSION_ID. Never share token in chat or commit it. Enable Actions, allow workflow if repository policy permits; use owner-approved release environment/approval if desired.
4. Submit initial reviewed Beta/Release once critical fixes verified; Alpha-only projects may not appear in client. Check current moderation requirements. Do not publish unverified build as stable. Select Alpha release channel in CurseForge App after project approval to receive test builds.

## Automated release procedure
- Normal pushes and PRs run CI/build only. Use Actions → Publish CurseForge → Run workflow on main, explicit version and channel, after checking docs/TESTING.md and owner publication approval. First make sure the CI workflow exists and passes. No automatic publish on any ordinary push.
- Check artifact, version matches TOC and source, top-level Nemesis folder, exact game version, changelog, no secrets or SavedVariables.
- Workflow uses the official author Upload API: multipart metadata JSON + file, X-Api-Token, POST https://wow.curseforge.com/api/projects/{projectId}/upload-file. On success save returned file ID and verify in Author Portal. Upload success is not moderation approval. Do not automatically retry uncertain POSTs: inspect portal first to avoid duplicate releases.
- Record file ID, channel, commit, version, date and moderation status in release notes. Owner can use CurseForge App to update after approval.
- If workflow cannot be installed or invoked by agent's GitHub permissions, owner can add/run it via GitHub UI; never bypass permission checks. Manual ZIP upload is a fallback.

Official docs: https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api
Project portal: https://authors.curseforge.com/
Repository: https://github.com/iMagicKey/nemesis

## Listing copy
Summary: Personal PvP assistant with customizable KoS lists, enemy nameplate markers, nearby enemy tracking and encounter history for WoW Forever.

Description: Nemesis is a lightweight personal PvP interface addon for World of Warcraft: Forever. It provides player and guild KoS lists, configurable local nameplate marks, nearby opponent panel, optional sounds and anti-spam, quick management, encounter history, RU/EN localization and minimap access. Experimental builds are under active development; game API limitations apply. It uses standard game API, does not automate combat, and does not transmit personal lists. Commands: /nemesis or /kos.
