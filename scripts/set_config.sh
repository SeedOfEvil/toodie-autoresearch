#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
KEY="${1:?missing key}"
VALUE="${2:?missing value}"
python3 - <<PY
from pathlib import Path
cfg = Path('$CONFIG')
text = cfg.read_text().splitlines()
key = '$KEY'
value = '$VALUE'
out = []
found = False
for line in text:
    if line.startswith(f'{key}='):
        out.append(f'{key}={value}')
        found = True
    else:
        out.append(line)
if not found:
    out.append(f'{key}={value}')
cfg.write_text('\n'.join(out) + '\n')
PY
echo "$KEY updated to $VALUE"
