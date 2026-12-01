/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.HermMat
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# The model finite-dimensional JB-algebras

A `ModelSpec` lists the simple summands of a finite-dimensional JB-algebra: spin factors `S_m`,
hermitian matrices `H_r(ℝ)`, `H_r(ℂ)`, `H_r(ℍ)`, and copies of the Albert algebra `H₃(𝕆)`.
`JBModel s` is their supremum direct sum (`dictionary.tex`, "Finite-dimensional JB-algebras";
HOS §2.9). Scalar summands `ℝ` are `H_1(ℝ)`.

`JBModel s` is a reducible abbreviation for an iterated product of `Pi` types, so its
additive, module, multiplicative, unit and norm structures are *Mathlib's* product and `Pi`
instances (componentwise operations, sup norm); this file adds no instance on it.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent

/-- The list of simple summands of a model finite-dimensional JB-algebra. -/
structure ModelSpec where
  /-- Dimensions `m` of the spin-factor summands `S_m`. -/
  spin : List ℕ
  /-- Ranks of the summands `H_r(ℝ)`. -/
  real : List ℕ
  /-- Ranks of the summands `H_r(ℂ)`. -/
  complex : List ℕ
  /-- Ranks of the summands `H_r(ℍ)`. -/
  quaternion : List ℕ
  /-- The number of Albert summands `H₃(𝕆)`. -/
  albert : ℕ

/-- The model JB-algebra with summands `s`: a supremum direct sum. -/
abbrev JBModel (s : ModelSpec) : Type :=
  ((i : Fin s.spin.length) → SpinFactor (s.spin.get i)) ×
  ((i : Fin s.real.length) → HermMat ℝ (s.real.get i)) ×
  ((i : Fin s.complex.length) → HermMat ℂ (s.complex.get i)) ×
  ((i : Fin s.quaternion.length) → HermMat ℍ[ℝ] (s.quaternion.get i)) ×
  (Fin s.albert → Albert)

end AlmostIdempotent
