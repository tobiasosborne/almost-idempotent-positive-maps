/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.DiscardSupport
public import AlmostIdempotent.Structure.Links.Polarization

/-!
# Commutator estimates for the discarded old compression

## Implementation notes

Full polarization at the initial frame projection controls the commutator of a discarded
old multiplier with each supported old coefficient. At the two incident target atoms
the endpoint estimates bound its product with the link.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

open Links

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}

attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Full polarization for the three old images in the discarded multiplier estimate. -/
private theorem polar (d : Diagonal m e h r) (g x y : A)
    (hg : ‖g‖ ≤ 2) (hx : ‖x‖ ≤ 4) (hy : ‖y‖ ≤ 20) :
    let C := commutator m
    ‖C g (m x y) + C x (m g y) + C y (m g x)‖ ≤ 10 ^ 5 * grid h := by
  let C := commutator m
  let J := fun v ↦ C v (m v v)
  have he : C g (m x y) + C x (m g y) + C y (m g x) = (1 / 2 : ℝ) •
      (J (g + x + y) - J (g + x) - J (x + y) - J (g + y) + J g + J x + J y) := by
    simp only [J, map_add, LinearMap.add_apply, d.algebra.comm x g, d.algebra.comm y g,
      d.algebra.comm y x]
    module
  have hh := (gridBounds d).1
  have hnon := d.nonneg
  have bound (z : A) (hz : ‖z‖ ≤ 26) : ‖J z‖ ≤ 26 ^ 3 * grid h := by
    refine (jordanBound d z).trans ?_
    rw [mul_comm]
    gcongr
  change ‖C g _ + C x _ + C y _‖ ≤ _
  rw [he, norm_smul]
  have h₁ := bound (g + x + y) (by linarith [norm_add_le g x, norm_add_le (g+x) y])
  have h₂ := bound (g + x) (by linarith [norm_add_le g x])
  have h₃ := bound (x + y) (by linarith [norm_add_le x y])
  have h₄ := bound (g + y) (by linarith [norm_add_le g y])
  have h₅ := bound g (by linarith)
  have h₆ := bound x (by linarith)
  have h₇ := bound y (by linarith)
  grw [norm_add_le, norm_add_le, norm_add_le, norm_sub_le, norm_sub_le, norm_sub_le,
    h₁, h₂, h₃, h₄, h₅, h₆, h₇]
  norm_num
  linarith [(anchorBounds d).nonneg]

variable [∀ n, HermMat.StandardCase K n] (D : AdaptedColumn d K)

/-- The multiplier of a discarded old input almost commutes with each supported
coefficient of the raw column formula. -/
theorem discard_comm (g y z : HermMat K D.n) (hg : ‖g‖ ≤ 1) (hy : ‖y‖ ≤ 2)
    (hz : ‖z‖ ≤ 10) (gy : g * y = 0) (gz : g * z = z) (yz : y * z = 0) :
    ‖commutator m (D.old y) (D.old z)‖ ≤ 10 ^ 6 * grid h := by
  let C := commutator m
  let G := D.old g
  let Y := D.old y
  let Z := D.old z
  have nG : ‖G‖ ≤ 2 := (D.old_le g).trans (by linarith)
  have nY : ‖Y‖ ≤ 4 := (D.old_le y).trans (by linarith)
  have nZ : ‖Z‖ ≤ 20 := (D.old_le z).trans (by linarith)
  have hs := (anchorBounds d).nonneg
  have a : ‖m G Y‖ ≤ grid h * 1 * 2 := by
    have H := D.old_product g y
    rw [gy, map_zero, sub_zero] at H
    exact H.trans (by gcongr)
  have b : ‖m G Z - Z‖ ≤ grid h * 1 * 10 := by
    have H := D.old_product g z
    rw [gz] at H
    exact H.trans (by gcongr)
  have c : ‖m Y Z‖ ≤ grid h * 2 * 10 := by
    have H := D.old_product y z
    rw [yz, map_zero, sub_zero] at H
    exact H.trans (by gcongr)
  have he : C Y Z = (C G (m Y Z) + C Y (m G Z) + C Z (m G Y)) -
      (C G (m Y Z) + C Z (m G Y)) - C Y (m G Z - Z) := by rw [map_sub]; abel
  change ‖C Y Z‖ ≤ _
  rw [he]
  have H := polar d G Y Z nG nY nZ
  change ‖C G (m Y Z) + C Y (m G Z) + C Z (m G Y)‖ ≤ _ at H
  grw [norm_sub_le, norm_sub_le, H, norm_add_le,
    commBound d, commBound d, commBound d, nG, nZ, nY, a, b, c]
  linarith

