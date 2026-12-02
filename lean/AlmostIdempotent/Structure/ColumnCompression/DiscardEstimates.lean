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

end AlmostIdempotent.N2.ColumnCompression
