# Agent instructions — Nemesis

Read docs/PROJECT.md, docs/TESTING.md and docs/RELEASE.md before changing code or publishing. Treat this repo as the source of truth; check current branch and changes before edits. Current baseline is 0.1.10-beta, target Forever 1.60.1 / Interface 16001. Preserve NemesisDB and migrate data without destructive resets. The game client is authoritative for API availability; a Lua mock is not proof of client compatibility.

## Non-negotiable safety
Use only supported Blizzard Lua/Frame API. Check access before indexing, comparing, formatting, storing or acting on potentially secret values. Never circumvent secret data, taint, combat lockdown, protected actions, or nameplate range. No external process, memory/network access, injection, input automation, combat automation, automatic target selection, or automatic KoS additions from combat. Do not inspect restricted combat logs or use Details as a workaround. Keep the addon local and standalone. Fail closed if data or an action is unavailable. Use deliberate clicks and revalidate the identity of a currently accessible unit for targeting; no attempts in combat unless a future explicitly documented supported mechanism is verified. Don't promise Blizzard approval.

## Workflow
1. Inspect latest source and open issues. Reproduce problems in tests, then implement the smallest reliable changes.
2. Run Lua syntax checks and the mock suite from Nemesis/ (lua5.4 ../tests/mock.lua or python3 ../tests/run_lua.py ../tests/mock.lua). Keep tests and docs current.
3. For every update, review the live CurseForge Description, repository listing copy, README, English and Russian guides, UI strings and image captions. Bump the version consistently and add a user-facing entry in Nemesis/CHANGELOG.txt for every release. Verify the changelog and project description after publishing. Check ZIP has exactly one top-level Nemesis directory, no user data, tokens, test scripts or executable tools.
4. Commit/PR to GitHub. Ordinary pushes are build-only. Follow docs/RELEASE.md for publishing; no release with failing tests or unverified critical regression. Never put tokens in commits, logs or chat. Do not claim upload succeeded without returned file ID.
5. Ask owner for live test results if needed; publish new versions on CurseForge in the Beta channel and record client checks separately. Use existing issue tracker and update docs/TESTING.md when confirmed.

UI: modern minimalism inspired by EllesmereUI, not copied assets. RU/EN automatic client locale + manual override. Keep previews fixed, dialogs draggable and responsive; include localization for new controls. No dependency on Details!/EllesmereUI.