/-- A discarded old matrix orthogonal to the first anchor almost annihilates the link. -/
theorem discard_link (y : HermMat K D.n) (hy : ‖y‖ ≤ 2)
    (hc : ‖diagonalEntry (K := K) D.a‖ ≤ 1) (hcy : diagonalEntry D.a * y = 0) :
    ‖m (D.old y) D.link‖ ≤ 10 ^ 6 * grid h := by
  let Y := D.old y
  let T := (D.link : A)
  let c := diagonalEntry (K := K) D.a
  let S : Finset (Fin r) := {D.i, D.j}
  let P := d.p S
  have H := anchorBounds d
  have hs := H.nonneg
  have hh := (gridBounds d).1
  have hij : D.i ≠ D.j := fun h ↦ D.newVertex (h ▸ D.oldVertex)
  have pe : P = d.p {D.i} + d.p {D.j} := pairSum d hij
  have nT : ‖T‖ = 1 := D.norm_link
  have nY : ‖Y‖ ≤ 4 := (D.old_le y).trans (by linarith)
  have h₁ := D.old_product c y
  change c * y = 0 at hcy
  rw [hcy, map_zero, sub_zero] at h₁
  have hpY : ‖m P Y‖ ≤ 3000 * grid h := by
    have hm : m P Y = m (d.p {D.i} - D.old c) Y + m (D.old c) Y + m Y (d.p {D.j}) := by
      simp [pe, map_sub, d.algebra.comm Y (d.p {D.j})]
    have hn : ‖d.p {D.i} - D.old c‖ ≤ 170 * grid h := by rw [norm_sub_rev]; exact D.anchor
    rw [hm]
    grw [norm_add_le, norm_add_le, d.mul_bound, hn, nY, h₁, D.old_new, hy, hc]
    linarith
  have hpT : ‖m P T - T‖ ≤ 2 * grid h := by
    obtain ⟨hi, hj, _⟩ := mixedAction d {D.i} {D.j} ∅ (by simpa) (by simp) (by simp) D.link
    rw [D.norm_link, mul_one] at hi hj
    have he : m P T - T = (m (d.p {D.i}) T - (1 / 2 : ℝ) • T) +
        (m (d.p {D.j}) T - (1 / 2 : ℝ) • T) := by
      simp only [pe, map_add, LinearMap.add_apply]
      module
    rw [he]
    exact (norm_add_le ..).trans (by linarith)
  have nP := (d.partial_bounds S).1
  have PP : ‖m P P - P‖ ≤ grid h := (d.residual_le S).trans (gridBounds d).2.1
  have hT := d.endpoint_commutator nP nT.le 1 (Or.inr rfl) Y
  rw [one_smul] at hT
  have hT' : ‖mulCommutator m P T Y‖ ≤ (28 * grid h + 8 * grid h + 32 * (2 * grid h)) * 4 := by
    exact hT.trans (by gcongr)
  have hscaled : ‖(1/4 : ℝ) • Y‖ ≤ 1 := by rw [norm_smul]; norm_num; linarith
  have hY := d.endpoint_commutator nP hscaled 0 (Or.inl rfl) T
  have heq : mulCommutator m P ((1/4 : ℝ) • Y) T = (1/4 : ℝ) • mulCommutator m P Y T := by
    simp [mulCommutator, smul_sub]
  rw [heq, zero_smul, sub_zero, map_smul, norm_smul, norm_smul, nT, mul_one] at hY
  norm_num at hY
  have hY' : ‖mulCommutator m P Y T‖ ≤ 10 ^ 5 * grid h := by linarith
  have he : m Y T = (mulCommutator m P T Y - mulCommutator m P Y T) +
      m T (m P Y) - m Y (m P T - T) := by
    simp only [mulCommutator, map_sub, d.algebra.comm T Y]
    abel
  change ‖m Y T‖ ≤ _
  rw [he]
  grw [norm_sub_le, norm_add_le, norm_sub_le, hT', hY', d.mul_bound T, d.mul_bound Y, hpY, hpT,
    nT, nY]
  linarith

include d in
/-- The discarded multiplier can be passed through a supported old letter in a raw
column word, with the commutator error acting on the remaining input. -/
private theorem pass_letter (y z w : A) (C : ℝ) (hc : ‖commutator m y z‖ ≤ C) :
    ‖m y (m z w)‖ ≤ C * ‖w‖ + 2 * ‖z‖ * ‖m y w‖ := by
  have he : m y (m z w) = commutator m y z w + m z (m y w) := (sub_add_cancel _ _).symm
  rw [he]
  refine (norm_add_le ..).trans (add_le_add ?_ (d.mul_bound ..))
  exact ((commutator m y z).le_opNorm w).trans (mul_le_mul_of_nonneg_right hc (norm_nonneg w))

