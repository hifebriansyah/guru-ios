#!/usr/bin/env python3
"""Writes the Lucide icons (as SVG, tinted by the app) into Guru/Assets.xcassets and draws the app icon.

    python3 tools/make_icons.py [path to a lucide-react package]

The icons come from lucide-react (default: ../guru-web/node_modules/lucide-react). The app icon needs Pillow (pip3 install pillow).
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LUCIDE = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT.parent / "guru-web/node_modules/lucide-react"
OUT = ROOT / "Guru/Assets.xcassets"
ICONS = ["arrow-up", "info", "moon", "settings-2", "share-2", "shield", "sun", "x"]
INFO = {"info": {"author": "xcode", "version": 1}}


def write(folder: Path, contents: dict) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "Contents.json").write_text(json.dumps(contents | INFO, indent=2) + "\n")


def lucide(name: str) -> str:
    source = (LUCIDE / f"dist/esm/icons/{name}.mjs").read_text()
    if alias := re.search(r"from ['\"]\./([\w-]+)\.mjs['\"]", source):
        return lucide(alias[1])
    shapes = re.findall(r'\[\s*"(\w+)",\s*\{(.*?)\}\s*\]', source, re.S)
    if not shapes:
        raise SystemExit(f"no shapes in {name}")
    body = "".join(
        f"<{tag} " + " ".join(f'{k}="{v}"' for k, v in re.findall(r'(\w+): "([^"]*)"', attrs) if k != "key") + "/>" for tag, attrs in shapes
    )
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="2"'
            f' stroke-linecap="round" stroke-linejoin="round"><!-- Lucide "{name}" (https://lucide.dev, ISC License) -->{body}</svg>\n')


write(OUT, {})
for icon in ICONS:
    folder = OUT / f"{icon}.imageset"
    write(folder, {"images": [{"filename": f"{icon}.svg", "idiom": "universal"}],
                   "properties": {"preserves-vector-representation": True, "template-rendering-intent": "template"}})
    (folder / f"{icon}.svg").write_text(lucide(icon))

# the app icon: the site's own drawing of the logo (../guru-web/tools/make_icons.py) on the dark page colour
sys.path.insert(0, str(ROOT.parent / "guru-web/tools"))
sys.dont_write_bytecode = True
from make_icons import PAGE, draw  # noqa: E402

(OUT / "AppIcon.appiconset").mkdir(parents=True, exist_ok=True)
draw(1024, 0.2, PAGE).convert("RGB").save(OUT / "AppIcon.appiconset/icon.png")
write(OUT / "AppIcon.appiconset", {"images": [{"filename": "icon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}]})
print(f"wrote {len(ICONS)} icons and the app icon")
