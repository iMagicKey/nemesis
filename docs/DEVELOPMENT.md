# Development quick start

Clone https://github.com/iMagicKey/nemesis.git, read AGENTS.md. No third-party runtime libraries.

Requirements: Lua 5.4 and Python 3.10+ for development. On Ubuntu: sudo apt-get install lua5.4. The fallback tests/run_lua.py uses liblua5.4.so.0.

Run from repository root:

    for f in Nemesis/*.lua; do luac5.4 -p "$f" || exit 1; done
    (cd Nemesis && lua5.4 ../tests/mock.lua)
    python3 scripts/package.py --expected-version 0.1.1-alpha
    python3 scripts/publish.py --version 0.1.1-alpha --channel alpha --game-version 1.60.1 --dry-run

Alternative mock execution: (cd Nemesis && python3 ../tests/run_lua.py ../tests/mock.lua).

The package and no-network publish dry run passed locally at handoff. The mock simulates frames and API; it tests click attributes, not real targeting, and cannot validate taint or font rendering.

The optional script scripts/export_logo.py regenerates a 512x512 listing logo from the actual game TGA using Pillow (pip install Pillow). The previous separately rendered listing PNG and initial mockup are not included. Design requirements are captured in PROJECT.md.

## Publishing using an authenticated terminal

After owner configures CF_API_TOKEN and repository variables, check CI and live release gates. Use GitHub Actions workflow dispatch, for example:

    gh workflow run publish.yml --repo iMagicKey/nemesis --ref main -f version=0.1.1-alpha -f channel=alpha -f game_version=1.60.1 -f approved=true
    gh run list --repo iMagicKey/nemesis --workflow publish.yml

This is an example of invocation, not a recommendation to publish the current unverified build. If game-version display name differs, use the exact name from the author API. Only run with authorization; the boolean confirms release readiness, not a substitute for review. Do not retry an uncertain upload until checking the Author Portal. The GitHub connector may not support workflow dispatch, in which case use authenticated gh or the Actions UI.

Do not upload an Alpha source as Beta; bump both version strings, update changelog/test evidence, and pass gates before changing channels.
