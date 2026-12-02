/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import AlmostIdempotent.Approx.EffectiveConstants
import Mathlib.Topology.Order.Monotone
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Unit normalization (t2-class-unit)

## Implementation notes

The primed norm is represented isometrically by scaling coordinates. The approximate unit law
makes the left multiplier injective, so finite dimension supplies its inverse. Each multiplication
in a Jordan word contributes one relative error term after the scalar transport.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Forgetting the order on a nonzero ordered algebra (t2-class-unit 1). -/
theorem forgetOrder [PartialOrder A] [Nontrivial A] {m : Product A} {e : A} {ε : ℝ}
    (hε : 0 ≤ ε) (hA : IsOrderedApproxJB ε m e) : IsNormApproxJB ε m e := by
  let o := hA.orderUnitNormed
  let : IsOrderedAddMonoid A := {
    add_le_add_left := fun a b h c ↦ by simpa only [add_comm _ c] using o.add_le_add_left a b h c }
  let : IsOrderedModule ℝ A := .of_smul_nonneg fun t ht x hx ↦ o.smul_nonneg t x ht hx
  have he : 0 < e := by
    have hc : 0 < 1 + ε * ‖e‖ ^ 2 := by positivity
    have h := hA.sq_ge e
    rw [hA.unit] at h
    have hp : 0 ≤ (1 + ε * ‖e‖ ^ 2) • e := by
      rwa [add_smul, one_smul, ← neg_le_iff_add_nonneg]
    refine (nonneg_of_smul_nonneg_of_pos_left hp hc).lt_of_ne ?_
    rintro rfl
    obtain ⟨x, hx⟩ := exists_ne (0 : A)
    exact hx (by simpa using (hA.unit x).symm)
  let : SMulPosStrictMono ℝ A := SMulPosMono.toSMulPosStrictMono
  have mono : StrictMono (fun t : ℝ ↦ t • e) := fun _ _ ht ↦ smul_lt_smul_of_pos_right ht he
  let bounds (x : A) := {t : ℝ | -(t • e) ≤ x ∧ x ≤ t • e}
  have hb x : BddBelow (bounds x) := by
    refine ⟨0, fun t ht ↦ ?_⟩
    have h := ht.1.trans ht.2
    rw [← neg_smul, mono.le_iff_le] at h
    linarith
  have attained x : ‖x‖ ∈ bounds x := by
    rw [o.norm_eq]
    apply IsClosed.csInf_mem (s := bounds x) _ (o.exists_bound x) (hb x)
    have eqSet : bounds x = {t : ℝ | 0 ≤ x - -(t • e)} ∩ {t : ℝ | 0 ≤ t • e - x} := by
      ext t
      change (_ ∧ _) ↔ 0 ≤ x - -(t • e) ∧ 0 ≤ t • e - x
      rw [sub_nonneg, sub_nonneg]
    rw [eqSet]
    exact (o.isClosed_nonneg.preimage (by fun_prop)).inter
      (o.isClosed_nonneg.preimage (by fun_prop))
  have norm_le_of_mem {x : A} {t : ℝ} (ht : t ∈ bounds x) : ‖x‖ ≤ t := by
    rw [o.norm_eq]
    exact csInf_le (hb x) ht
  have hone : ‖e‖ = 1 := by
    refine le_antisymm (norm_le_of_mem (by simp [bounds, he.le, neg_le_self])) ?_
    exact (mono.le_iff_le).mp
      (show (1 : ℝ) • e ≤ ‖e‖ • e by simpa using (attained e).2)
  refine ⟨hA.finiteDimensional, hA.comm, hA.norm_mul_le, hA.norm_sq_ge, ?_, hA.jordan,
    fun x ↦ by simpa [hA.unit] using mul_nonneg hε (norm_nonneg x), by simpa [hone]⟩
  intro x y
  let r := ‖m x x + m y y‖
  let t := r + ε * (‖x‖ ^ 2 + ‖y‖ ^ 2)
  have hx : ε * ‖x‖ ^ 2 ≤ t := by
    dsimp [t, r]
    nlinarith [mul_nonneg hε (sq_nonneg ‖y‖), norm_nonneg (m x x + m y y)]
  have hy : r + ε * ‖y‖ ^ 2 ≤ t := by dsimp [t]; nlinarith [mul_nonneg hε (sq_nonneg ‖x‖)]
  apply norm_le_of_mem (t := t)
  refine ⟨(neg_le_neg (smul_le_smul_of_nonneg_right hx he.le)).trans (hA.sq_ge x), ?_⟩
  calc
    m x x = (m x x + m y y) - m y y := by abel
    _ ≤ r • e - (-((ε * ‖y‖ ^ 2) • e)) := sub_le_sub (attained _).2 (hA.sq_ge y)
    _ ≤ t • e := by rw [sub_neg_eq_add, ← add_smul]; exact smul_le_smul_of_nonneg_right hy he.le

