/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder.Invertibility

/-!
# Closedness and quadratic positivity

## Implementation notes

The scalar-centered norm ball test gives closedness and addition of squares. For quadratic
positivity, follow HOS 3.3.6 first on the path of invertibles, then pass to a limit of
positive scalar shifts.
-/

@[expose] public section

open Filter Topology

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- A ball centered at a nonnegative scalar unit consists entirely of squares. -/
theorem isSquare_of_norm_sub_le {a : A} {r : ℝ} (h : ‖a - r • 1‖ ≤ r) : IsSquare a := by
  apply (isSquare_iff_spectrum_nonneg a).2
  intro t ht
  have hb := (norm_sub_unit_le_iff a r ((norm_nonneg _).trans h)).1 h ⟨t, ht⟩
  exact by linarith [(abs_le.mp hb).1]

/-- Every square belongs to the scalar-centered ball of radius its norm. -/
theorem norm_sub_le_of_isSquare {a : A} (ha : IsSquare a) :
    ‖a - ‖a‖ • 1‖ ≤ ‖a‖ := by
  apply (norm_sub_unit_le_iff a _ (norm_nonneg a)).2
  intro s
  have hl := (isSquare_iff_spectrum_nonneg _).1 ha s s.property
  have hr := le_abs_self (s : ℝ) |>.trans (abs_spectralValue_le a s)
  rw [abs_le]
  constructor <;> linarith [norm_nonneg a]

/-- The cone of squares is closed, HOS 3.3.5. -/
theorem isClosed_squares : IsClosed {a : A | IsSquare a} := by
  have he : {a : A | IsSquare a} = {a : A | ‖a - ‖a‖ • 1‖ ≤ ‖a‖} :=
    Set.ext fun _ => ⟨norm_sub_le_of_isSquare, isSquare_of_norm_sub_le⟩
  rw [he]
  exact isClosed_le (by fun_prop) continuous_norm

/-- Among invertibles the positive ones are relatively open, HOS 3.3.6. -/
theorem square_open_at_invertible {a : A} (ha : IsSquare a) (hi : JordanInvertible a) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ b : A, ‖b - a‖ < ε → IsSquare b := by
  let r := ‖a‖ + 1
  have hr : 0 < r := by dsimp [r]; positivity
  have hdist : ‖a - r • 1‖ < r := by
    have e : a - r • 1 = jbCalc a (spectralCoord a - r • 1) := by simp
    rw [e, norm_jbCalc, ContinuousMap.norm_lt_iff _ hr]
    intro s
    have hne : (s : ℝ) ≠ 0 := fun h =>
      (jordanInvertible_iff_zero_notMem a).1 hi (h ▸ s.property)
    have hpos := lt_of_le_of_ne ((isSquare_iff_spectrum_nonneg _).1 ha s s.property) hne.symm
    have hle := le_abs_self (s : ℝ) |>.trans (abs_spectralValue_le a s)
    change |(s : ℝ) - r * 1| < r
    rw [abs_lt]
    dsimp [r]
    constructor <;> linarith
  refine ⟨r - ‖a - r • 1‖, sub_pos.mpr hdist, fun b hb => isSquare_of_norm_sub_le (r := r) ?_⟩
  exact (norm_sub_le_norm_sub_add_norm_sub _ a _).trans (by linarith)

/-- A fixed quadratic multiplier is continuous. -/
theorem continuous_quadraticRep (a : A) : Continuous (quadraticRep a) :=
  ((quadraticRep a).mkContinuous _ (norm_quadraticRep_le a)).continuous

/-- First case of quadratic positivity by the path from b to one (HOS 3.3.6). -/
theorem quadraticRep_square_of_invertible {a b : A} (ha : JordanInvertible a)
    (hb : JordanInvertible b) (hs : IsSquare b) : IsSquare (quadraticRep a b) := by
  let p (t : unitInterval) : A := (1 - (t : ℝ)) • (1 : A) + (t : ℝ) • b
  let q (t : unitInterval) := quadraticRep a (p t)
  have hc : Continuous q := (continuous_quadraticRep a).comp (by dsimp [p]; fun_prop)
  have hi (t : unitInterval) : JordanInvertible (q t) := by
    apply invertible_quadraticRep ha
    apply (jordanInvertible_iff_zero_notMem _).2
    have e : p t = jbCalc b ((1 - (t : ℝ)) • 1 + (t : ℝ) • spectralCoord b) := by simp [p]
    rw [e, jordanSpectrum_jbCalc]
    rintro ⟨s, he⟩
    have hne : (s : ℝ) ≠ 0 := fun h =>
      (jordanInvertible_iff_zero_notMem b).1 hb (h ▸ s.property)
    have hpos := lt_of_le_of_ne ((isSquare_iff_spectrum_nonneg _).1 hs s s.property) hne.symm
    change (1 - (t : ℝ)) * 1 + (t : ℝ) * s = 0 at he
    by_cases hz : (t : ℝ) = 0
    · simp [hz] at he
    · nlinarith [mul_pos (lt_of_le_of_ne t.property.1 (Ne.symm hz)) hpos, t.property.2]
  let S := {t : unitInterval | IsSquare (q t)}
  have hcl : IsClosed S := isClosed_squares.preimage hc
  have hop : IsOpen S := by
    apply isOpen_iff_mem_nhds.2
    intro t ht
    obtain ⟨ε, hε, h⟩ := square_open_at_invertible ht (hi t)
    filter_upwards [hc.continuousAt.eventually (Metric.ball_mem_nhds (q t) hε)] with u hu
    exact h _ (by simpa [Metric.mem_ball, dist_eq_norm] using hu)
  have h0 : (0 : unitInterval) ∈ S := by
    change IsSquare (quadraticRep a (p 0))
    simp [p]
  have h1 : (1 : unitInterval) ∈ S := (IsClopen.eq_univ ⟨hcl, hop⟩ ⟨_, h0⟩) ▸ Set.mem_univ _
  simpa [S, q, p] using h1

