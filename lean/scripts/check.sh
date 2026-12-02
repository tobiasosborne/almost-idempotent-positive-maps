#!/usr/bin/env bash
# Pre-merge gate on this project's machine (shared Mathlib, resource slice; see ARCHITECTURE.md,
# section 1). Run from lean/ (any checkout). Fails (exit 1) on:
#   * a build failure;
#   * a forbidden construct (`axiom`, `native_decide`, `unsafe`, `implemented_by`, `@[extern`,
#     `sorry`/`admit` outside SORRY_ALLOWLIST, unjustified `set_option maxHeartbeats`);
#   * a main theorem missing from the `#print axioms` output, or depending on anything other than
#     `propext`, `Classical.choice`, `Quot.sound`.
# The checks themselves are in scripts/checks-lib.sh, shared with the portable scripts/verify.sh.
set -uo pipefail
cd "$(dirname "$0")/.."
. scripts/checks-lib.sh
fail=0
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

echo "== build"
AIPM_ORCH=1 scripts/lake.sh build > "$tmp/build" 2>&1; build_rc=$?
grep -E "^error|^✖" "$tmp/build"
if [ $build_rc -ne 0 ] || grep -qE "^error|build failed" "$tmp/build"; then echo "BUILD FAILED"; fail=1; fi

echo "== forbidden constructs"
scan_forbidden || fail=1

echo "== axioms of the main theorems"
AIPM_ORCH=1 scripts/lake.sh env lean scripts/PrintAxioms.lean > "$tmp/axioms" 2>&1 || fail=1
cat "$tmp/axioms"
if check_axioms "$tmp/axioms"; then echo "axioms: all 8 main theorems use only propext, Classical.choice, Quot.sound"
else fail=1; fi

[ $fail -eq 0 ] && echo "CHECK PASSED" || { echo "CHECK FAILED"; exit 1; }