/-- The unit axiom bounds the multiplier below, so finite dimension gives invertibility. -/
private theorem multiplierUnit {m : Product A} {e : A} {ε : ℝ} (h : IsNormApproxJB ε m e)
    (hs : ε ≤ unitRadius) : IsUnit (m e) := by
  let := h.finiteDimensional
  have hinj : Function.Injective (m e) := (injective_iff_map_eq_zero _).2 fun x hx ↦ by
    have H := h.unit x
    simp [hx] at H
    change ε ≤ 1 / 8 at hs
    by_contra hn
    have hp := norm_pos_iff.mpr hn
    nlinarith [mul_le_mul_of_nonneg_right hs hp.le]
  exact (Module.End.isUnit_iff _).2 ⟨hinj, LinearMap.injective_iff_surjective.mp hinj⟩

/-- Scalar transport can divide by the norm of the approximate unit throughout the radius. -/
private theorem unitNormPos {m : Product A} {e : A} {ε : ℝ} (h : IsNormApproxJB ε m e)
    (hs : ε ≤ unitRadius) : 0 < ‖e‖ := by
  change ε ≤ 1 / 8 at hs
  linarith [(abs_le.mp h.norm_unit).1]

/-- Invertibility and exact unit after scalar transport (t2-class-unit 2). -/
theorem normalizeUnit {m : Product A} {e : A} {ε : ℝ} (hA : IsNormApproxJB ε m e)
    (hε : ε ≤ unitRadius) :
    IsUnit (m e) ∧ UnitAction (workingMul m e) (workingUnit e) ∧ ‖workingUnit e‖ = 1 := by
  have hu := multiplierUnit hA hε
  have hp := unitNormPos hA hε
  refine ⟨hu, fun x ↦ ?_, ?_⟩
  · change ‖e‖ • (Ring.inverse (m e)) (m (‖e‖⁻¹ • e) x) = x
    simp only [map_smul, LinearMap.smul_apply, smul_inv_smul₀ hp.ne']
    exact LinearMap.congr_fun (Ring.inverse_mul_cancel _ hu) x
  · simp [workingUnit, norm_smul, hp.ne']

/-- The inverse applied to a product is close to that product by the approximate unit law. -/
private theorem unitalizeBounds {m : Product A} {e : A} {ε : ℝ} (h : IsNormApproxJB ε m e)
    (hs : ε ≤ unitRadius) (x y : A) :
    ‖unitalize m e x y‖ ≤ 9 / 7 * (‖x‖ * ‖y‖) ∧
    ‖unitalize m e x y - m x y‖ ≤ ε * ‖unitalize m e x y‖ := by
  let z := unitalize m e x y
  have hz : m e z = m x y := LinearMap.congr_fun
    (Ring.mul_inverse_cancel _ (multiplierUnit h hs)) (m x y)
  have hd := h.unit z
  rw [hz, norm_sub_rev] at hd
  refine ⟨?_, hd⟩
  change ε ≤ 1 / 8 at hs
  change ‖z‖ ≤ _
  nlinarith only [norm_sub_norm_le z (m x y), hd, h.norm_mul_le x y,
    mul_le_mul_of_nonneg_right hs (norm_nonneg z),
    mul_le_mul_of_nonneg_right hs (mul_nonneg (norm_nonneg x) (norm_nonneg y))]

/-- A common norm bound for the old and new values of a word, with relative error
proportional to the number of multiplication nodes. -/
private structure WordBound (ε k b : ℝ) (u v : A) : Prop where
  old_le : ‖u‖ ≤ b
  new_le : ‖v‖ ≤ b
  error_le : ‖v - u‖ ≤ k * ε * b

/-- At a product node, change the product and then its two arguments. -/
private theorem wordMul {ε M : ℝ} (hε : 0 ≤ ε) (hM : 0 ≤ M) {p q : Product A}
    (hp : ∀ x y, ‖p x y‖ ≤ M * (‖x‖ * ‖y‖)) (hq : ∀ x y, ‖q x y‖ ≤ M * (‖x‖ * ‖y‖))
    (hd : ∀ x y, ‖q x y - p x y‖ ≤ ε * (M * (‖x‖ * ‖y‖)))
    {k l b c : ℝ} {u u' v v' : A} (hu : WordBound ε k b u u') (hv : WordBound ε l c v v') :
    WordBound ε (1 + k + l) (M * (b * c)) (p u v) (q u' v') := by
  have hb := (norm_nonneg _).trans hu.old_le
  have hc := (norm_nonneg _).trans hv.old_le
  have hk := (norm_nonneg _).trans hu.error_le
  refine ⟨(hp _ _).trans (by gcongr <;> first | exact hu.old_le | exact hv.old_le),
    (hq _ _).trans (by gcongr <;> first | exact hu.new_le | exact hv.new_le), ?_⟩
  have tri := dist_triangle4 (q u' v') (p u' v') (p u v') (p u v)
  simp only [dist_eq_norm] at tri
  have hsub : p u' v' - p u v' = p (u' - u) v' := by simp
  rw [hsub, ← map_sub] at tri
  calc
    _ ≤ _ := tri
    _ ≤ ε * (M * (b * c)) + M * ((k * ε * b) * c) + M * (b * (l * ε * c)) := by
      apply add_le_add
      · apply add_le_add
        · exact (hd _ _).trans (by gcongr <;> first | exact hu.new_le | exact hv.new_le)
        · exact (hp _ _).trans (by gcongr <;> first | exact hu.error_le | exact hv.new_le)
      · exact (hp _ _).trans (by gcongr <;> first | exact hu.old_le | exact hv.error_le)
    _ = _ := by ring

/-- Bilinear replacement in the two squares and the Jordan words (t2-class-unit 3–5). -/
theorem normalizeDefect {m : Product A} {e : A} {ε : ℝ} (hA : IsNormApproxJB ε m e)
    (hε : ε ≤ unitRadius) : IsNormApproxJB (workingDefect ε) (workingMul m e) (workingUnit e) := by
  let p : Product A := ‖e‖ • m
  let q := workingMul m e
  let M : ℝ := 29 / 20
  have h₀ := (abs_nonneg _).trans hA.norm_unit
  have hs : ε ≤ 1 / 8 := hε
  obtain ⟨hl, hr⟩ := abs_le.mp hA.norm_unit
  have he : ‖e‖ ≤ 9 / 8 := by linarith
  have hM : 0 ≤ M := by norm_num [M]
  have np x y : ‖p x y‖ = ‖e‖ * ‖m x y‖ := by simp [p, norm_smul]
  have nq x y : ‖q x y‖ = ‖e‖ * ‖unitalize m e x y‖ := by
    simp [q, workingMul, norm_smul]
  have hp' x y : ‖p x y‖ ≤ (‖e‖ * (1 + ε)) * (‖x‖ * ‖y‖) := by
    rw [np]
    grw [hA.norm_mul_le]
    ring_nf
    exact le_rfl
  have hp x y : ‖p x y‖ ≤ M * (‖x‖ * ‖y‖) := by
    refine (hp' x y).trans (mul_le_mul_of_nonneg_right ?_ (by positivity))
    dsimp [M]
    nlinarith [mul_le_mul_of_nonneg_left hs (norm_nonneg e)]
  have hq x y : ‖q x y‖ ≤ M * (‖x‖ * ‖y‖) := by
    rw [nq]
    grw [(unitalizeBounds hA hε x y).1, he]
    dsimp [M]
    nlinarith [mul_nonneg (norm_nonneg x) (norm_nonneg y)]
  have hd x y : ‖q x y - p x y‖ ≤ ε * (M * (‖x‖ * ‖y‖)) := by
    change ‖‖e‖ • unitalize m e x y - ‖e‖ • m x y‖ ≤ _
    rw [← smul_sub, norm_smul, norm_norm]
    grw [(unitalizeBounds hA hε x y).2]
    rw [mul_left_comm, ← nq]
    gcongr
    exact hq x y
  obtain ⟨_, hunit, hone⟩ := normalizeUnit hA hε
  change IsNormApproxJB (20 * ε) q (workingUnit e)
  refine ⟨hA.finiteDimensional, ?_, ?_, ?_, ?_, ?_, fun x ↦ by
    rw [hunit, sub_self, norm_zero]; positivity, by rw [hone, sub_self, abs_zero]; positivity⟩
  · intro x y
    simp only [q, workingMul, unitalize, LinearMap.smul_apply, LinearMap.compr₂_apply, hA.comm x y]
  · intro x y
    have hc : ‖e‖ * (1 + ε) + ε * M ≤ 1 + 20 * ε := by
      dsimp [M]
      nlinarith [mul_le_mul_of_nonneg_right he h₀]
    nlinarith only [norm_sub_norm_le (q x y) (p x y), hd x y, hp' x y,
      mul_le_mul_of_nonneg_right hc (mul_nonneg (norm_nonneg x) (norm_nonneg y))]
  · intro x
    have h := norm_sub_norm_le (p x x) (q x x)
    rw [norm_sub_rev, np] at h
    have hc : 1 - 20 * ε ≤ ‖e‖ * (1 - ε) - ε * M := by
      dsimp [M]
      nlinarith [mul_le_mul_of_nonneg_right he h₀]
    nlinarith only [h, hd x x, mul_le_mul_of_nonneg_left (hA.norm_sq_ge x) (norm_nonneg e),
      mul_le_mul_of_nonneg_right hc (sq_nonneg ‖x‖)]
  · intro x y
    have hsum : ‖p x x + p y y‖ = ‖e‖ * ‖m x x + m y y‖ := by
      simp only [p, LinearMap.smul_apply, ← smul_add, norm_smul, norm_norm]
    have H := mul_le_mul_of_nonneg_left (hA.norm_sq_le_norm_add x y) (norm_nonneg e)
    rw [mul_add, ← hsum, ← np] at H
    have h := norm_sub_norm_le (p x x + p y y) (q x x + q y y)
    rw [norm_sub_rev] at h
    have hadd := dist_add_add_le (q x x) (q y y) (p x x) (p y y)
    simp only [dist_eq_norm] at hadd
    have hc : ‖e‖ * ε + 2 * ε * M ≤ 20 * ε := by
      dsimp [M]
      nlinarith [mul_le_mul_of_nonneg_right he h₀]
    nlinarith only [H, h, hadd, norm_sub_norm_le (q x x) (p x x), hd x x, hd y y,
      mul_le_mul_of_nonneg_right hc (add_nonneg (sq_nonneg ‖x‖) (sq_nonneg ‖y‖)),
      mul_nonneg (mul_nonneg h₀ hM) (sq_nonneg ‖y‖)]
  · intro x y
    have leaf (a : A) : WordBound ε 0 ‖a‖ a a := ⟨le_rfl, le_rfl, by simp⟩
    have join := @wordMul A _ _ ε M h₀ hM p q hp hq hd
    have xx := join (leaf x) (leaf x)
    have left := (join (join xx (leaf y)) (leaf x)).error_le
    have right := (join xx (join (leaf y) (leaf x))).error_le
    have old : ‖p (p (p x x) y) x - p (p x x) (p y x)‖ ≤
        (9 / 8) ^ 3 * (ε * ‖x‖ ^ 3 * ‖y‖) := by
      simp only [p, LinearMap.smul_apply, map_smul, ← smul_sub, norm_smul, norm_norm]
      grw [hA.jordan, he, he, he]
      ring_nf
      exact le_rfl
    have tri := dist_triangle4 (q (q (q x x) y) x) (p (p (p x x) y) x)
      (p (p x x) (p y x)) (q (q x x) (q y x))
    simp only [dist_eq_norm] at tri
    rw [norm_sub_rev (p (p x x) (p y x))] at tri
    dsimp [M] at left right
    nlinarith only [tri, left, right, old,
      mul_nonneg (mul_nonneg h₀ (pow_nonneg (norm_nonneg x) 3)) (norm_nonneg y)]

/-- Dictionary comparison from the old coordinates to the normalized ones (t2-class-unit QED).
Division by the unit norm represents the identity into the primed norm. -/
theorem normalizeIncl {m : Product A} {e : A} {ε : ℝ} (ha : IsNormApproxJB ε m e)
    (hs : ε ≤ unitRadius) :
    IsApproxIncl (2 * ε) (fun x y ↦ m x y) e (fun x y ↦ workingMul m e x y) (workingUnit e)
      (‖e‖⁻¹ • (LinearMap.id : Module.End ℝ A)) := by
  have h₀ := (abs_nonneg _).trans ha.norm_unit
  have hp := unitNormPos ha hs
  obtain ⟨hl, hr⟩ := abs_le.mp ha.norm_unit
  have hs' : ε ≤ 1 / 8 := hs
  have hi : ‖e‖⁻¹ ≤ 8 / 7 := (inv_le_comm₀ hp (by norm_num)).2 (by norm_num; linarith)
  have invLow : 1 - 2 * ε ≤ ‖e‖⁻¹ := by
    rw [← one_div, le_div_iff₀ hp]
    nlinarith [mul_le_mul_of_nonneg_right (show (7 : ℝ) / 8 ≤ ‖e‖ by linarith) h₀]
  have invHigh : ‖e‖⁻¹ ≤ 1 + 2 * ε := by
    rw [← one_div, div_le_iff₀ hp]
    nlinarith [mul_le_mul_of_nonneg_right (show (7 : ℝ) / 8 ≤ ‖e‖ by linarith) h₀]
  refine ⟨rfl, fun x ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_⟩
  · simpa [norm_smul] using mul_le_mul_of_nonneg_right invLow (norm_nonneg x)
  · simpa [norm_smul] using mul_le_mul_of_nonneg_right invHigh (norm_nonneg x)
  · change ‖‖e‖ • unitalize m e (‖e‖⁻¹ • x) (‖e‖⁻¹ • y) - ‖e‖⁻¹ • m x y‖ ≤ _
    simp only [map_smul, LinearMap.smul_apply, smul_inv_smul₀ hp.ne', ← smul_sub, norm_smul,
      norm_inv, norm_norm]
    obtain ⟨hb, hd⟩ := unitalizeBounds ha hs x y
    calc
      _ ≤ (8 / 7) * (ε * (9 / 7 * (‖x‖ * ‖y‖))) := by grw [hd, hb, hi]
      _ ≤ _ := by nlinarith [mul_nonneg (mul_nonneg h₀ (norm_nonneg x)) (norm_nonneg y)]

end AlmostIdempotent.N2
