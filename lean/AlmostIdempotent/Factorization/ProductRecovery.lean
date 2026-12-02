/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.ProductRecovery.ModelNorm
public import AlmostIdempotent.Factorization.JordanRequirements
public import AlmostIdempotent.Jordan.JBOrder
public import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Product error from round-trip error

## Implementation notes
The square inequalities are expressed in the model cone, including exceptional factors.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec}

/-- The upper scalar endpoint of the model norm ball. -/
private theorem square_endpoint (z : JBModel s) {r : ℝ} (hz : ‖z‖ ≤ r) :
    Square (r • (1 : JBModel s) - z) :=
  ((RealJordanAlgebra.norm_le_iff_square_bounds z ((norm_nonneg _).trans hz)).mp hz).1

/-- Additivity of the JB cone in the factorization interface. -/
private theorem square_add {x y : JBModel s} (hx : Square x) (hy : Square y) :
    Square (x + y) := RealJordanAlgebra.isSquare_add hx hy

/-- The decoded mixed product error. -/
private noncomputable def recoveryError (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (x y : JBModel s) := T (jordanMul (D x) (D y)) - x * y

/-- Scalar homogeneity of the error in both inputs. -/
private theorem recovery_smul (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (r u : ℝ) (x y : JBModel s) :
    recoveryError D T (r • x) (u • y) = (r * u) • recoveryError D T x y := by
  simp only [recoveryError, map_smul, jordan_smul, smul_mul_assoc, mul_smul_comm, smul_smul,
    smul_sub, mul_comm u r]

/-- Difference of the two diagonals gives four times the mixed error. -/
private theorem recovery_polarize (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (x y : JBModel s) :
    recoveryError D T (x + y) (x + y) - recoveryError D T (x - y) (x - y) =
      (4 : ℝ) • recoveryError D T x y := by
  have he (A B : SA E) : jordanMul (A + B) (A + B) - jordanMul (A - B) (A - B) =
      (4 : ℝ) • jordanMul A B := by
    apply Subtype.ext
    simp only [coe_jordanMul, AddSubgroup.coe_add, AddSubgroup.coe_sub, selfAdjoint.val_smul,
      add_mul, mul_add, sub_mul, mul_sub, smul_add, smul_sub, smul_smul]
    module
  have hj := congrArg T (he (D x) (D y))
  simp only [map_sub, map_smul] at hj
  simp only [recoveryError, map_add, map_sub, add_mul, mul_add, sub_mul, mul_sub, mul_comm y x,
    smul_sub]
  linear_combination (norm := module) hj

/-- The asymmetric order interval for the square error in `t3-product-free` ⟨1⟩3. -/
theorem squareInterval (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (hD : EncPos D) (hD₁ : D 1 = 1) (hT : DecPos T) (hT₁ : T 1 = 1)
    {t : ℝ} (ht : Close t (fun x ↦ T (D x)) id) (z : JBModel s) :
    let Q := T (jordanMul (D z) (D z)) - z * z
    Square (Q + (2 * t * ‖z‖ ^ 2) • (1 : JBModel s)) ∧ Square ((t * ‖z‖ ^ 2) •
    (1 : JBModel s) - Q) := by
  dsimp only
  by_cases hz : z = 0
  · subst z
    have hzero : jordanMul (0 : SA E) 0 = 0 := by apply Subtype.ext; simp [coe_jordanMul]
    have hs : Square (0 : JBModel s) := ⟨0, (zero_mul _).symm⟩
    simpa [hzero] using And.intro hs hs
  have ht₀ : 0 ≤ t := nonneg_of_mul_nonneg_left
    ((norm_nonneg _).trans (ht z)) (norm_pos_iff.mpr hz)
  let w := T (D z)
  let u := T (jordanMul (D z) (D z))
  have hw : ‖w‖ ≤ ‖z‖ := (decoderContractive T hT hT₁ _).trans (encoderContractive D hD hD₁ _)
  have he : ‖z * z - w * w‖ ≤ 2 * t * ‖z‖ ^ 2 := by
    rw [norm_sub_rev]
    have hfactor : w * w - z * z = (w - z) * (w + z) := by
      rw [sub_mul, mul_add, mul_add, mul_comm z w]; abel
    rw [hfactor]
    calc
      _ ≤ ‖w - z‖ * ‖w + z‖ := model_mul_bound _ _
      _ ≤ (t * ‖z‖) * (2 * ‖z‖) := mul_le_mul (ht z)
        (by linarith [norm_add_le w z]) (norm_nonneg _) (by positivity)
      _ = _ := by ring
  have hl := square_add (decoderKadison T hT hT₁ (D z)) (square_endpoint _ he)
  change Square ((u - w * w) + ((2 * t * ‖z‖ ^ 2) • 1 - (z * z - w * w))) at hl
  have hhi := hT _ (sub_nonneg.mpr (encoderKadison D hD hD₁ z))
  rw [map_sub] at hhi
  have hq : ‖T (D (z * z)) - z * z‖ ≤ t * ‖z‖ ^ 2 := by
    apply (ht _).trans
    rw [sq]
    exact mul_le_mul_of_nonneg_left (model_mul_bound _ _) ht₀
  have hu := square_add hhi (square_endpoint _ hq)
  constructor
  · convert hl using 1
    dsimp only [u, w]
    abel
  · convert hu using 1
    abel

/-- Polarize the two order endpoints, `t3-product-free` QED. -/
theorem productRecovery (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (hD : EncPos D) (hD₁ : D 1 = 1) (hT : DecPos T) (hT₁ : T 1 = 1)
    {t : ℝ} (ht : Close t (fun x ↦ T (D x)) id) (x y : JBModel s) :
    ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ 3 * t * ‖x‖ * ‖y‖ := by
  by_cases hx : x = 0
  · subst x
    have he := recovery_smul D T 0 1 (0 : JBModel s) y
    simpa [recoveryError] using (congrArg norm he).le
  have ht₀ : 0 ≤ t := nonneg_of_mul_nonneg_left
    ((norm_nonneg _).trans (ht x)) (norm_pos_iff.mpr hx)
  have hwiden {z : JBModel s} (hz : ‖z‖ ≤ 2) :
      Square (recoveryError D T z z + (8 * t) • 1) ∧
        Square ((4 * t) • (1 : JBModel s) - recoveryError D T z z) := by
    obtain ⟨hl, hu⟩ := squareInterval D T hD hD₁ hT hT₁ ht z
    have hs : ‖z‖ ^ 2 ≤ 4 := by nlinarith [norm_nonneg z]
    have he (r : ℝ) (hr : 0 ≤ r) : Square (r • (1 : JBModel s)) :=
      RealJordanAlgebra.isSquare_smul_nonneg
        (show IsSquare (1 : JBModel s) from ⟨1, (one_mul _).symm⟩) hr
    have h₁ := square_add hl (he (8 * t - 2 * t * ‖z‖ ^ 2)
      (by nlinarith [mul_le_mul_of_nonneg_left hs ht₀]))
    have h₂ := square_add hu (he (4 * t - t * ‖z‖ ^ 2)
      (by nlinarith [mul_le_mul_of_nonneg_left hs ht₀]))
    constructor
    · convert h₁ using 1
      dsimp only [recoveryError]
      module
    · convert h₂ using 1
      dsimp only [recoveryError]
      module
  have unit (a b : JBModel s) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) : ‖recoveryError D T a b‖ ≤ 3 * t := by
    obtain ⟨h₁, h₂⟩ := hwiden (z := a + b) (by linarith [norm_add_le a b])
    obtain ⟨h₃, h₄⟩ := hwiden (z := a - b) (by linarith [norm_sub_le a b])
    let u := recoveryError D T (a + b) (a + b)
    let w := recoveryError D T (a - b) (a - b)
    have h₅ : Square ((12 * t) • 1 + (u - w)) := by
      convert square_add h₁ h₄ using 1
      dsimp only [u, w]
      module
    have h₆ : Square ((12 * t) • 1 - (u - w)) := by
      convert square_add h₂ h₃ using 1
      dsimp only [u, w]
      module
    have hh := (RealJordanAlgebra.norm_le_iff_square_bounds (u - w)
      (show 0 ≤ 12 * t by positivity)).mpr ⟨h₆, h₅⟩
    dsimp only [u, w] at hh
    rw [recovery_polarize, norm_smul] at hh
    norm_num at hh
    linarith
  have hn (a : JBModel s) : ‖NormedSpace.normalize a‖ ≤ 1 := by
    by_cases h : a = 0
    · simp [h]
    · exact (NormedSpace.norm_normalize h).le
  change ‖recoveryError D T x y‖ ≤ _
  conv_lhs =>
    rw [← NormedSpace.norm_smul_normalize x, ← NormedSpace.norm_smul_normalize y, recovery_smul]
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  grw [unit _ _ (hn x) (hn y)]
  exact le_of_eq (by ring)

end AlmostIdempotent.Factorization
