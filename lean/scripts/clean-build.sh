#!/usr/bin/env bash
# End-game check: a CLEAN build of the project's own files (Mathlib cache untouched), then check.sh.
#
#   scripts/clean-build.sh fresh   # move .lake/build aside (never deleted), reset the timer
#   scripts/clean-build.sh         # (re)run the build; resumable, so it can be called again after
#                                  # a tool timeout; each segment's wall-clock time is recorded
#   scripts/clean-build.sh report  # total build wall-clock time, then run check.sh
#
# Run from lean/ in the foreground. Uses the orchestrator's reserved slot (AIPM_ORCH=1).
set -uo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.elan/bin:$PATH"
times=.lake/clean-build.times
case "${1:-run}" in
  fresh)
    if [ -d .lake/build ]; then mv .lake/build ".lake/build.bak-$(date +%Y%m%d-%H%M%S)"; fi
    : > "$times"
    echo "moved .lake/build aside; timer reset" ;;
  run)
    start=$(date +%s)
    # a segment stops after SEG seconds (default 570) so it fits a 10-minute tool call; rerun to resume
    AIPM_ORCH=1 LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-10}" timeout "${SEG:-570}" scripts/lake.sh build 2>&1 | tail -3
    status=${PIPESTATUS[0]}
    echo $(( $(date +%s) - start )) >> "$times"
    echo "segment $(tail -1 "$times") s; exit $status" ;;
  report)
    total=$(paste -sd+ "$times" | bc)
    echo "clean build: $(wc -l < "$times") segment(s), total wall-clock ${total} s ($((total / 60)) min)"
    scripts/check.sh 2>&1 | tail -12 ;;
esac
