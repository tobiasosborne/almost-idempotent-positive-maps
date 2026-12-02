/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Albert.ConceptualCoordinates
public import AlmostIdempotent.Jordan.Models.Albert.ConceptualTrace

/-!
# Products in cyclic coordinates

## Implementation notes

The diagonal uses the polar form of the octonion norm. The off-diagonal uses
the conjugate of the product on the other two edges.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- Scalar product of two oriented edges. -/
noncomputable def edgePair (a b : Octonion) : ℝ := realPart (a * star b)

/-- The octonion unit has real part one. -/
private theorem re_one : realPart 1 = 1 := rfl

/-- Conjugation fixes the real part. -/
private theorem re_star (a : Octonion) : realPart (star a) = realPart a := by
  simp [realPart]

/-- Conjugation interchanges the arguments of the edge pairing. -/
private theorem pair_symm (a b : Octonion) : edgePair a b = edgePair b a := by
  simpa only [edgePair, star_mul, star_star] using re_star (b * star a)

/-- The pairing can conjugate either factor after taking the real part. -/
private theorem re_left_star (a b : Octonion) :
    realPart (star a * b) = edgePair a b :=
  (realPart_cycle _ _).trans (pair_symm b a)

/-- Pairing an edge with itself gives its squared norm. -/
theorem edgePair_self (a : Octonion) : edgePair a a = a.normSq := by
  rw [edgePair, Octonion.self_mul_star, map_smul]
  rw [re_one, smul_eq_mul, mul_one]

/-- An octonion and its conjugate sum to twice its real part. -/
private theorem conj_eq (a : Octonion) : star a = (2 * realPart a) • 1 - a := by
  apply Octonion.ext
  · change star a.fst = (2 * a.fst.re) • (1 : Quaternion ℝ) - a.fst
    ext <;> simp
    ring
  · change -a.snd = (2 * a.fst.re) • (0 : Quaternion ℝ) - a.snd
    simp

/-- Contraction of two consecutive conjugate factors, on the left. -/
theorem cancel_left (a b : Octonion) : a * (star a * b) = a.normSq • b := by
  calc a * (star a * b) = (a * star a) * b := by
         rw [conj_eq]
         simp [mul_sub, sub_mul, smul_mul_assoc, mul_smul_comm, Octonion.left_alternative]
       _ = _ := by rw [Octonion.self_mul_star, smul_mul_assoc, one_mul]

/-- Contraction of two consecutive conjugate factors, on the right. -/
theorem cancel_right (a b : Octonion) : (b * star a) * a = a.normSq • b := by
  calc (b * star a) * a = b * (star a * a) := by
         rw [conj_eq]
         simp [mul_sub, sub_mul, smul_mul_assoc, mul_smul_comm, Octonion.right_alternative]
       _ = _ := by rw [Octonion.star_mul_self, mul_smul_comm, mul_one]

/-- Diagonal projection in cyclic coordinates. -/
noncomputable def diagCoord (x : Albert) (i : Fin 3) : ℝ := (coordinates x).1 i

/-- Oriented edge projection in cyclic coordinates. -/
noncomputable def edgeCoord (x : Albert) (i : Fin 3) : Octonion := (coordinates x).2 i

/-- The diagonal projection of a coordinate tuple. -/
theorem diagCoord_of (d e i) : diagCoord (ofCoordinates d e) i = d i :=
  congrArg (fun v : (Fin 3 → ℝ) × (Fin 3 → Octonion) ↦ v.1 i)
    (coordinates.apply_symm_apply (d, e))

/-- The edge projection of a coordinate tuple. -/
theorem edgeCoord_of (d e i) : edgeCoord (ofCoordinates d e) i = e i :=
  congrArg (fun v : (Fin 3 → ℝ) × (Fin 3 → Octonion) ↦ v.2 i)
    (coordinates.apply_symm_apply (d, e))

/-- Coordinate formulas determine a Hermitian matrix uniquely. -/
theorem coord_ext {x y : Albert} (hd : ∀ i, diagCoord x i = diagCoord y i)
    (he : ∀ i, edgeCoord x i = edgeCoord y i) : x = y :=
  coordinates.injective (Prod.ext (funext hd) (funext he))

/-- Diagonal of the symmetrized product. -/
theorem diagCoord_mul (x y : Albert) (i : Fin 3) : diagCoord (x * y) i =
    diagCoord x i * diagCoord y i + edgePair (edgeCoord x i) (edgeCoord y i) +
      edgePair (edgeCoord x (i + 2)) (edgeCoord y (i + 2)) := by
  obtain ⟨⟨d, e⟩, rfl⟩ := coordinates.symm.surjective x
  obtain ⟨⟨f, g⟩, rfl⟩ := coordinates.symm.surjective y
  rw [show coordinates.symm (d, e) = ofCoordinates d e from rfl,
    show coordinates.symm (f, g) = ofCoordinates f g from rfl]
  change realPart ((ofCoordinates d e * ofCoordinates f g).val i i) = _
  simp only [diagCoord_of, edgeCoord_of, HermMat.mul_val, Matrix.smul_apply, Matrix.add_apply,
    Matrix.mul_apply, Fin.sum_univ_three, map_smul, map_add]
  have pair (a b : Octonion) : realPart (a * star b) = edgePair a b := rfl
  fin_cases i <;>
    simp [ofCoordinates, Fin.reduceAdd, mul_smul_comm, pair,
      re_left_star, pair_symm (g _), re_one, smul_eq_mul] <;> ring

/-- Off-diagonal entry of the symmetrized product. -/
theorem edgeCoord_mul (x y : Albert) (i : Fin 3) : edgeCoord (x * y) i =
    (2⁻¹ : ℝ) • ((diagCoord x i + diagCoord x (i + 1)) • edgeCoord y i +
      (diagCoord y i + diagCoord y (i + 1)) • edgeCoord x i +
      star (edgeCoord x (i + 1) * edgeCoord y (i + 2) +
        edgeCoord y (i + 1) * edgeCoord x (i + 2))) := by
  obtain ⟨⟨d, e⟩, rfl⟩ := coordinates.symm.surjective x
  obtain ⟨⟨f, g⟩, rfl⟩ := coordinates.symm.surjective y
  rw [show coordinates.symm (d, e) = ofCoordinates d e from rfl,
    show coordinates.symm (f, g) = ofCoordinates f g from rfl]
  simp only [edgeCoord_of, diagCoord_of]
  have entry (z : Albert) (j : Fin 3) : edgeCoord z j = z.val j (j + 1) := by
    fin_cases j <;> rfl
  rw [entry]
  fin_cases i <;>
    simp [ofCoordinates, Fin.reduceAdd, mul_smul_comm, add_smul] <;> module

end AlmostIdempotent.Albert
