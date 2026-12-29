#!/usr/bin/env bash
# Regenerate the dual-architecture TOS packages from src/.
# src/config.ini is the x86_64 template; the aarch64 package differs only in
# the "platform" field.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p dist
for platform in x86_64 aarch64; do
  stage="$(mktemp -d)"
  python3 - "$platform" "$stage/config.ini" <<'PY'
import json, sys
cfg = json.load(open("src/config.ini"))
cfg["platform"] = sys.argv[1]
open(sys.argv[2], "w").write(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n")
PY
  cp src/docker-compose.yml src/lfy-memos.lang src/lfy-memos.svg "$stage/"
  tar -czf "dist/lfy-memos-${platform}.tar.gz" -C "$stage" \
    config.ini docker-compose.yml lfy-memos.lang lfy-memos.svg
  rm -rf "$stage"
  echo "built dist/lfy-memos-${platform}.tar.gz"
done
