# CurseForge publishing runbook

## One-time owner setup
1. Create World of Warcraft addon project in https://authors.curseforge.com/ (PvP; English/Russian; use original logo). Project name Nemesis — Personal PvP Assistant, summary below. Confirm license choice (MIT proposed, not presumed approved).
2. Record the numeric project ID and the exact CurseForge game version name for Forever 1.60.1. The workflow looks up that name through the authenticated Author API. If the name maps to multiple IDs, use the Author Portal or authenticated GET https://wow.curseforge.com/api/game/versions (X-Api-Token) to identify the correct ID and set CF_GAME_VERSION_ID. The TOC interface number 16001 serves a different purpose.
3. In CurseForge account API Tokens create an **author upload token**, not the Core API key. In GitHub repo Settings → Secrets and variables → Actions create secret CF_API_TOKEN and set CF_PROJECT_ID as an Actions variable or secret. Set CF_GAME_VERSION_ID as a variable or secret if an explicit ID is needed. When both forms exist, the variable takes precedence. Never share token in chat or commit it. Enable Actions, allow workflow if repository policy permits; use owner-approved release environment/approval if desired.
4. Select Beta for Nemesis in CurseForge App to receive new files after approval.

## Automated release procedure
- Check CI, docs/TESTING.md and the owner's current release authorization. Use Actions → Publish CurseForge → Run workflow on main with the approved version, channel and game version, or add a release request on main as described below. Each approved release uses one of these routes.
- To request a release from GitHub without the Actions UI, push a single commit that only adds `.github/curseforge-releases/<version>.json`. Use the version already present in the TOC and Core, with JSON such as `{"approved": true, "channel": "beta", "game_version": "1.60.1"}`. Keep old requests in Git and check the Author Portal before any manual retry. Changing an existing request or bundling it with source edits fails validation. Ordinary pushes and PRs run CI/build only.
- Review the live CurseForge Description against [the repository copy](CURSEFORGE-DESCRIPTION.md), and review README, both user guides, UI strings, image captions, release notes and the test report. Update the versioned `Nemesis/CHANGELOG.txt` with a summary of what users will see. Verify the published file and its changelog after upload.
- Check the installation ZIP for the exact game version and the top-level Nemesis directory. Packaging verifies the current version in TOC, Core, README, both user guides, test results and the first changelog entry.
- Workflow uses the official author Upload API: multipart metadata JSON + file, X-Api-Token, POST https://wow.curseforge.com/api/projects/{projectId}/upload-file. On success save returned file ID and verify in Author Portal. Upload success is not moderation approval. Do not automatically retry uncertain POSTs: inspect portal first to avoid duplicate releases.
- Record file ID, channel, commit, version, date and moderation status in release notes. Owner can use CurseForge App to update after approval.
- If workflow cannot be installed or invoked by agent's GitHub permissions, owner can add/run it via GitHub UI; never bypass permission checks. Manual ZIP upload is a fallback.

Official docs: https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api
Project portal: https://authors.curseforge.com/
Repository: https://github.com/iMagicKey/nemesis

## Distribution policy

On 2026-12-14 the owner asked to receive new Nemesis versions through CurseForge. Publish each new packaged version there as Beta after the release checks pass. Beta is the only channel accepted by the publish workflow and release requests. Record client checks separately. General development pushes continue to run CI without creating a release.

## Upload history

