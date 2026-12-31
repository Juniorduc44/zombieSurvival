#!/usr/bin/env bash
# Turnover preflight v2.1. Read-only and offline.
set -eu
export PACKAGE="$(cd "$(dirname "$0")" && pwd)"
test -f project.godot || { echo "Run from game root"; exit 1; }
for name in START CURRENT SETUP PLAYTEST DIAGNOSE CHANGE SAVE; do
  test -s "$PACKAGE/$name.md" || { echo "Missing turnover/$name.md"; exit 1; }
done
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git --no-optional-locks status -sb
  git log -1 --oneline
else
  echo "No Git checkout detected. Verify source in SETUP.md."
fi
if command -v python3 >/dev/null; then
python3 - <<'PY'
from pathlib import Path
main_url="https://github.com/Juniorduc44/zombieSurvival/blob/main/"
import json,re,os
package=Path(os.environ['PACKAGE'])
for page in package.glob("*.md"):
    for ref in re.findall(r'\]\(([^)]+)\)',page.read_text()):
        if ref.startswith(main_url):
            ref="../"+ref[len(main_url):]
        if "://" not in ref and not ((Path(ref[3:]) if ref.startswith("../") else package/ref.split("#")[0])).is_file():
            raise SystemExit(f"Missing link in {page}: {ref}")
v="v"+Path("core/version.gd").read_text().split('"')[1]
published=json.loads(Path("builds.json").read_text())[-1]["version"]
print("Source",v,"Manifest",published)
if v!=published or published not in (package/"CURRENT.md").read_text():
    raise SystemExit("Version drift. Review SETUP.md and CURRENT.md.")
print("Local links and version markers checked. Remote and gameplay unverified.")
PY
else
  echo "Python 3 unavailable. Compare version and links manually."
fi
