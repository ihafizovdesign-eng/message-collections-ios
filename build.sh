#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/../Telegram-iOS"
mkdir -p "$here/logs"
python3 - "$here" <<'PY'
from pathlib import Path
import hashlib, json, sys
base = Path(sys.argv[1])
ver, digest = json.loads(Path("versions.json").read_text())["bazel"].split(":")
path = base / "tools" / f"bazel-{ver}-darwin-arm64"
if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
    raise SystemExit("Bazel SHA-256 mismatch")
config = base / "simulator.json"
if not config.exists():
    data = json.loads(Path("build-system/template_minimal_development_configuration.json").read_text())
    data.update(bundle_id="org.shumdemo.Telegram", api_id="0", api_hash="0"*32, team_id="SHUMDEMO00", app_specific_url_scheme="shumdemo")
    config.write_text(json.dumps(data, indent=2)+"\n")
PY
python3 -u build-system/Make/Make.py --bazel "$here/simulator-bazel" build \
    --configurationPath "$here/simulator.json" --xcodeManagedCodesigning \
    --buildNumber="${BUILD_NUMBER:-$(date +%s)}" --configuration=debug_sim_arm64 "$@" \
    2>&1 | tee "$here/logs/build.log"
test -f bazel-bin/Telegram/Telegram.ipa
