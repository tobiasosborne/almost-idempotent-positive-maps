/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Albert.ConceptualLinearization
public import AlmostIdempotent.Jordan.Models.Albert.ConceptualProduct

/-!
# The cubic characteristic identity of the Albert algebra

## Implementation notes

The adjugate at a vertex is the complementary principal minor. On an edge it is
the conjugate of the opposite path minus the opposite diagonal entry times the
edge (McCrimmon, *A Taste of Jordan Algebras*, II.4.4). Contraction of adjacent
conjugate octonions makes the off-diagonal entries of the matrix times its adjugate
vanish. Cyclicity of the real triple product makes the three diagonal entries equal.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- Each vertex of the identity matrix has diagonal entry one. -/
private theorem diag_one (i : Fin 3) : diagCoord 1 i = 1 := by
  fin_cases i <;> rfl

/-- The identity matrix has zero on every edge. -/
private theorem edge_one (i : Fin 3) : edgeCoord 1 i = 0 := by
  fin_cases i <;> rfl

/-- The diagonal can be summed starting at any vertex. -/
private theorem trace_cyclic (x : Albert) (i : Fin 3) :
    cubicTrace x = diagCoord x i + diagCoord x (i + 1) + diagCoord x (i + 2) := by
  change (∑ j, diagCoord x j) = _
  rw [Fin.sum_univ_three]
  fin_cases i <;> simp [Fin.reduceAdd] <;> ring

/-- The second characteristic coefficient is the sum of the three principal minors. -/
private theorem second_cyclic (x : Albert) (i : Fin 3) :
    cubicSecond x = diagCoord x i * diagCoord x (i + 1) +
      diagCoord x (i + 1) * diagCoord x (i + 2) + diagCoord x (i + 2) * diagCoord x i -
      (edgeCoord x i).normSq - (edgeCoord x (i + 1)).normSq - (edgeCoord x (i + 2)).normSq := by
  rw [cubicSecond, trace_cyclic x i, trace_cyclic (x * x) i]
  simp only [diagCoord_mul, edgePair_self]
  fin_cases i <;> norm_num [Fin.reduceAdd] <;> ring

/-- The quadratic adjugate in the characteristic polynomial. -/
noncomputable def cubicAdjugate (x : Albert) : Albert :=
  x * x - cubicTrace x • x + cubicSecond x • 1

/-- The adjugate at a vertex is the complementary principal minor. -/
private theorem diag_sharp (x : Albert) (i : Fin 3) :
    diagCoord (cubicAdjugate x) i =
    diagCoord x (i + 1) * diagCoord x (i + 2) - (edgeCoord x (i + 1)).normSq := by
  have hd : diagCoord (cubicAdjugate x) i = diagCoord (x * x) i -
      cubicTrace x * diagCoord x i + cubicSecond x * diagCoord 1 i := by
    simp [cubicAdjugate, diagCoord]
  rw [hd, diagCoord_mul, diag_one, trace_cyclic x i, second_cyclic x i]
  simp only [edgePair_self]
  ring

/-- An adjugate edge is its complementary two-edge path minus the opposite diagonal term. -/
private theorem edge_sharp (x : Albert) (i : Fin 3) :
    edgeCoord (cubicAdjugate x) i = star (edgeCoord x (i + 1) * edgeCoord x (i + 2)) -
    diagCoord x (i + 2) • edgeCoord x i := by
  have he : edgeCoord (cubicAdjugate x) i = edgeCoord (x * x) i -
      cubicTrace x • edgeCoord x i + cubicSecond x • edgeCoord 1 i := by
    simp [cubicAdjugate, edgeCoord]
  rw [he, edgeCoord_mul, edge_one, trace_cyclic x i, star_add]
  simp only [smul_zero]
  module

/-- The edge pairing preserves differences in the second argument. -/
private theorem pair_sub (a b c : Octonion) :
    edgePair a (b - c) = edgePair a b - edgePair a c := by simp [edgePair, mul_sub]

/-- The edge pairing is homogeneous in the second argument. -/
private theorem pair_smul (t : ℝ) (a b : Octonion) :
    edgePair a (t • b) = t * edgePair a b := by simp [edgePair, mul_smul_comm]

