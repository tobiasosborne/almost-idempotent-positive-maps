/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Linearization
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module
import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Linearized Jordan and derivation identities (t2-reset-bijective 1–2)

## Implementation notes

The odd difference at two increments extracts the tangent Jordan identity. Four evaluations
of the cubic give its cyclic polarization. Normalizing the three polarized arguments
separately keeps the product of their norms in the derivation estimate.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Real bilinear coboundary for an explicit product (t2-reset-bijective 1). -/
def differential (m : Product A) (T : Module.End ℝ A) : Product A :=
  m.compr₂ T - m.comp T - m.compl₂ T

/-- Linearization of the Jordan polynomial in a chosen product (t2-reset-bijective 1). -/
def jordanVariation (m B : Product A) (x y : A) :=
  B x (m (m x x) y) + m x (B (m x x) y) + m x (m (B x x) y) -
    (B (m x x) (m x y) + m (B x x) (m x y) + m (m x x) (B x y))

/-- The exact cubic Jordan identity, oriented as in the variation. -/
private theorem exactJordan {m : Product A} {e : A} (ha : IsNormApproxJB 0 m e) (x y : A) :
    m x (m (m x x) y) = m (m x x) (m x y) := by
  rw [ha.comm x (m (m x x) y), ha.comm x y]
  exact eq_of_norm_sub_le_zero (by simpa using ha.jordan x y)

/-- The coefficient linear in the increment, extracted at the two signs. -/
private theorem tangentJordan {m : Product A} {e : A} (ha : IsNormApproxJB 0 m e) (x u y : A) :
    m u (m (m x x) y) + m x (m (m u x + m x u) y) =
      m (m u x + m x u) (m x y) + m (m x x) (m u y) := by
  have hp := exactJordan ha (x + u) y
  have hn := exactJordan ha (x - u) y
  simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply] at hp hn ⊢
  linear_combination (norm := module) (1 / 2 : ℝ) • (hp - hn) - exactJordan ha u y

/-- Gauge invariance and the six single insertions (t2-reset-bijective 1). -/
theorem linearizedJordan {m : Product A} {e : A} (ha : IsNormApproxJB 0 m e)
    (B : Product A) (T : Module.End ℝ A) {b : ℝ} (hb : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) :
    ∀ x y, jordanVariation m (B + differential m T) x y = jordanVariation m B x y ∧
      ‖jordanVariation m B x y‖ ≤ 6 * b * ‖x‖ ^ 3 * ‖y‖ := by
  intro x y
  constructor
  · have hT := congrArg T (exactJordan ha x y)
    have ht := tangentJordan ha x (T x) y
    simp only [jordanVariation, differential, LinearMap.compr₂_apply, LinearMap.comp_apply,
      LinearMap.compl₂_apply, LinearMap.add_apply, LinearMap.sub_apply, map_add, map_sub] at *
    linear_combination (norm := abel) hT - ht - exactJordan ha x (T y)
  · have hm (u v : A) : ‖m u v‖ ≤ ‖u‖ * ‖v‖ := by simpa using ha.norm_mul_le u v
    have he : ‖e‖ = 1 := by simpa [sub_eq_zero] using ha.norm_unit
    have hbp := (norm_nonneg _).trans (hb e e)
    rw [he, mul_one, mul_one] at hbp
    unfold jordanVariation
    apply (norm_sub_le ..).trans
    apply (add_le_add (norm_add₃_le ..) (norm_add₃_le ..)).trans
    calc
      _ ≤ b * ‖x‖ * ((‖x‖ * ‖x‖) * ‖y‖) + ‖x‖ * (b * (‖x‖ * ‖x‖) * ‖y‖) +
          ‖x‖ * (b * ‖x‖ * ‖x‖ * ‖y‖) + (b * (‖x‖ * ‖x‖) * (‖x‖ * ‖y‖) +
          b * ‖x‖ * ‖x‖ * (‖x‖ * ‖y‖) + (‖x‖ * ‖x‖) * (b * ‖x‖ * ‖y‖)) := by
        repeat' first
          | exact le_rfl
          | positivity
          | apply add_le_add
          | apply (hb _ _).trans
          | apply (hm _ _).trans
          | apply mul_le_mul
      _ = _ := by ring

