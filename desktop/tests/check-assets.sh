#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
python - "$ROOT/assets/mine-hotbar.svg" "$ROOT/assets/mine-panorama.svg" <<'PY'
import sys
import xml.etree.ElementTree as ET

for path in sys.argv[1:]:
    root = ET.parse(path).getroot()
    assert root.tag.endswith("svg"), f"{path}: root is not SVG"
    assert root.attrib.get("viewBox"), f"{path}: missing viewBox"
    assert root.attrib.get("width") and root.attrib.get("height"), f"{path}: missing dimensions"
    for element in root.iter():
        for key, value in element.attrib.items():
            assert not key.endswith("href") or value.startswith("#"), f"{path}: external resource reference"
    print(f"Valid original SVG asset: {path}")
PY
grep -Fq 'mine-hotbar.svg' "$ROOT/MineHotbar.qml"
grep -Fq 'mine-panorama.svg' "$ROOT/Main.qml"
grep -Fq 'mine-hotbar.svg' "$ROOT/PKGBUILD"
grep -Fq 'mine-panorama.svg' "$ROOT/PKGBUILD"
echo "MineLinux original visual asset checks passed."
