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

end AlmostIdempotent.N2.ColumnCompression