/-- The six insertions with the three formerly equal inputs distinguished. -/
private def mixed (m B : Product A) (a b c y : A) : A :=
  B c (m (m a b) y) + m c (B (m a b) y) + m c (m (B a b) y) -
    (B (m a b) (m c y) + m (B a b) (m c y) + m (m a b) (B c y))

/-- Cyclic polarization of the Jordan variation. -/
private def polarized (m B : Product A) (a b c y : A) : A :=
  mixed m B a b c y + mixed m B b c a y + mixed m B c a b y

/-- Four signed evaluations suffice since the Jordan polynomial is odd. -/
private theorem fourSigns (m B : Product A) (hm : ∀ u v, m u v = m v u)
    (hs : ∀ u v, B u v = B v u) (a b c y : A) :
    (8 : ℝ) • polarized m B a b c y =
      jordanVariation m B (a + b + c) y + jordanVariation m B (a - b - c) y -
      jordanVariation m B (a - b + c) y - jordanVariation m B (a + b - c) y := by
  let f := fun u v w : A ↦ mixed m B u v w y
  have swap (u v w : A) : f u v w = f v u w := by simp only [f, mixed, hm u v, hs u v]
  have add₁ (u v r s : A) : f (u + v) r s = f u r s + f v r s := by
    simp only [f, mixed, map_add, LinearMap.add_apply]
    abel
  have sub₁ (u v r s : A) : f (u - v) r s = f u r s - f v r s := by
    simp only [f, mixed, map_sub, LinearMap.sub_apply]
    abel
  have add₂ (u v r s : A) : f r (u + v) s = f r u s + f r v s := by
    rw [swap, add₁, swap u, swap v]
  have sub₂ (u v r s : A) : f r (u - v) s = f r u s - f r v s := by
    rw [swap, sub₁, swap u, swap v]
  have add₃ (u v r s : A) : f r s (u + v) = f r s u + f r s v := by
    simp only [f, mixed, map_add, LinearMap.add_apply]
    abel
  have sub₃ (u v r s : A) : f r s (u - v) = f r s u - f r s v := by
    simp only [f, mixed, map_sub, LinearMap.sub_apply]
    abel
  let diag := fun x ↦ f x x x
  change (8 : ℝ) • (f a b c + f b c a + f c a b) =
    diag (a + b + c) + diag (a - b - c) - diag (a - b + c) - diag (a + b - c)
  simp only [diag, add₁, sub₁, add₂, sub₂, add₃, sub₃, swap]
  module

/-- The polarization estimate on three contractions, with the last input unrestricted. -/
private theorem polarized_ball {m B : Product A} (hm : ∀ u v, m u v = m v u)
    (hs : ∀ u v, B u v = B v u) {D : ℝ} (h₀ : 0 ≤ D)
    (hD : ∀ x y, ‖jordanVariation m B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    {a b c : A} (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) (hc : ‖c‖ ≤ 1) (y : A) :
    ‖polarized m B a b c y‖ ≤ (27 / 2) * D * ‖y‖ := by
  have test (u : A) (hu : ‖u‖ ≤ 3) : ‖jordanVariation m B u y‖ ≤ D * 3 ^ 3 * ‖y‖ :=
    (hD _ _).trans (by gcongr)
  have bound : ‖(8 : ℝ) • polarized m B a b c y‖ ≤ 4 * (D * 3 ^ 3 * ‖y‖) := by
    rw [fourSigns m B hm hs]
    rw [show 4 * (D * 3 ^ 3 * ‖y‖) = D * 3 ^ 3 * ‖y‖ + D * 3 ^ 3 * ‖y‖ +
      D * 3 ^ 3 * ‖y‖ + D * 3 ^ 3 * ‖y‖ by ring]
    apply norm_sub_le_of_le
    · apply norm_sub_le_of_le
      · apply norm_add_le_of_le <;> apply test <;> linarith [norm_add_le a b, norm_sub_le a b,
          norm_add_le (a + b) c, norm_sub_le (a - b) c]
      · apply test
        linarith [norm_sub_le a b, norm_add_le (a - b) c]
    · apply test
      linarith [norm_add_le a b, norm_sub_le (a + b) c]
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 8)] at bound
  linarith

