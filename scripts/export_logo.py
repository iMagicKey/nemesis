#!/usr/bin/env python3
"""Generate a listing PNG from the exact game logo (optional Pillow dependency)."""
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1]
dest = root / "dist" / "Nemesis-CurseForge-logo.png"
dest.parent.mkdir(exist_ok=True)
with Image.open(root / "Nemesis" / "Media" / "Logo.tga") as im:
    im.convert("RGBA").resize((512, 512), Image.Resampling.LANCZOS).save(dest)
print(dest)
