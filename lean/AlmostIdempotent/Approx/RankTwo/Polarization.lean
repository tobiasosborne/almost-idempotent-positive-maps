/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.RankTwo.Coordinates
import Mathlib.Tactic.Module

/-!
# Jordan polarization on the middle Peirce space

## Implementation notes

The commutator is evaluated at the single test vector `s = 2p - e`. This avoids an operator
norm and gives the odd and even estimates from the same pair of Jordan tests.
-/

@[expose] public section

namespace AlmostIdempotent.N2.RankTwo

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e p : A} {ε δ : ℝ}

/-- The multiplier commutator evaluated at the symmetry. -/
noncomputable def bracket (m : Product A) (s x y : A) := m x (m s y) - m y (m s x)

/-- A uniform commutator bound after evaluation at the symmetry. -/
theorem bracket_bound (H : PeirceInput m e p ε δ) (x y : A) :
    ‖bracket m (symm e p) x y‖ ≤ 2.1 * ‖x‖ * ‖y‖ := by
  obtain ⟨hm, _, hS⟩ := symm_bounds H
  refine (norm_sub_le ..).trans ?_
  calc
    _ ≤ 1.01 * ‖x‖ * (1.03 * ‖y‖) + 1.01 * ‖y‖ * (1.03 * ‖x‖) := by
      exact add_le_add ((hm ..).trans (by gcongr; apply hS))
        ((hm ..).trans (by gcongr; apply hS))
    _ ≤ _ := by nlinarith [mul_nonneg (norm_nonneg x) (norm_nonneg y)]

/-- The diagonal commutator is the Jordan defect. -/
theorem bracket_square (H : PeirceInput m e p ε δ) (x : A) :
    ‖bracket m (symm e p) x (m x x)‖ ≤ ε * ‖x‖ ^ 3 * ‖symm e p‖ := by
  convert H.algebra.jordan x (symm e p) using 1
  unfold bracket
  rw [H.algebra.comm (symm e p) (m x x), H.algebra.comm x (m (m x x) (symm e p))]

/-- Odd and even coefficients of the Jordan test at the symmetry in a unit direction. -/
theorem coefficients (H : PeirceInput m e p ε δ) {w : A} (hw : ‖w‖ = 1) :
    let s := symm e p
    let C := bracket m s
    ‖C w (m s s) + (2 : ℝ) • C s (m s w)‖ ≤ 11 * ε ∧
      ‖C s (m w w) + (2 : ℝ) • C w (m s w)‖ ≤ 11 * ε := by
  let s := symm e p
  let C := bracket m s
  let F := fun x ↦ C x (m x x)
  have hc := H.algebra.comm w s
  have odd : C w (m s s) + (2 : ℝ) • C s (m s w) =
      (1 / 2 : ℝ) • (F (s + w) - F (s - w)) - F w := by
    simp only [F, C, bracket, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hc]
    module
  have even : C s (m w w) + (2 : ℝ) • C w (m s w) =
      (1 / 2 : ℝ) • (F (s + w) + F (s - w)) - F s := by
    simp only [F, C, bracket, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hc]
    module
  have hs : ‖s‖ ≤ 1.01 := (symm_bounds H).2.1
  have hε := (defects H).1
  have test (x : A) (t : ℝ) (ht : ‖x‖ ≤ t) : ‖F x‖ ≤ ε * t ^ 3 * 1.01 := by
    have ht₀ := (norm_nonneg x).trans ht
    exact (bracket_square H x).trans (by gcongr)
  have hp := test (s + w) 2.01 (by linarith [norm_add_le s w])
  have hn := test (s - w) 2.01 (by linarith [norm_sub_le s w])
  constructor
  · rw [odd]
    refine (norm_sub_le ..).trans ?_
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    linarith [norm_sub_le (F (s + w)) (F (s - w)), test w 1 hw.le]
  · rw [even]
    refine (norm_sub_le ..).trans ?_
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    linarith [norm_add_le (F (s + w)) (F (s - w)), test s 1.01 hs]