/-- Restore the four separate norm factors by homogeneity. -/
private theorem polarized_bound {m B : Product A} (hm : ∀ u v, m u v = m v u)
    (hs : ∀ u v, B u v = B v u) {D : ℝ} (h₀ : 0 ≤ D)
    (hD : ∀ x y, ‖jordanVariation m B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) (a b c y : A) :
    ‖polarized m B a b c y‖ ≤ (27 / 2) * D * ‖a‖ * ‖b‖ * ‖c‖ * ‖y‖ := by
  let f := polarized m B
  have scale (r s t : ℝ) (u v w : A) :
      f (r • u) (s • v) (t • w) y = (r * s * t) • f u v w y := by
    simp only [f, polarized, mixed, map_smul, LinearMap.smul_apply]
    module
  have hn (u : A) : ‖NormedSpace.normalize u‖ ≤ 1 := by
    by_cases h : u = 0 <;> simp [h, NormedSpace.norm_normalize]
  have H := polarized_ball hm hs h₀ hD (hn a) (hn b) (hn c) y
  have hscale := scale ‖a‖ ‖b‖ ‖c‖ (NormedSpace.normalize a)
    (NormedSpace.normalize b) (NormedSpace.normalize c)
  simp only [NormedSpace.norm_smul_normalize] at hscale
  change ‖f a b c y‖ ≤ _
  rw [hscale, norm_smul, Real.norm_of_nonneg (by positivity)]
  calc
    _ ≤ (‖a‖ * ‖b‖ * ‖c‖) * (27 / 2 * D * ‖y‖) := by gcongr
    _ = _ := by ring

/-- The first variation of an inner derivation has controlled Leibniz defect
(t2-reset-bijective 2). -/
theorem linearizedDerivation {m : Product A} {e : A} (ha : IsNormApproxJB 0 m e)
    (B : Product A) (hs : ∀ x y, B x y = B y x) {D : ℝ}
    (hD : ∀ x y, ‖jordanVariation m B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) (a b c z : A) :
    let E := m a * m b - m b * m a
    let V := B a * m b + m a * B b - B b * m a - m b * B a
    ‖E (B c z) - B (E c) z - B c (E z) + differential m V c z‖ ≤
      derivationFactor * D * ‖a‖ * ‖b‖ * ‖c‖ * ‖z‖ := by
  have he : ‖e‖ = 1 := by simpa [sub_eq_zero] using ha.norm_unit
  have h₀ := (norm_nonneg _).trans (hD e e)
  rw [he, one_pow, mul_one, mul_one] at h₀
  dsimp only
  calc
    _ = ‖polarized m B a c z b - polarized m B b c z a‖ := by
      congr 1
      simp only [polarized, mixed, differential, LinearMap.compr₂_apply, LinearMap.comp_apply,
        LinearMap.compl₂_apply, LinearMap.add_apply, LinearMap.sub_apply, mul_apply_eq_comp,
        map_add, map_sub, ha.comm, hs]
      abel
    _ ≤ _ := (norm_sub_le ..).trans <| (add_le_add
      (polarized_bound ha.comm hs h₀ hD a c z b)
      (polarized_bound ha.comm hs h₀ hD b c z a)).trans (by unfold derivationFactor; ring_nf; rfl)

end AlmostIdempotent.N2
