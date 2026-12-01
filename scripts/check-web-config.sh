#!/usr/bin/env bash
# Fail before PostCSS/Next loads web/postcss.config.js when that file
# hides extra code on a long line. Prints lengths only, never file contents.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
file="$root/web/postcss.config.js"
max_bytes=2000
max_line=400

if [[ ! -f "$file" ]]; then
  echo "missing web/postcss.config.js" >&2
  exit 1
fi

python3 - "$file" "$max_bytes" "$max_line" <<'PY'
import sys

path, max_bytes, max_line = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
data = open(path, "rb").read()
if len(data) > max_bytes:
    print(f"web/postcss.config.js is {len(data)} bytes; refusing to load it", file=sys.stderr)
    sys.exit(1)
text = data.decode("utf-8", "replace")
for token in ("eval(", "A8-4021-7", "child_process"):
    if token in text:
        print(f"web/postcss.config.js contains a banned token", file=sys.stderr)
        sys.exit(1)
for number, line in enumerate(text.splitlines(), 1):
    if len(line) > max_line:
        print(
            f"web/postcss.config.js:{number}: line is {len(line)} characters",
            file=sys.stderr,
        )
        sys.exit(1)
PY
