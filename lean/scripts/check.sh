#!/usr/bin/env bash
# Pre-merge gate. Run from lean/ (any checkout). Fails (exit 1) on:
#   * a build failure;
#   * any of `axiom`, `native_decide`, `unsafe`, `implemented_by`, `extern`, `sorry`-free-file
#     violations: `sorry` is allowed ONLY in files listed in SORRY_ALLOWLIST;
#   * set_option maxHeartbeats without a `-- heartbeats:` justification comment on the line above.
# Prints `#print axioms` for each main theorem.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
echo "== build"
if ! AIPM_ORCH=1 scripts/lake.sh build 2>&1 | tee /tmp/aipm-check-build.$$ | grep -E "^error|^✖" ; then :; fi
if grep -qE "^error|build failed" /tmp/aipm-check-build.$$; then echo "BUILD FAILED"; fail=1; fi
rm -f /tmp/aipm-check-build.$$

echo "== forbidden constructs"
files=$(find AlmostIdempotent AlmostIdempotent.lean -name '*.lean')
# strip line comments before matching
for f in $files; do
  body=$(sed -e 's/--.*$//' "$f")
  for pat in '^[[:space:]]*(private |protected )?axiom ' 'native_decide' '\bunsafe\b' 'implemented_by' '@\[extern'; do
    if echo "$body" | grep -nE "$pat" >/dev/null; then echo "FORBIDDEN ($pat): $f"; fail=1; fi
  done
  if echo "$body" | grep -nwE 'sorry|admit' >/dev/null; then
    if ! grep -qxF "$f" SORRY_ALLOWLIST; then echo "SORRY outside allowlist: $f"; fail=1; fi
  fi
  if grep -n "set_option maxHeartbeats" "$f" | grep -v "^1:" >/dev/null; then
    while IFS=: read -r ln _; do
      prev=$((ln-1)); if ! sed -n "${prev}p" "$f" | grep -q -- "-- heartbeats:"; then
        echo "UNJUSTIFIED maxHeartbeats: $f:$ln"; fail=1; fi
    done < <(grep -n "set_option maxHeartbeats" "$f")
  fi
done
for f in $(cat SORRY_ALLOWLIST); do [ -f "$f" ] || { echo "stale allowlist entry: $f"; }; done

echo "== axioms of the main theorems"
AIPM_ORCH=1 scripts/lake.sh env lean scripts/PrintAxioms.lean 2>&1
[ $fail -eq 0 ] && echo "CHECK PASSED" || { echo "CHECK FAILED"; exit 1; }
