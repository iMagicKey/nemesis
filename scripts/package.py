#!/usr/bin/env python3
"""Build the installable Nemesis archive from the checked-out source."""
import argparse
import re
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "Nemesis"
DIST = ROOT / "dist"
VERSION_RE = r"\d+\.\d+\.\d+-beta(?:[.-]\d+)?"


def version():
    toc = (ADDON / "Nemesis.toc").read_text(encoding="utf-8")
    match = re.search(r"^## Version:\s*(\S+)\s*$", toc, re.M)
    if not match or not re.fullmatch(VERSION_RE, match[1]):
        raise ValueError("Invalid or missing TOC version")
    core = (ADDON / "Core.lua").read_text(encoding="utf-8")
    core_match = re.search(r"^N\.version\s*=\s*['\"]([^'\"]+)['\"]", core, re.M)
    if not core_match or core_match[1] != match[1]:
        raise ValueError("TOC and Core.lua versions differ")
    for line in toc.splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            path = ADDON / line.replace("\\", "/")
            if not path.is_file() or not path.resolve().is_relative_to(ADDON.resolve()):
                raise ValueError(f"Missing/invalid TOC entry: {line}")
    return match[1]


def check_release_texts(current):
    versioned_lines = {
        "README.md": r"^Personal,.*Current Beta: \*\*([^*]+)\*\*",
        "docs/USER-GUIDE.md": r"^The steps below describe the \*\*(\S+) candidate\*\*",
        "Nemesis/README_RU.txt": r"^Версия (\S+)",
        "Nemesis/TEST_RESULTS.txt": r"^Nemesis (\S+)",
        "Nemesis/CHANGELOG.txt": r"\A(\S+) — .+\n- \S",
    }
    for path, pattern in versioned_lines.items():
        match = re.search(pattern, (ROOT / path).read_text(encoding="utf-8"), re.M)
        if not match or match[1] != current:
            raise ValueError(f"Update {path} for {current}")

    description = (ROOT / "docs/CURSEFORGE-DESCRIPTION.md").read_text(encoding="utf-8")
    if re.search(r"\b\d+\.\d+\.\d+-(?:alpha|beta)\b", description):
        raise ValueError("Link to Files for the current version in the CurseForge Description")


def build(expected=None):
    v = version()
    if expected is not None and expected != v:
        raise ValueError(f"Expected {expected}, source is {v}")
    check_release_texts(v)
    files = []
    for path in sorted(ADDON.rglob("*")):
        rel = path.relative_to(ADDON)
        if path.is_symlink():
            raise ValueError(f"Symlink not allowed: {rel}")
        if not path.is_file():
            continue
        if any(part.startswith(".") for part in rel.parts):
            raise ValueError(f"Hidden file not allowed: {rel}")
        if any(part.lower() in {"savedvariables", "wtf", "nemesisdb.lua", "nemesisdb.lua.bak"} for part in rel.parts):
            raise ValueError(f"User data not allowed: {rel}")
        if path.suffix.lower() not in {".lua", ".toc", ".xml", ".txt", ".md", ".tga", ".blp", ".png", ".ogg", ".wav", ".mp3", ".ttf", ".otf"}:
            raise ValueError(f"Unexpected addon file: {rel}")
        files.append(path)
    for required in ("Nemesis.toc", "Core.lua", "Media/Logo.tga"):
        if ADDON / required not in files:
            raise ValueError(f"Missing required file: {required}")
    DIST.mkdir(exist_ok=True)
    dest = DIST / f"Nemesis-v{v}-Forever.zip"
    with ZipFile(dest, "w", compression=ZIP_DEFLATED, compresslevel=9) as z:
        for path in files:
            info = ZipInfo(path.relative_to(ROOT).as_posix(), date_time=(2020, 1, 1, 0, 0, 0))
            info.compress_type = ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            z.writestr(info, path.read_bytes(), compresslevel=9)
    with ZipFile(dest) as z:
        if z.testzip() is not None or "Nemesis/Nemesis.toc" not in z.namelist():
            raise ValueError("Invalid ZIP")
        if any(not name.startswith("Nemesis/") for name in z.namelist()):
            raise ValueError("Invalid archive root")
    return dest


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--expected-version")
    args = parser.parse_args()
    print(build(args.expected_version))
