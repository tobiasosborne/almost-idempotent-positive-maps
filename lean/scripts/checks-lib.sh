# Shared checks for scripts/check.sh (local gate) and scripts/verify.sh (portable check).
# Source it from the lean/ directory; it defines functions only and changes no state.
# Needs only bash, grep, sed (no Lean, no systemd).

# The eight main theorems of AlmostIdempotent/Main.lean, as printed by scripts/PrintAxioms.lean.
MAIN_THEOREMS="AlmostIdempotent.n1 AlmostIdempotent.n2 AlmostIdempotent.n3
AlmostIdempotent.n3_lower_bound AlmostIdempotent.side_spin AlmostIdempotent.side_simplex
AlmostIdempotent.n3_lower_bound_abstract AlmostIdempotent.jbModel_laws"

# Lean's three standard axioms; a main theorem may depend on these (or a subset) and nothing else.
STANDARD_AXIOMS="propext Classical.choice Quot.sound"

# scan_forbidden: scan the project's Lean files. Prints one line per violation; returns 1 if any.
# Forbidden: `axiom`, `native_decide`, `unsafe`, `implemented_by`, `@[extern`; `sorry`/`admit`
# outside SORRY_ALLOWLIST; `set_option maxHeartbeats` without a `-- heartbeats:` comment on the
# line above.
scan_forbidden() {
  local fail=0 f body pat ln prev
  for f in $(find AlmostIdempotent AlmostIdempotent.lean -name '*.lean'); do
    body=$(sed -e 's/--.*$//' "$f")   # strip line comments before matching
    for pat in '^[[:space:]]*(private |protected )?axiom ' 'native_decide' '\bunsafe\b' \
               'implemented_by' '@\[extern'; do
      if echo "$body" | grep -nE "$pat" >/dev/null; then echo "FORBIDDEN ($pat): $f"; fail=1; fi
    done
    if echo "$body" | grep -nwE 'sorry|admit' >/dev/null; then
      if ! grep -qxF "$f" SORRY_ALLOWLIST; then echo "SORRY outside allowlist: $f"; fail=1; fi
    fi
    while IFS=: read -r ln _; do
      [ -n "$ln" ] || continue
      prev=$((ln-1))
      if ! sed -n "${prev}p" "$f" | grep -q -- "-- heartbeats:"; then
        echo "UNJUSTIFIED maxHeartbeats: $f:$ln"; fail=1
      fi
    done < <(grep -n "set_option maxHeartbeats" "$f")
  done
  for f in $(cat SORRY_ALLOWLIST); do [ -f "$f" ] || echo "stale allowlist entry: $f"; done
  return $fail
}

# check_axioms FILE: FILE holds the output of `lean scripts/PrintAxioms.lean`. Returns 0 only if
# every one of the eight main theorems is reported exactly once, as depending on a subset of
# the three standard axioms. Prints one line per problem.
check_axioms() {
  local out="$1" fail=0 thm lines n list ax
  for thm in $MAIN_THEOREMS; do
    lines=$(grep -F "'$thm' " "$out")
    n=$(printf '%s' "$lines" | grep -c .)
    if [ "$n" -ne 1 ]; then
      echo "AXIOMS: $thm reported $n times (expected once)"; fail=1; continue
    fi
    if printf '%s\n' "$lines" | grep -qxF "'$thm' does not depend on any axioms"; then continue; fi
    if ! printf '%s\n' "$lines" | grep -qE "^'$thm' depends on axioms: \[[^]]*\]\$"; then
      echo "AXIOMS: cannot read the axiom list of $thm: $lines"; fail=1; continue
    fi
    list=$(printf '%s\n' "$lines" | sed -E 's/^.*\[(.*)\]$/\1/; s/,/ /g')
    for ax in $list; do
      case " $STANDARD_AXIOMS " in
        *" $ax "*) ;;
        *) echo "AXIOMS: $thm depends on non-standard axiom $ax"; fail=1 ;;
      esac
    done
  done
  if grep -qE '(^|: )error' "$out"; then echo "AXIOMS: Lean reported an error"; fail=1; fi
  return $fail
}
