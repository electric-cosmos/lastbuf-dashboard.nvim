#!/bin/sh
# lastbuf-dashboard.nvim headless test suite.
# One command, exit 0 = all pass. Each test case runs in its own nvim
# process with isolated XDG state/data/cache dirs so nothing touches the
# user's nvim state.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(dirname "$here")

nvim=${NVIM:-/usr/local/bin/nvim}
if [ ! -x "$nvim" ]; then
  nvim=$(command -v nvim || true)
fi
if [ -z "$nvim" ]; then
  echo "nvim not found" >&2
  exit 1
fi

state=${LBD_TEST_STATE_DIR:-$HOME/.hermes/cache/scratch/nvim-dash/b1-tmp/suite}
rm -rf "$state"
mkdir -p "$state/state" "$state/data" "$state/cache"
export XDG_STATE_HOME="$state/state"
export XDG_DATA_HOME="$state/data"
export XDG_CACHE_HOME="$state/cache"
export LASTBUF_DASHBOARD_REPO="$repo"

pass=0
fail=0
failed=""
for t in "$here"/test_*.lua; do
  name=$(basename "$t" .lua)
  out=$("$nvim" --headless -u NONE -i NONE -n -l "$t" 2>&1)
  rc=$?
  if [ "$rc" -eq 0 ] && ! printf '%s\n' "$out" | grep -q '^FAIL'; then
    pass=$((pass + 1))
    printf 'PASS %s\n' "$name"
  else
    fail=$((fail + 1))
    failed="$failed $name"
    printf 'FAIL %s (rc=%d)\n%s\n' "$name" "$rc" "$out"
  fi
done

printf '\n%d passed, %d failed\n' "$pass" "$fail"
if [ "$fail" -ne 0 ]; then
  printf 'failed:%s\n' "$failed"
  exit 1
fi
exit 0
