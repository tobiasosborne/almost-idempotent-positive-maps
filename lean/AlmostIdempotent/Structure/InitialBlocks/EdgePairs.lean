/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.AmbientEdges
import Mathlib.Tactic.Module

/-!
# Bilinear error on two pure Hermitian edges

## Implementation notes

On one edge polarize the square defect. Distinct edges use the three ordered products
from the corrected chart, followed by symmetry and homogeneity.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleFrame

open ApproxHurwitz TriangleMatrix

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable {I : Fin 3 ↪ Fin r} {n : ℕ} (T : TriangleFrame d I n)
variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] (F : TriangleCoefficients T.P K)

/-- Bilinear defect of the ambient triangle map before projecting to the corner. -/
noncomputable def defect : HermMat K 3 →ₗ[ℝ] HermMat K 3 →ₗ[ℝ] A :=
  m.compl₁₂ (T.ambientMap F) (T.ambientMap F) - (LinearMap.mul ℝ (HermMat K 3)).compr₂
    (T.ambientMap F)

/-- Euclidean coefficient embedded in its source matrix edge. -/
noncomputable def pureEdge (s : Fin 3) : V n →ₗ[ℝ] HermMat K 3 :=
  (edge K (row s) (col s)).comp F.coord.toLinearMap

/-- Symmetry of the bilinear defect. -/
theorem defect_comm (x y : HermMat K 3) : T.defect F x y = T.defect F y x := by
  change m _ _ - T.ambientMap F (x * y) = m _ _ - T.ambientMap F (y * x)
  rw [d.algebra.comm, (HermMat.unitalJBLaws (𝕜 := K) (n := 3)).mul_comm x y]

/-- On one edge, polarizing the square error controls both input directions. -/
private theorem repeated_edge (hm : d.Maximal) (s : Fin 3) (a b : V n)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
    ‖T.defect F (T.pureEdge F s a) (T.pureEdge F s b)‖ ≤ 10 * triangle h := by
  let E := (T.defect F).compl₁₂ (T.pureEdge F s) (T.pureEdge F s)
  have hc (x y : V n) : E x y = E y x := T.defect_comm F _ _
  have sqb (x : V n) : ‖E x x‖ ≤ triangle h * ‖x‖ ^ 2 := by
    obtain ⟨_, hd, he⟩ := T.ambient_values F
    change ‖m (T.ambientMap F (edge K _ _ (F.coord x))) (T.ambientMap F (edge K _ _ (F.coord x))) -
      T.ambientMap F (edge K _ _ (F.coord x) * edge K _ _ (F.coord x))‖ ≤ _
    rw [he, edge_square F (row_ne_col s), map_smul, map_add, hd, hd]
    exact T.square_bound hm s x
  have polar : E (a + b) (a + b) - E (a - b) (a - b) = (4 : ℝ) • E a b := by
    simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hc b a]
    module
  have H := norm_sub_le (E (a + b) (a + b)) (E (a - b) (a - b))
  rw [polar, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 4)] at H
  have ht : 0 ≤ triangle h :=
    mul_nonneg (by norm_num [polarFactor]) (tensorSmall d.nonneg d.small).1
  have hn := parallelogram_law_with_norm_mul ℝ a b
  rw [ha, hb] at hn
  change ‖E a b‖ ≤ _
  nlinarith only [H, sqb (a + b), sqb (a - b),
    congrArg (triangle h * ·) hn, ht]

/-- Different upper entries in increasing edge order give the three Hermitian products. -/
private theorem ordered_edges (hm : d.Maximal) (s t : Fin 3) (hst : s < t) (a b : V n)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
    ‖T.defect F (T.pureEdge F s a) (T.pureEdge F t b)‖ ≤ 10 * triangle h := by
  obtain ⟨h₁, h₂, h₃⟩ := T.incident_table F hm a b ha hb
  obtain ⟨_, _, he⟩ := T.ambient_values F
  have first := edge_path (i := 0) (j := 1) (k := 2) (by decide) (by decide) (by decide)
    (F.coord a) (F.coord b)
  have second := edge_path (i := 1) (j := 0) (k := 2) (by decide) (by decide) (by decide)
    (star (F.coord a)) (F.coord b)
  rw [edge_swap] at second
  have third := edge_path (i := 0) (j := 2) (k := 1) (by decide) (by decide) (by decide)
    (F.coord b) (star (F.coord a))
  rw [edge_swap, (HermMat.unitalJBLaws (𝕜 := K) (n := 3)).mul_comm] at third
  have val (j : Fin 3) (x : K) :
      T.ambientMap F (edge K (row j) (col j) x) = T.image j (F.coord.symm x) := by
    simpa using he j (F.coord.symm x)
  change ‖m (T.ambientMap F (edge K _ _ (F.coord a))) (T.ambientMap F (edge K _ _ (F.coord b))) -
    T.ambientMap F (edge K _ _ (F.coord a) * edge K _ _ (F.coord b))‖ ≤ _
  rw [he, he]
  fin_cases s <;> fin_cases t <;> try (exfalso; exact (by decide : ¬ _) hst)
  · erw [first, map_smul, ← F.mul, he 2]
    exact h₁
  · erw [second, map_smul, val 1]
    exact h₂
  · erw [third, map_smul, val 0]
    exact h₃

/-- Uniform error on two edge inputs of arbitrary length. -/
theorem edge_pair (hm : d.Maximal) (s t : Fin 3) (a b : V n) :
    ‖T.defect F (T.pureEdge F s a) (T.pureEdge F t b)‖ ≤ 10 * triangle h * ‖a‖ * ‖b‖ := by
  let E := (T.defect F).compl₁₂ (T.pureEdge F s) (T.pureEdge F t)
  have unit (x y : V n) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) : ‖E x y‖ ≤ 10 * triangle h := by
    rcases lt_trichotomy s t with hst | rfl | hts
    · exact T.ordered_edges F hm s t hst x y hx hy
    · exact T.repeated_edge F hm s x y hx hy
    · change ‖T.defect F _ _‖ ≤ _
      rw [T.defect_comm]
      exact T.ordered_edges F hm t s hts y x hy hx
  change ‖E a b‖ ≤ _
  by_cases ha : a = 0
  · simp [ha]
  by_cases hb : b = 0
  · simp [hb]
  have H := unit _ _ (NormedSpace.norm_normalize ha) (NormedSpace.norm_normalize hb)
  calc
    ‖E a b‖ = ‖E (‖a‖ • NormedSpace.normalize a) (‖b‖ • NormedSpace.normalize b)‖ := by simp
    _ = ‖a‖ * ‖b‖ * ‖E (NormedSpace.normalize a) (NormedSpace.normalize b)‖ := by
      simp only [map_smul, LinearMap.smul_apply, norm_smul, norm_norm]
      ring
    _ ≤ _ := (mul_le_mul_of_nonneg_left H (by positivity)).trans_eq (by ring)

end AlmostIdempotent.N2.TriangleFrame
