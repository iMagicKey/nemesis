#!/usr/bin/env python3
"""Explicit, single-attempt CurseForge author upload; no token in arguments or logs."""
import argparse
import json
import os
import re
import uuid
from urllib.error import HTTPError, URLError
from urllib.request import HTTPRedirectHandler, Request, build_opener

from package import ADDON, build, version

BASE = "https://wow.curseforge.com/api"


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def request_json(path, token, body=None, content_type=None):
    headers = {"X-Api-Token": token, "Accept": "application/json", "User-Agent": "Nemesis-release/1"}
    if content_type:
        headers["Content-Type"] = content_type
    req = Request(BASE + path, data=body, headers=headers)
    try:
        with build_opener(NoRedirect()).open(req, timeout=90) as response:
            return json.load(response)
    except HTTPError as exc:
        raise SystemExit(f"CurseForge HTTP {exc.code}; inspect Author Portal before any retry") from None
    except (URLError, TimeoutError, ValueError):
        raise SystemExit("CurseForge response uncertain; inspect Author Portal before any retry") from None


def resolve_game_version(versions, name, configured_id=None):
    if not isinstance(versions, list):
        raise SystemExit("Unexpected CurseForge game versions response")
    matching = {
        row["id"]
        for row in versions
        if isinstance(row, dict)
        and row.get("name") == name
        and type(row.get("id")) is int
        and row["id"] > 0
    }
    if configured_id is not None:
        if configured_id not in matching:
            raise SystemExit("Configured game-version ID/name did not match CurseForge; check Author Portal")
        return configured_id
    if len(matching) != 1:
        raise SystemExit("CurseForge did not return one ID for this exact game version name; check Author Portal")
    return matching.pop()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--version", required=True)
    p.add_argument("--channel", required=True, choices=("alpha", "beta", "release"))
    p.add_argument("--game-version", required=True, help="Expected exact CurseForge game version name")
    p.add_argument("--dry-run", action="store_true", help="Build and validate without credentials or network")
    args = p.parse_args()
    v = version()
    if args.version != v:
        raise SystemExit("Requested version does not match TOC/Core")
    expected_channel = "alpha" if "-alpha" in v else "beta" if "-beta" in v else "release"
    if args.channel != expected_channel:
        raise SystemExit("Channel must match the source version suffix")
    dest = build(v)
    changelog = (ADDON / "CHANGELOG.txt").read_text(encoding="utf-8")
    if args.dry_run:
        print(f"Dry run OK: {dest.name}, channel={args.channel}; no upload attempted")
        return
    token = os.environ.get("CF_API_TOKEN", "")
    project = os.environ.get("CF_PROJECT_ID", "")
    game_id = os.environ.get("CF_GAME_VERSION_ID", "")
    if not token or not re.fullmatch(r"[1-9][0-9]*", project):
        raise SystemExit("Set CF_API_TOKEN and a numeric CF_PROJECT_ID")
    if game_id and not re.fullmatch(r"[1-9][0-9]*", game_id):
        raise SystemExit("CF_GAME_VERSION_ID must be numeric when set")
    versions = request_json("/game/versions", token)
    game_version_id = resolve_game_version(versions, args.game_version, int(game_id) if game_id else None)
    metadata = {"changelog": changelog, "changelogType": "text", "displayName": f"Nemesis {v} — Forever", "gameVersions": [game_version_id], "releaseType": args.channel}
    boundary = "nemesis-" + uuid.uuid4().hex
    body = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"metadata\"\r\nContent-Type: application/json\r\n\r\n".encode() + json.dumps(metadata, ensure_ascii=False).encode() + f"\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{dest.name}\"\r\nContent-Type: application/zip\r\n\r\n".encode() + dest.read_bytes() + f"\r\n--{boundary}--\r\n".encode())
    result = request_json(f"/projects/{project}/upload-file", token, body, f"multipart/form-data; boundary={boundary}")
    if not isinstance(result, dict) or type(result.get("id")) is not int or result["id"] <= 0:
        raise SystemExit("No confirmed CurseForge file ID; inspect Author Portal before retry")
    print(f"CurseForge file ID: {result['id']}; moderation not yet confirmed")
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out:
            out.write(f"## CurseForge upload accepted\n\n- File ID: {result['id']}\n- Version: {v}\n- Channel: {args.channel}\n- Moderation: not confirmed\n")


if __name__ == "__main__":
    main()
