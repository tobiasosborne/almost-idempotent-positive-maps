/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import AlmostIdempotent.ForMathlib.Analysis.Normed.Module.FiniteMean

/-!
# Bilinear defect under finite averaging

## Implementation notes

The covariance term costs the product of the centered displacements. Each
orbit map is close to the global mean, regardless of the number of cells.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Fintype (realMean realMean_const realMean_sub norm_realMean_le map_realMean)

open scoped BigOperators

variable {ι : Type*} [Fintype ι]
variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The product of means differs from the mean target by at most the pointwise
product defect plus the covariance estimate. -/
theorem mean_product_bound [Nonempty ι] (m : Product A) (hm : ∀ a b, ‖m a b‖ ≤ 2 * ‖a‖ * ‖b‖)
    (x y z : ι → A) {g d : ℝ} (hd : 0 ≤ d)
    (hx : ∀ i, ‖x i - realMean x‖ ≤ d) (hy : ∀ i, ‖y i - realMean y‖ ≤ d)
    (hz : ∀ i, ‖m (x i) (y i) - z i‖ ≤ g) :
    ‖m (realMean x) (realMean y) - realMean z‖ ≤ g + 2 * d ^ 2 := by
  let a := realMean x
  let b := realMean y
  have cov : realMean (fun i ↦ m (x i - a) (y i - b)) =
      realMean (fun i ↦ m (x i) (y i)) - m a b := by
    simp only [map_sub, LinearMap.sub_apply, realMean_sub, realMean_const]
    have hflip : realMean (fun i ↦ m (x i) b) = m a b := (map_realMean (m.flip b) x).symm
    rw [← map_realMean (m a) y, hflip]
    change _ - m a b - (m a b - m a b) = _
    abel
  have hcov := norm_realMean_le (fun i ↦ m (x i - a) (y i - b)) (c := 2 * d ^ 2) fun i ↦ by
    apply (hm ..).trans
    calc
      _ ≤ 2 * d * d := by gcongr <;> first | exact hx _ | exact hy _
      _ = _ := by ring
  rw [cov, norm_sub_rev] at hcov
  have hg := norm_realMean_le _ hz
  rw [realMean_sub] at hg
  change ‖m a b - _‖ ≤ _
  linarith [norm_sub_le_norm_sub_add_norm_sub (m a b)
    (realMean (fun i ↦ m (x i) (y i))) (realMean z)]

end AlmostIdempotent.N2