variable [FiniteDimensional ℝ A]

/-- The middle range is invariant under the symmetry multiplier. -/
theorem middle_mem (H : PeirceInput m e p ε δ) {w : A}
    (hw : w ∈ (halfCluster (m p)).range) : m (symm e p) w ∈ (halfCluster (m p)).range := by
  rw [symm_apply H]
  apply Submodule.sub_mem _ _ hw
  apply Submodule.smul_mem
  obtain ⟨z, rfl⟩ := hw
  exact ⟨m p z, LinearMap.congr_fun ((peirceResolution H).2 1).1.eq z⟩

/-- Sharp middle multiplier bound from the odd polarized Jordan identity. -/
theorem middle_unit (H : PeirceInput m e p ε δ) (w : (halfCluster (m p)).range)
    (hw : ‖w‖ = 1) : ‖m (symm e p) w‖ ≤ 17 * (ε + δ) := by
  let s := symm e p
  let S := m s
  let k := S s - e
  have hSs : S s = e + k := by dsimp [k]; abel
  have hSe : S e = s := (H.algebra.comm s e).trans (H.unit s)
  have hc : bracket m s w (m s s) = bracket m s w k := by
    change bracket m s w (S s) = _
    change m (w : A) (S (S s)) - m (S s) (S w) = _
    rw [hSs]
    simp only [map_add, LinearMap.add_apply, hSe, H.unit (S w), H.algebra.comm (w : A) s, bracket]
    change S w + _ - (S w + _) = _
    abel
  have hid : bracket m s s (S w) = S (S (S w)) - S w - m (S w) k := by
    change S (S (S w)) - m (S w) (S s) = _
    rw [hSs, map_add, H.algebra.comm (S w) e, H.unit]
    abel
  let R := bracket m s w (m s s) + (2 : ℝ) • bracket m s s (S w)
  have hR : ‖R‖ ≤ 11 * ε := (coefficients H (w := (w : A)) hw).1
  have eqn : (2 : ℝ) • S w = bracket m s w k - R +
      (2 : ℝ) • (S (S (S w)) - m (S w) k) := by
    dsimp only [R]; rw [hc, hid]; module
  have hk : ‖k‖ ≤ 4 * δ := symm_square H
  have hw' : ‖(w : A)‖ = 1 := hw
  have hsw := middle_coarse H w
  have hc₁ := middle_coarse H ⟨S w, middle_mem H w.property⟩
  have hc₂ := middle_coarse H ⟨S (S w), middle_mem H (middle_mem H w.property)⟩
  change ‖S (S w)‖ ≤ 0.001 * ‖S w‖ at hc₁
  change ‖S (S (S w))‖ ≤ 0.001 * ‖S (S w)‖ at hc₂
  have hb : ‖bracket m s w k‖ ≤ 8.4 * δ := by
    have hh := bracket_bound H (w : A) k
    rw [hw'] at hh
    change ‖bracket m s w k‖ ≤ _ at hh
    linarith
  have hm : ‖m (S w) k‖ ≤ 0.01 * δ := by
    calc
      _ ≤ 1.01 * ‖S w‖ * ‖k‖ := (symm_bounds H).1 ..
      _ ≤ 1.01 * 0.001 * (4 * δ) := by
        gcongr
        simpa only [hw, mul_one] using hsw
      _ ≤ _ := by linarith [(defects H).2.1]
  have hh := (norm_add_le _ _ : ‖bracket m s w k - R +
      (2 : ℝ) • (S (S (S w)) - m (S w) k)‖ ≤ _)
  rw [← eqn, norm_smul, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at hh
  linarith [norm_sub_le (bracket m s w k) R, norm_sub_le (S (S (S w))) (m (S w) k),
    (defects H).1, (defects H).2.1]

end AlmostIdempotent.N2.RankTwo