| Moscow date | Version | Channel | Source commit | CurseForge file ID | Moderation |
| --- | --- | --- | --- | --- | --- |
| 2026-12-13 | 0.1.2-alpha | Alpha | [`c52d393`](https://github.com/iMagicKey/nemesis/commit/c52d39335ba6083b9fbc81fa120c78f53bbbec4a) | [10275103](https://authors.curseforge.com/#/projects/1872209/files/10275103) | Under Review on 2026-12-13. Approved in the Author Portal on 2026-12-14 (Moscow date). |
| 2026-12-14 | 0.1.3-beta | Beta | [`7f51289`](https://github.com/iMagicKey/nemesis/commit/7f51289bc9625bd1406232b158562ba0d1a0ead8) | [10301079](https://authors.curseforge.com/#/projects/1872209/files/10301079) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-14 | 0.1.4-beta | Beta | [`903f789`](https://github.com/iMagicKey/nemesis/commit/903f78959603e6837db69bafab284a38bf005713) | [10301906](https://authors.curseforge.com/#/projects/1872209/files/10301906) | Upload accepted by CurseForge. Public availability unconfirmed. |
| 2026-12-14 | 0.1.5-alpha | Alpha | [`3c3016d`](https://github.com/iMagicKey/nemesis/commit/3c3016d347dda15e6d7ed34f6fc7ebc26366895d) | [10306601](https://authors.curseforge.com/#/projects/1872209/files/10306601) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-15 | 0.1.6-alpha | Alpha | [`30c77a2`](https://github.com/iMagicKey/nemesis/commit/30c77a29c7c756a5e0d1a751fb80ed6ec6984b3a) | [10313055](https://authors.curseforge.com/#/projects/1872209/files/10313055) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-15 | 0.1.6-beta | Beta | [`e5ff3db`](https://github.com/iMagicKey/nemesis/commit/e5ff3dba70b10117258ea53f406a7d211bddcb63) | [10324052](https://authors.curseforge.com/#/projects/1872209/files/10324052) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-15 | 0.1.7-beta | Beta | [`cb764f1`](https://github.com/iMagicKey/nemesis/commit/cb764f17e86243383c7b3de6a6930c8a24251d9e) | [10324401](https://authors.curseforge.com/#/projects/1872209/files/10324401) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-15 | 0.1.8-beta | Beta | [`9ab94a9`](https://github.com/iMagicKey/nemesis/commit/9ab94a9635865a876ebfaa0f905c18ddd0381856) | [10325160](https://authors.curseforge.com/#/projects/1872209/files/10325160) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-15 | 0.1.9-beta | Beta | [`d09075b`](https://github.com/iMagicKey/nemesis/commit/d09075b5fb5f9c6f7ab9ded134bec50393076a2e) | [10325786](https://authors.curseforge.com/#/projects/1872209/files/10325786) | Upload accepted by CurseForge. Moderation unconfirmed. |
| 2026-12-15 | 0.1.10-beta | Beta | [`c65f58e`](https://github.com/iMagicKey/nemesis/commit/c65f58e6a2810e2f665cde458c54ca4e2cd3aba9) | [10325809](https://authors.curseforge.com/#/projects/1872209/files/10325809) | Upload accepted by CurseForge. Moderation unconfirmed. |

The [0.1.10-beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49549988844) passed 211 Lua mock checks and uploaded the Forever 1.60.1 panel context menu.

The [0.1.9-beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49549441791) passed 208 Lua mock checks and uploaded the Forever 1.60.1 panel and marker fixes. The [user guide](USER-GUIDE.md) shows the updated interface recreations.

The [0.1.8-beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49539295312) passed 201 Lua mock checks and uploaded the Forever 1.60.1 UI follow-up.

The [0.1.7-beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49529866436) passed 185 Lua mock checks and uploaded the Forever 1.60.1 glyph fix.

The [0.1.6-beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49526615405) uploaded the Forever 1.60.1 ZIP after 176 Lua mock checks. This is the Beta build of the 0.1.6 changes.

The [0.1.6-alpha publish run](https://github.com/iMagicKey/nemesis/actions/runs/49397152232) passed 176 Lua mock checks and uploaded the Forever 1.60.1 ZIP. The [live client checks](TESTING.md#016-follow-up-2026-12-15) remain open.

The [0.1.5-alpha publish run](https://github.com/iMagicKey/nemesis/actions/runs/49336216188) passed 166 Lua mock checks and uploaded the Forever 1.60.1 ZIP. That upload accompanied the window and detection changes while the [client checks](TESTING.md#015-alpha-interface-and-detection-review-2026-12-14) are pending.

The [0.1.4-beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49286200408) passed 123 Lua mock checks and uploaded the Beta for WoW Forever 1.60.1. Keep the [live client checks](TESTING.md#014-beta-candidate-2026-12-14) open while the owner tests the build.

The [Beta publish run](https://github.com/iMagicKey/nemesis/actions/runs/49277115277) passed 83 Lua mock checks and uploaded the approved 0.1.3-beta for WoW Forever 1.60.1. Owner-reported live checks are recorded in [TESTING.md](TESTING.md).

The [publish run](https://github.com/iMagicKey/nemesis/actions/runs/49115058177) targeted project `1872209` and WoW Forever 1.60.1. The owner approved this test upload with [#1](https://github.com/iMagicKey/nemesis/issues/1) and [#2](https://github.com/iMagicKey/nemesis/issues/2) still open for live verification.

The Author Portal lists GitHub as the project source. GitHub Actions handles packaging and upload. The project is listed on the CurseForge website.

Use the [public Files page](https://www.curseforge.com/wow/addons/nemesis-personal-pvp-assistant/files) to verify the current downloadable Beta.

## Listing and media

Maintain the public CurseForge Description from [CURSEFORGE-DESCRIPTION.md](CURSEFORGE-DESCRIPTION.md). Link to Files and the changelog for version-specific information. The English and Russian guides use the current illustrations from GitHub. Review captions and images in the [CurseForge Media gallery](https://authors.curseforge.com/#/projects/1872209/media) separately.

During the next live Forever session, capture the Characters list and entry editor, the marker settings with a visible open-world nameplate and nearby panel, and Recent fights with permitted sample data. Use a test profile or mask player names, private notes and chat before adding the captures to the CurseForge gallery. Record the client build and enabled addons in [TESTING.md](TESTING.md).

## Listing copy
Summary: Personal PvP assistant with customizable KoS lists, enemy nameplate markers, nearby enemy tracking and encounter history for WoW Forever.

Description: Nemesis is a lightweight personal PvP interface addon for World of Warcraft: Forever. It provides player and guild KoS lists, configurable local nameplate marks, nearby opponent panel, optional sounds and anti-spam, quick management, encounter history, RU/EN localization and minimap access. Experimental builds are under active development; game API limitations apply. It uses standard game API, does not automate combat, and does not transmit personal lists. Commands: /nemesis or /kos.
