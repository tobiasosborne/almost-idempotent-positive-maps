#!/usr/bin/env bash
# The ONLY sanctioned way to run `lake` (and hence `lean`) in this project.
#
# * Every invocation runs inside the systemd user slice `aipm-lean.slice`
#   (CPUQuota=600%, MemoryHigh=14G, MemoryMax=15G): a hard kernel-enforced cap on the
#   TOTAL CPU and memory of all Lean processes of all workers together.
# * At most $AIPM_SLOTS (default 3) invocations run at once (flock job slots); the rest
#   queue. Each gets LEAN_NUM_THREADS=2, so 3 slots x 2 threads = the 6-core budget.
#
# Usage (from the lean/ directory of any checkout):  scripts/lake.sh build AlmostIdempotent.Foo
#                                                    scripts/lake.sh env lean Foo.lean
set -euo pipefail
export PATH="$HOME/.elan/bin:$PATH"
SLOTS="${AIPM_SLOTS:-5}"
SLOTDIR="$HOME/.cache/aipm-lean/slots"
mkdir -p "$SLOTDIR"

if ! systemctl --user is-active --quiet aipm-lean.slice 2>/dev/null; then
  systemctl --user start aipm-lean.slice 2>/dev/null || {
    echo "lake.sh: slice aipm-lean.slice missing; run scripts/setup-worktree.sh" >&2; exit 2; }
fi

# Low-priority work (AIPM_LOWPRI=1, e.g. the long-horizon topology track) may use only the last
# slot, and runs with a low CPU weight, so it never delays the critical path.
FIRST=1; WEIGHT=100
if [ "${AIPM_LOWPRI:-0}" = 1 ]; then FIRST="$SLOTS"; WEIGHT=10; fi
# The orchestrator's pre-merge checks (AIPM_ORCH=1) use one reserved extra slot, so merges are
# never queued behind workers. Total CPU/RAM stay capped by the slice.
if [ "${AIPM_ORCH:-0}" = 1 ]; then SLOTS=0; FIRST=0; fi

acquire() {
  local waited=0
  while true; do
    for i in $(seq "$FIRST" "$SLOTS"); do
      exec {fd}>"$SLOTDIR/slot$i"
      if flock -n "$fd"; then SLOT_FD=$fd; SLOT=$i; return 0; fi
      exec {fd}>&-
    done
    if [ "$waited" -eq 0 ]; then echo "lake.sh: all $SLOTS build slots busy, waiting..." >&2; fi
    waited=1; sleep 3
  done
}
acquire
# The slot lock fd is inherited by the scope; it is released when lake exits.
exec systemd-run --user --scope --quiet --slice=aipm-lean.slice -p CPUWeight="$WEIGHT" \
  --setenv=LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-2}" \
  env LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-2}" lake "$@"
