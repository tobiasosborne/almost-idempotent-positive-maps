/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Frame
public import Mathlib.Data.Matrix.Basis
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module
import Mathlib.Tactic.FinCases

/-!
# Products in Albert edge coordinates

## Implementation notes

Single-entry matrix multiplication requires only distributivity. In particular,
the edge composition rule keeps the octonion multiplication in its original order.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- The single-entry matrix of a frame member. -/
theorem albertAtom_val (i : Fin 3) : (albertAtom i).val = Matrix.single i i 1 := by
  apply Matrix.ext
  intro j k
  change Matrix.diagonal (fun l ↦ ((Pi.single i 1 : Diag 3) l) • (1 : Octonion)) j k = _
  by_cases h : j = k <;> by_cases hj : i = j <;> simp_all [Matrix.diagonal,
    Pi.single_apply, eq_comm]

/-- The embedding of the oriented octonion edge, including its transposed conjugate. -/
def albertEdge (i j : Fin 3) (c : Octonion) : Albert :=
  ⟨Matrix.single i j c + Matrix.single j i (star c), by
    simp [Matrix.IsHermitian, Matrix.conjTranspose_add, add_comm]⟩

/-- The oriented edge embedding is real linear. -/
def albertEdgeMap (i j : Fin 3) : Octonion →ₗ[ℝ] Albert where
  toFun := albertEdge i j
  map_add' x y := by
    apply HermMat.ext
    simp [albertEdge, Matrix.single_add, add_add_add_comm]
  map_smul' t x := by
    apply HermMat.ext
    simp [albertEdge, smul_add, Matrix.smul_single]

/-- Evaluation of one matrix entry is real linear. -/
def albertEntry (i j : Fin 3) : Albert →ₗ[ℝ] Octonion where
  toFun x := x.val i j
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The square on one edge is a scalar multiple of the pair diagonal. -/
theorem albertEdge_sq (i j : Fin 3) (hij : i ≠ j) (c : Octonion) :
    albertEdge i j c * albertEdge i j c = c.normSq • (albertAtom i + albertAtom j) := by
  have hc : star c * c = c.normSq • 1 := by
    simpa [Octonion.normSq] using Octonion.self_mul_star (star c)
  have square : (albertEdge i j c).val * (albertEdge i j c).val =
      c.normSq • ((albertAtom i).val + (albertAtom j).val) := by
    simp [albertEdge, albertAtom_val, add_mul, mul_add, hij, hij.symm, hc, Octonion.self_mul_star,
      smul_add, add_comm]
  apply HermMat.ext
  rw [HermMat.mul_val, square, HermMat.smul_val, HermMat.add_val]
  module

/-- The Euclidean pairing in the two quaternion coordinates of an octonion. -/
noncomputable def octPair (c d : Octonion) : ℝ :=
  (c.fst * star d.fst).re + (c.snd * star d.snd).re

/-- Polarization of the edge square expresses a same-edge product by the octonion pairing. -/
theorem albertEdge_mul_same (i j : Fin 3) (hij : i ≠ j) (c d : Octonion) :
    albertEdge i j c * albertEdge i j d = octPair c d • (albertAtom i + albertAtom j) := by
  let u := albertEdge i j c
  let v := albertEdge i j d
  let s := albertAtom i + albertAtom j
  have hn : (c + d).normSq = c.normSq + d.normSq + 2 * octPair c d := by
    simp only [Octonion.normSq, Octonion.add_fst, Octonion.add_snd, Quaternion.normSq_add, octPair]
    ring
  have add : albertEdge i j (c + d) = u + v := (albertEdgeMap i j).map_add _ _
  have hu : u * u = c.normSq • s := albertEdge_sq i j hij c
  have hv : v * v = d.normSq • s := albertEdge_sq i j hij d
  have h := albertEdge_sq i j hij (c + d)
  rw [add, add_mul, mul_add, mul_add, hu, hv, mul_comm v u, hn] at h
  change u * v = octPair c d • s
  change (c.normSq • s + u * v) + (u * v + d.normSq • s) = _ • s at h
  linear_combination (norm := module) (2⁻¹ : ℝ) • h