/-- Cyclic permutations preserve the real part of an octonion triple product. -/
private theorem triple_cycle (a b c : Octonion) :
    realPart (b * (c * a)) = realPart (a * (b * c)) := by
  rw [← realPart_assoc, realPart_cycle]

/-- The cubic norm, or determinant, of a Hermitian octonion matrix. -/
noncomputable def cubicDeterminant (x : Albert) : ℝ :=
  diagCoord x 0 * diagCoord x 1 * diagCoord x 2 -
  diagCoord x 0 * (edgeCoord x 1).normSq -
  diagCoord x 1 * (edgeCoord x 2).normSq -
  diagCoord x 2 * (edgeCoord x 0).normSq +
  2 * realPart (edgeCoord x 0 * (edgeCoord x 1 * edgeCoord x 2))

/-- Each diagonal entry in the product with the adjugate is the cubic determinant. -/
private theorem diag_mul_sharp (x : Albert) (i : Fin 3) :
    diagCoord (x * cubicAdjugate x) i = cubicDeterminant x := by
  rw [diagCoord_mul, diag_sharp]
  simp only [edge_sharp, pair_sub, pair_smul, edgePair_self]
  simp only [edgePair, star_star]
  unfold cubicDeterminant
  have h₁ := triple_cycle (edgeCoord x 0) (edgeCoord x 1) (edgeCoord x 2)
  have h₂ := triple_cycle (edgeCoord x 1) (edgeCoord x 2) (edgeCoord x 0)
  fin_cases i <;> norm_num [Fin.reduceAdd] <;> linarith

/-- An edge in the product with the adjugate vanishes by conjugate-factor contraction. -/
private theorem edge_mul_sharp (x : Albert) (i : Fin 3) :
    edgeCoord (x * cubicAdjugate x) i = 0 := by
  rw [edgeCoord_mul]
  simp only [diag_sharp, edge_sharp]
  have contract (a b c : Octonion) (d f : ℝ) :
      star (b * (star (a * b) - f • c) + (star (c * a) - d • b) * c) =
      (b.normSq + c.normSq) • a - (d + f) • star (b * c) := by
    simp only [star_mul a b, star_mul c a, mul_sub, sub_mul, mul_smul_comm, smul_mul_assoc,
      cancel_left, cancel_right, star_add, star_sub, star_smul, star_trivial, star_star]
    module
  have h₁ : i + 1 + 1 = i + 2 := by decide +revert
  have h₂ : i + 1 + 2 = i := by decide +revert
  have h₃ : i + 2 + 1 = i := by decide +revert
  have h₄ : i + 2 + 2 = i + 1 := by decide +revert
  rw [h₁, h₂, h₃, h₄, contract]
  module

/-- Multiplying an Albert matrix by its adjugate gives its determinant times the identity. -/
theorem cubicAdjugate_identity (x : Albert) :
    x * cubicAdjugate x = cubicDeterminant x • 1 := by
  apply coord_ext <;> intro i
  · rw [diag_mul_sharp]
    change _ = (coordinates (cubicDeterminant x • 1)).1 i
    simp only [map_smul, Prod.smul_fst, Pi.smul_apply]
    change _ = cubicDeterminant x * diagCoord 1 i
    rw [diag_one, mul_one]
  · rw [edge_mul_sharp]
    change _ = (coordinates (cubicDeterminant x • 1)).2 i
    simp only [map_smul, Prod.smul_snd, Pi.smul_apply]
    change _ = cubicDeterminant x • edgeCoord 1 i
    rw [edge_one, smul_zero]

/-- The degree-three characteristic identity for a Hermitian octonion matrix. -/
theorem cubic_identity (x : Albert) : ∃ n : ℝ, cubicPolynomial x = n • 1 := by
  refine ⟨cubicDeterminant x, ?_⟩
  simpa only [cubicAdjugate, mul_add, mul_sub, mul_smul_comm, mul_one, cubicPolynomial] using
    cubicAdjugate_identity x

end AlmostIdempotent.Albert
