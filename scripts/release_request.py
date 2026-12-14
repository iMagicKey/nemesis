#!/usr/bin/env python3
"""Read a newly committed, explicitly approved CurseForge release request."""
import json
import os
import re
import subprocess
from pathlib import Path

from package import ROOT, VERSION_RE, version


def release_request(changes, source_version):
    if not re.fullmatch(VERSION_RE, source_version):
        raise ValueError("Invalid source version")
    path = f".github/curseforge-releases/{source_version}.json"
    if changes != [f"A\t{path}"]:
        raise ValueError("The release commit must add only the request for the checked-out version")
    return ROOT / path


def read_request(path):
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or data.get("approved") is not True:
        raise ValueError("The release request needs explicit owner approval")
    channel = data.get("channel")
    game_version = data.get("game_version")
    if channel not in ("alpha", "beta", "release"):
        raise ValueError("Invalid release channel")
    if not isinstance(game_version, str) or not re.fullmatch(r"[ -~]{1,128}", game_version):
        raise ValueError("Invalid CurseForge game version name")
    return channel, game_version


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def main():
    if git("rev-parse", "HEAD^") != os.environ["PUSH_BEFORE"]:
        raise SystemExit("Push the release request as a single commit")
    source_version = version()
    changes = git("diff", "--name-status", "--no-renames", "HEAD^", "HEAD").splitlines()
    path = release_request(changes, source_version)
    channel, game_version = read_request(path)
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
        print(f"version={source_version}", file=output)
        print(f"channel={channel}", file=output)
        print(f"game_version={game_version}", file=output)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error)) from None
