#!/usr/bin/env bash
# Tiny mutation check: every mutation below must make the test suite FAIL (pytest exit 1).
# Fails if a mutation survives, if a sed changes nothing (invalid mutation), if a mutant
# does not even run (exit != 1), or if the restored file is not byte-identical.
set -u
cd "$(dirname "$0")/.."
PY="${PYTHON:-python3}"
TARGET=src/vibe_template/stats.py
MUTATIONS=(
  's/if not math\.isfinite(v):/if False:/'                    # drop the NaN/Inf check
  's/pos = q \* (len(data) - 1)/pos = q * len(data)/'         # off-by-one in the index
  's/q > 1\.0/q >= 1.0/'                                      # flip a boundary comparison
  's/data\.sort()/pass/'                                      # forget to sort
)
# Refuse to start on a modified target: after a SIGKILL (no trap runs) the last mutant stays in
# place, and a rerun would back it up as the "original" and restore the mutant at the end.
if ! git diff --quiet -- "$TARGET"; then
  echo "REFUSE: $TARGET differs from git (leftover mutant?). Inspect: git diff -- $TARGET"; exit 2
fi
backup="$(mktemp)"
cp "$TARGET" "$backup"
trap 'cp "$backup" "$TARGET"; rm -f "$backup"' EXIT
# Fresh bytecode cache so a mutant can never reuse stale .pyc of another version.
export PYTHONDONTWRITEBYTECODE=1 PYTHONPYCACHEPREFIX="$(mktemp -d)"
fail=0
for m in "${MUTATIONS[@]}"; do
  sed -e "$m" "$backup" > "$TARGET"
  if cmp -s "$backup" "$TARGET"; then
    echo "INVALID (sed changed nothing): $m"; fail=1
  else
    "$PY" -m pytest -q -x -p no:cacheprovider >/dev/null 2>&1; rc=$?
    if [ "$rc" -eq 1 ]; then echo "killed:   $m"
    elif [ "$rc" -eq 0 ]; then echo "SURVIVED: $m"; fail=1
    else echo "INVALID (pytest exit $rc, mutant did not run): $m"; fail=1
    fi
  fi
  cp "$backup" "$TARGET"
  cmp -s "$backup" "$TARGET" || { echo "RESTORE FAILED: $TARGET"; exit 2; }
done
[ "$fail" -eq 0 ] && echo "mutate: all ${#MUTATIONS[@]} mutations killed"
exit "$fail"
