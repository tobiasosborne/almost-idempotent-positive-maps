#!/usr/bin/env bash
# Portable check of the Lean formalisation, for anyone who has cloned the repository.
# Needs only a standard elan install (https://github.com/leanprover/elan), git, curl, bash.
# Usage, from the repository root:   lean/scripts/verify.sh
#
# It runs the plain recipe
#   lake exe cache get                       # download the pinned Mathlib and its build cache
#   lake build                               # build the whole project
#   lake env lean scripts/PrintAxioms.lean   # print the axioms of the eight main theorems
# then applies the same checks as the project's gate scripts/check.sh (scripts/checks-lib.sh):
# no forbidden construct in the sources, and every main theorem depends on at most
# propext, Classical.choice, Quot.sound. The last line of output says VERIFIED or NOT VERIFIED.
set -uo pipefail
cd "$(dirname "$0")/.."
[ -d "$HOME/.elan/bin" ] && export PATH="$HOME/.elan/bin:$PATH"
. scripts/checks-lib.sh
problems=()
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

if ! command -v lake >/dev/null; then
  echo "NOT VERIFIED: lake not found; install elan first (https://github.com/leanprover/elan)"; exit 1
fi

echo "== lake exe cache get"
if ! lake exe cache get; then
  echo "NOT VERIFIED: could not fetch Mathlib or its build cache (lake exe cache get failed)"; exit 1
fi

echo "== lake build"
lake build 2>&1 | tee "$tmp/build"
if [ "${PIPESTATUS[0]}" -ne 0 ] || grep -qE "^error|build failed" "$tmp/build"; then
  problems+=("the build failed")
fi

echo "== forbidden constructs"
scan_forbidden || problems+=("a forbidden construct is in the sources (see above)")

echo "== axioms of the main theorems"
lake env lean scripts/PrintAxioms.lean > "$tmp/axioms" 2>&1 || problems+=("printing the axioms failed")
cat "$tmp/axioms"
check_axioms "$tmp/axioms" || problems+=("the axiom test failed (see above)")

if [ ${#problems[@]} -eq 0 ]; then
  echo "VERIFIED: all 8 main theorems built and checked by Lean; each depends only on propext, Classical.choice, Quot.sound."
else
  msg=$(printf '%s; ' "${problems[@]}")
  echo "NOT VERIFIED: ${msg%; }."; exit 1
fi
