/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.Sparse

/-!
# Integer checker for one saved row

Reduction expands proper subtrees recursively and keeps signed residuals at the root.
Costs for inner reductions and for the final division are computed over natural numbers.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ReplayChecker

open Sparse

/-- An unordered pair of basis indices, stored with the smaller one first. -/
abbrev Pair := ℕ × ℕ

/-- Canonicalize a pair so repeated residual coefficients can be collected. -/
def pair (i j : ℕ) : Pair := if i ≤ j then (i, j) else (j, i)

/-- The sparse exact product for each canonical pair. -/
abbrev Table := Pair → Sparse ℕ

/-- Costs already obtained for known pairs. -/
abbrev Costs := Pair → Option ℕ

/-- A row of a saved certificate, with its asserted pair and four input letters. -/
structure Row where
  /-- The two indices of the pair to prove, in increasing order. -/
  target : Pair
  /-- The first of the three letters to polarize. -/
  a : ℕ
  /-- The second letter. -/
  b : ℕ
  /-- The third letter. -/
  c : ℕ
  /-- The input vector at which to evaluate the commutator. -/
  v : ℕ

/-- A product tree in the four input letters. -/
inductive Tree where
  | leaf (index : ℕ)
  | node (left right : Tree)

/-- The exact expansion and the bounds on the raw value and its deviation. -/
structure Reduction where
  /-- Exact basis expansion. -/
  exact : Sparse ℕ
  /-- Bound on the norm of the raw value. -/
  rawNorm : ℕ
  /-- Bound on the deviation divided by the common scale. -/
  error : ℕ

/-- The basis expansion and the deferred residuals of a root expression. -/
structure Root where
  /-- Exact basis expansion. -/
  exact : Sparse ℕ
  /-- Signed residuals still retained at the root. -/
  residuals : Sparse Pair
  /-- Cost of replacing the proper subexpressions, divided by the common scale. -/
  error : ℕ

/-- Charge every residual in a combination, failing if any is unknown. -/
def charge (costs : Costs) : Sparse Pair → Option ℕ
  | [] => some 0
  | (key, c) :: xs => do
    let d ← costs key
    let tail ← charge costs xs
    pure (c.natAbs * d + tail)

/-- Join two reductions, retaining the formally expanded residuals at the root. -/
def join (table : Table) (left right : Reduction) : Root :=
  let residuals := collect (pairs pair left.exact right.exact)
  ⟨collect (subst table residuals), residuals,
    4 * (right.rawNorm * left.error + 128 * cost (fun _ ↦ 1) left.exact * right.error)⟩

/-- Expand a proper subtree and charge all its residuals. -/
def reduce (table : Table) (costs : Costs) : Tree → Option Reduction
  | .leaf i => some ⟨[(i, 1)], 128, 0⟩
  | .node x y => do
    let X ← reduce table costs x
    let Y ← reduce table costs y
    let root := join table X Y
    let extra ← charge costs root.residuals
    pure ⟨root.exact, 4 * X.rawNorm * Y.rawNorm, root.error + extra⟩

/-- Expand a root with given children, leaving its residuals uncharged. -/
def reduceRoot (table : Table) (costs : Costs) (x y : Tree) : Option Root := do
  let X ← reduce table costs x
  let Y ← reduce table costs y
  pure (join table X Y)

/-- Two root trees from one cyclic summand in the polarized identity. -/
def cyclicRoots (table : Table) (costs : Costs) (a b c v : ℕ) : Option Root := do
  let bc := Tree.node (.leaf b) (.leaf c)
  let pos ← reduceRoot table costs (.leaf a) (.node bc (.leaf v))
  let neg ← reduceRoot table costs bc (.node (.leaf a) (.leaf v))
  pure ⟨pos.exact ++ scale (-1) neg.exact, pos.residuals ++ scale (-1) neg.residuals,
    pos.error + neg.error⟩

/-- Collect the exact output and residuals from all six root expressions. -/
def relation (table : Table) (costs : Costs) (r : Row) : Option Root := do
  let X ← cyclicRoots table costs r.a r.b r.c r.v
  let Y ← cyclicRoots table costs r.b r.c r.a r.v
  let Z ← cyclicRoots table costs r.c r.a r.b r.v
  pure ⟨collect (X.exact ++ Y.exact ++ Z.exact),
    collect (X.residuals ++ Y.residuals ++ Z.residuals), X.error + Y.error + Z.error⟩

/-- The sum of the coefficients at a specified pair. -/
def coeff (target : Pair) : Sparse Pair → ℤ
  | [] => 0
  | (key, c) :: xs => (if key = target then c else 0) + coeff target xs

/-- Check the exact cancellation, charge the surviving known residuals and round up. -/
def check (table : Table) (costs : Costs) (r : Row) : Option ℕ := do
  if (costs r.target).isSome then none else
    let R ← relation table costs r
    let c := (coeff r.target R.residuals).natAbs
    if R.exact = [] ∧ 0 < c then
      let extra ← charge costs (R.residuals.filter fun term ↦ term.1 != r.target)
      let error := 108 * 128 ^ 4 + R.error + extra
      pure ((error + c - 1) / c)
    else none

end AlmostIdempotent.N2.ReplayChecker
