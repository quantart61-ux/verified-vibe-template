#!/usr/bin/env bash
# Full gate. Decides on exit codes only, never by grepping a summary line.
set -u
cd "$(dirname "$0")/.."
PY="${PYTHON:-python3}"
"$PY" -m pytest -q; t=$?
scripts/mutate.sh; m=$?
if [ "$t" -eq 0 ] && [ "$m" -eq 0 ]; then
  echo "=== ALL_CHECKS_PASSED ==="; exit 0
fi
echo "=== CHECKS_FAILED (pytest=$t mutate=$m) ==="; exit 1