/-- A square is a limit of invertible squares obtained by shifting it by the unit. -/
private theorem square_limit {P : A → Prop} (hc : IsClosed {x | P x}) {b : A} (hs : IsSquare b)
    (h : ∀ x : A, JordanInvertible x → IsSquare x → P x) : P b := by
  have hp (t : ℝ) (ht : 0 < t) : P (b + t • 1) := by
    apply h _ (square_shift hs ht).choose
    have e : b + t • 1 = jbCalc b (spectralCoord b + t • 1) := by simp
    rw [e]
    apply isSquare_jbCalc
    intro s
    change 0 ≤ (s : ℝ) + t * 1
    linarith [(isSquare_iff_spectrum_nonneg _).1 hs s s.property]
  have hcont : Continuous (fun t : ℝ => b + t • (1 : A)) := by fun_prop
  have hl := (hcont.continuousAt (x := 0)).continuousWithinAt (s := Set.Ioi (0 : ℝ))
  simpa using hc.mem_of_tendsto hl (eventually_nhdsWithin_of_forall hp)

/-- Remove invertibility of the multiplier using the inverse positive square root, HOS 3.3.6. -/
theorem quadraticRep_invertible_square (a : A) {b : A} (hb : JordanInvertible b)
    (hs : IsSquare b) : IsSquare (quadraticRep a b) := by
  obtain ⟨c, rfl⟩ := hs
  have hU : quadraticRep (c * c) = quadraticRep c * quadraticRep c := by
    simpa using fundamental_formula c (1 : A)
  have hi := (jordanInvertible_iff _).1 hb
  rw [hU] at hi
  have hu : IsUnit (quadraticRep c) := (Commute.refl _).isUnit_mul_iff.mp hi |>.1
  have hc := (jordanInvertible_iff _).2 hu
  let d := jordanInverse c hc
  have hd : JordanInvertible d := (jordanInvertible_iff _).2 (isUnit_iff_exists.mpr
    ⟨_, (quadraticRep_inverse c hc).1, (quadraticRep_inverse c hc).2⟩)
  have hinv := (quadraticRep_inverse c hc).1
  let z := quadraticRep a (c * c)
  have hs : IsSquare (quadraticRep c z) := ⟨quadraticRep c a, (quadraticRep_mul_self c a).symm⟩
  have he : quadraticRep d (quadraticRep c z) = z := DFunLike.congr_fun hinv z
  change IsSquare z
  rw [← he]
  exact square_limit (P := fun x => IsSquare (quadraticRep d x))
    (isClosed_squares.preimage (continuous_quadraticRep d)) hs
    (fun _ hx => quadraticRep_square_of_invertible hd hx)

/-- Quadratic operators are square-positive, HOS 3.3.6. -/
theorem isSquare_quadraticRep (a : A) {b : A} (hb : IsSquare b) : IsSquare (quadraticRep a b) := by
  exact square_limit (P := fun x => IsSquare (quadraticRep a x))
    (isClosed_squares.preimage (continuous_quadraticRep a)) hb
    (fun _ => quadraticRep_invertible_square a)

/-- The cone of squares is additively closed, HOS 3.3.7. -/
theorem isSquare_add {x y : A} (hx : IsSquare x) (hy : IsSquare y) : IsSquare (x + y) := by
  apply isSquare_of_norm_sub_le (r := ‖x‖ + ‖y‖)
  rw [add_smul, show x + y - (‖x‖ • 1 + ‖y‖ • 1) = (x - ‖x‖ • 1) + (y - ‖y‖ • 1) by abel]
  exact (norm_add_le _ _).trans
    (add_le_add (norm_sub_le_of_isSquare hx) (norm_sub_le_of_isSquare hy))

/-- The square cone is salient, HOS 3.3.7. -/
theorem squares_salient {x : A} (hx : IsSquare x) (hn : IsSquare (-x)) : x = 0 := by
  have e : -x = jbCalc x (-spectralCoord x) := by simp
  rw [isSquare_iff_spectrum_nonneg, e, jordanSpectrum_jbCalc] at hn
  have he : spectralCoord x = 0 := by
    ext s
    exact le_antisymm (neg_nonneg.mp (hn _ ⟨s, rfl⟩))
      ((isSquare_iff_spectrum_nonneg x).1 hx s s.property)
  simpa using congrArg (jbCalc x) he

/-- The square cone is closed under nonnegative scaling, HOS 3.3.7. -/
theorem isSquare_smul_nonneg {x : A} (hx : IsSquare x) {t : ℝ} (ht : 0 ≤ t) :
    IsSquare (t • x) := by
  obtain ⟨b, rfl⟩ := hx
  refine ⟨Real.sqrt t • b, ?_⟩
  rw [smul_mul_assoc, mul_smul_comm, smul_smul, Real.mul_self_sqrt ht]

end AlmostIdempotent.RealJordanAlgebra