/-- A diagonal multiplier is scalar on each edge. -/
theorem albertDiag_mul_edge (v : Diag 3) (i j : Fin 3) (c : Octonion) :
    albertDiag v * albertEdge i j c = ((v i + v j) / 2) • albertEdge i j c := by
  apply HermMat.ext
  apply Matrix.ext
  intro k l
  rw [albertDiag_mul_val, HermMat.smul_val, Matrix.smul_apply]
  simp only [albertEdge, Matrix.add_apply, Matrix.single_apply, smul_add]
  by_cases h : i = k ∧ j = l
  · rcases h with ⟨rfl, rfl⟩
    rfl
  by_cases h' : j = k ∧ i = l
  · rw [show v k + v l = v i + v j by rw [← h'.1, ← h'.2, add_comm]]
  · simp [h, h']

/-- The product on two incident edges records octonion multiplication. -/
theorem albertEdge_pair (i j k : Fin 3) (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (a b : Octonion) :
    albertEdge i j a * albertEdge j k b = (2⁻¹ : ℝ) • albertEdge i k (a * b) := by
  apply HermMat.ext
  simp [albertEdge, mul_add, add_mul, hij, hjk, hik, hij.symm, hjk.symm, hik.symm]

/-- The diagonal and the three oriented edges give all entries of a Hermitian matrix. -/
theorem albertDecompose (x : Albert) :
    x = albertDiag (albertEntries x) +
      albertEdge 0 1 (x.val 0 1) + albertEdge 1 2 (x.val 1 2) + albertEdge 0 2 (x.val 0 2) := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  fin_cases i <;> fin_cases j <;>
    norm_num [albertDiag, albertEdge, Matrix.diagonal, Matrix.single_apply, x.isHermitian.apply]
  all_goals exact oct_eq_real_of_selfAdjoint (x.isHermitian.apply _ _)

/-- The indicated upper entry recovers the edge parameter. -/
theorem albertEdge_entry (i j : Fin 3) (hij : i ≠ j) (c : Octonion) :
    (albertEdge i j c).val i j = c := by simp [albertEdge, hij]

/-- The transposed coordinate of an oriented edge is the conjugate of its parameter. -/
theorem albertEdge_entry_rev (i j : Fin 3) (hne : i ≠ j) (c : Octonion) :
    (albertEdge i j c).val j i = star c := by simp [albertEdge, hne]

/-- The diagonal and three oriented edges determine a real-linear map on the Albert algebra. -/
theorem albertEdge_ext (f g : Albert ≃ₗ[ℝ] Albert)
    (hd : ∀ v, f (albertDiag v) = g (albertDiag v))
    (h₁ : ∀ c, f (albertEdge 0 1 c) = g (albertEdge 0 1 c))
    (h₂ : ∀ c, f (albertEdge 1 2 c) = g (albertEdge 1 2 c))
    (h₃ : ∀ c, f (albertEdge 0 2 c) = g (albertEdge 0 2 c)) : f = g := by
  ext x : 1
  rw [albertDecompose x]
  simp only [map_add, hd, h₁, h₂, h₃]

/-- A frame-fixing automorphism preserves each joint edge space. -/
theorem albertAut_edge (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) (i j : Fin 3) (hij : i ≠ j) (c : Octonion) :
    let z := g (albertEdge i j c)
    z = albertEdge i j (z.val i j) := by
  let z := g (albertEdge i j c)
  have weight (v : Diag 3) (k l : Fin 3) :
      ((v i + v j) / 2) • z.val k l = ((v k + v l) / 2) • z.val k l := by
    have hh := hg (albertDiag v) (albertEdge i j c)
    rw [albertDiag_mul_edge, map_smul, hfix] at hh
    exact (congrArg (fun x : Albert ↦ x.val k l) hh).trans (albertDiag_mul_val v z k l)
  have hz (k l : Fin 3) (hne : ¬ (k = i ∧ l = j)) (hne' : ¬ (k = j ∧ l = i)) :
      z.val k l = 0 := by
    let n : Fin 3 → ℕ := ![0, 1, 3]
    have sep : ∀ a b d e : Fin 3, ¬ (d = a ∧ e = b) → ¬ (d = b ∧ e = a) →
        n a + n b ≠ n d + n e := by decide
    let v : Diag 3 := fun a ↦ n a
    have ne : (v i + v j) / 2 - (v k + v l) / 2 ≠ 0 := by
      intro he
      apply sep i j k l hne hne'
      exact_mod_cast (show (n i : ℝ) + n j = n k + n l by change v i + v j = v k + v l; linarith)
    have h : ((v i + v j) / 2 - (v k + v l) / 2) • z.val k l = 0 := by
      rw [sub_smul, weight, sub_self]
    exact (smul_eq_zero.mp h).resolve_left ne
  apply HermMat.ext
  apply Matrix.ext
  intro k l
  change z.val k l = _
  by_cases h : k = i ∧ l = j
  · rcases h with ⟨rfl, rfl⟩
    exact (albertEdge_entry _ _ hij _).symm
  by_cases h' : k = j ∧ l = i
  · rcases h' with ⟨rfl, rfl⟩
    change z.val k l = (albertEdge l k (z.val l k)).val k l
    exact (z.isHermitian.apply k l).symm.trans (albertEdge_entry_rev l k hij _).symm
  · rw [hz k l h h']
    have hn : ¬ (i = k ∧ j = l) := fun he ↦ h ⟨he.1.symm, he.2.symm⟩
    have hn' : ¬ (j = k ∧ i = l) := fun he ↦ h' ⟨he.1.symm, he.2.symm⟩
    simp only [albertEdge, Matrix.add_apply, Matrix.single_apply, ite_eq_right hn,
      ite_eq_right hn', zero_add]

end AlmostIdempotent.N2
