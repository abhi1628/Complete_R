#!/usr/bin/env bash
# Run every R script, every Python companion and every notebook in the repository.
# Usage (from the repository root): bash tools/run_all.sh [r|py|nb]
# Plots and rendered reports go to ./output/ (git-ignored).
set -u
cd "$(dirname "$0")/.."
what="${1:-all}"
pass=0; fail=0; failed=()

run() {   # run <label> <command...>
  local label="$1"; shift
  if "$@" > /tmp/run_all_last.log 2>&1 < /dev/null; then
    printf 'ok    %s\n' "$label"; pass=$((pass + 1))
  else
    printf 'FAIL  %s\n' "$label"; tail -n 15 /tmp/run_all_last.log | sed 's/^/      /'
    fail=$((fail + 1)); failed+=("$label")
  fi
}

if [[ "$what" == all || "$what" == r ]]; then
  for f in [0-9][0-9]_*/[0-9][0-9]_*.R; do run "$f" Rscript "$f"; done
fi
if [[ "$what" == all || "$what" == py ]]; then
  for f in [0-9][0-9]_*/[0-9][0-9]_*.py; do run "$f" python "$f"; done
fi
if [[ "$what" == all || "$what" == nb ]]; then
  run "notebooks (IRkernel)" python tools/run_notebooks.py
fi

echo
echo "passed: $pass  failed: $fail"
if (( fail > 0 )); then printf '  %s\n' "${failed[@]}"; exit 1; fi