/-- The raw column word has negligible ambient product with the discarded old input. -/
theorem discard_raw [Nontrivial K] (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (F : Frame K D.n l) (y : HermMat K D.n) (Z : HermMat K (D.n + 1)) (hy : ‖y‖ ≤ 2)
    (hZ : ‖Z‖ ≤ 1) (h₀ : principalBlockLinear Z = 0) (hyF : y.val * F.matrix = 0)
    (ha : F.Contains (Pi.single D.a 1)) (hb : F.Contains (Pi.single D.b 1))
    (hv : F.Contains (columnVector Z)) :
    ‖m (D.old y) (D.raw re Z)‖ ≤ 10 ^ 10 * grid h := by
  let v := columnVector Z
  let z := ∑ b ∈ Finset.univ.erase D.a, edgeEntry b D.a (v b)
  let a := edgeEntry D.b D.a (v D.a)
  let b := edgeEntry (K := K) D.a D.b 1
  let c := diagonalEntry (K := K) D.a
  let μ := re (Z.val (Fin.last D.n) (Fin.last D.n))
  let T := (D.link : A)
  let Y := D.old y
  let g := F.projection
  have hc : F.proj * c.val = c.val := by
    ext x j
    rw [show c.val = single D.a D.a 1 from diagonalEntry_val _]
    by_cases hj : j = D.a
    · subst j
      simp [(F.coordinate_iff D.a).mp ha, single_apply, eq_comm]
    · simp [mul_single_apply_of_ne _ _ _ _ _ hj, Ne.symm hj]
  have hcy := F.discard_old y hyF c hc
  have nC : ‖c‖ ≤ 1 := by
    have H := (HermMat.unitalJBLaws (𝕜 := K) (n := D.n)).norm_sq c
    rw [show c * c = c from diagonalEntry_sq D.a] at H
    nlinarith [sq_nonneg (‖c‖ - 1), norm_nonneg c]
  have hYT := discard_link D y hy nC ((mul_comm _ _).trans hcy)
  have hgY : g * y = 0 := (mul_comm _ _).trans (F.discard_old y hyF g F.proj_idempotent)
  have com (w : HermMat K D.n) (hw : ‖w‖ ≤ 10) (hf : F.proj * w.val = w.val) :
      ‖commutator m Y (D.old w)‖ ≤ 10 ^ 6 * grid h :=
    discard_comm D g y w F.norm_projection_le hy hw hgY (jordan_fixed _ _ hf)
      (F.discard_old y hyF w hf)
  obtain ⟨_, nz, na, nb, nμ⟩ := columnCoefficientNorms re hr D.a D.b D.distinct Z
  change ‖z‖ ≤ _ at nz
  change ‖a‖ ≤ _ at na
  change ‖b‖ ≤ _ at nb
  change |μ| ≤ _ at nμ
  have hz := com z (by linarith) (F.fix_column_coefficient ha hv)
  have hA := com a (by linarith) (F.fix_edge hb ha _)
  have hB := com b (by linarith) (F.fix_edge ha hb _)
  have hs := (anchorBounds d).nonneg
  have nT : ‖T‖ = 1 := D.norm_link
  have pass (w : HermMat K D.n) (hw : ‖w‖ ≤ 10)
      (hc : ‖commutator m Y (D.old w)‖ ≤ 10 ^ 6 * grid h) :
      ‖m Y (m (D.old w) T)‖ ≤ 10 ^ 8 * grid h := by
    grw [pass_letter (d := d) _ _ _ _ hc, D.old_le, hw, nT, hYT]
    linarith
  have hz' := pass z (by linarith) hz
  have ha' := pass a (by linarith) hA
  have hb' : ‖m Y (m (D.old b) (m (D.old a) T))‖ ≤ 10 ^ 9 * grid h := by
    grw [pass_letter (d := d) _ _ _ _ hB, d.mul_bound (D.old a), D.old_le, D.old_le,
      nT, nb, na, hZ, ha']
    linarith
  have H := D.old_new y
  change ‖m Y (d.p {D.j})‖ ≤ _ at H
  have ev : D.raw re Z = μ • d.p {D.j} + (2 : ℝ) • m (D.old z) T +
      (4 : ℝ) • m (D.old b) (m (D.old a) T) := by
    rw [AdaptedColumn.raw, rawColumnLinear_apply]
    change columnValue D.old (principalBlockLinear Z) _ _ _ _ _ _ _ = _
    simp only [columnValue, h₀, map_zero, zero_add]
    rfl
  change ‖m Y (D.raw re Z)‖ ≤ _
  rw [ev]
  simp only [map_add, map_smul]
  grw [norm_add_le, norm_add_le, norm_smul, norm_smul, norm_smul,
    Real.norm_eq_abs μ, H, nμ, hy, hZ, hz', hb']
  norm_num
  linarith

end AlmostIdempotent.N2.ColumnCompression
