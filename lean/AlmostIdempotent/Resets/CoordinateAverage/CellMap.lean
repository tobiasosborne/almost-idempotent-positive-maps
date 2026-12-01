/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage.BasisBounds
public import AlmostIdempotent.Resets.CoordinateAverage.CellEvaluation

/-!
# The polynomial map on a local coordinate algebra

## Implementation notes

The preliminary map sends each cell indicator to its corrected cardinal
polynomial. Centering at one source coordinate makes the map exactly unital
and costs at most a factor two per argument in the table estimates.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {r : ℕ} {f : Diag r →ₗ[ℝ] A} {η d : ℝ}

/-- The preliminary polynomial map, with upper estimates before unit correction. -/
private theorem polynomialMap (H : PowerInput m e η) (hd : 0 ≤ d) (hu : f 1 = e)
    (hf : ∀ x, ‖f x‖ ≤ 5 * ‖x‖)
    (hm : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ d * ‖x‖ * ‖y‖) (hr : r ≤ 8) :
    ∃ w : Diag r →ₗ[ℝ] A, (∀ x, ‖w x - f x‖ ≤ 10 ^ 46 * d * ‖x‖) ∧
      (∀ x y, ‖m (w x) (w y) - w (x * y)‖ ≤ 10 ^ 210 * (d ^ 2 + η) * ‖x‖ * ‖y‖) ∧
      ∀ x y z, ‖m (w x) (m (w y) z) - m (w y) (m (w x) z)‖ ≤
        10 ^ 210 * η * ‖x‖ * ‖y‖ * ‖z‖ := by
  let I := Fin.castLE hr
  let t := cellNode ∘ I
  have ht : ‖t‖ ≤ 1 / 20 := (pi_norm_le_iff_of_nonneg (by norm_num)).2 fun i ↦ cellNode_bound _
  have hsmall : ‖f t‖ ≤ 1 / 4 := by linarith [hf t]
  let V := polyValue m e (f t)
  let a := fun i ↦ V (cellHermite (I i))
  let b := Pi.basisFun ℝ (Fin r)
  let w := b.constr ℝ a
  have hw (i : Fin r) : w (b i) = a i := b.constr_basis ℝ a i
  have hi {i j : Fin r} : I i = I j ↔ i = j := by simp [I]
  have hη := H.nonneg
  refine ⟨w, fun x ↦ ?_, fun x y ↦ ?_, fun x y z ↦ ?_⟩
  · have hraw (i : Fin r) : ‖(w - f) (b i)‖ ≤ 2 * d * 10 ^ 43 := by
      have h := cellPoly_compare H hd hu hm (ht.trans (by norm_num)) hsmall (cellHermite (I i))
      have he : (fun k ↦ (cellHermite (I i)).eval (t k)) = b i := by
        ext k
        simp [b, Pi.single_apply, t, cellHermite_eval, hi, eq_comm]
      rw [he] at h
      rw [LinearMap.sub_apply, hw]
      exact h.trans (mul_le_mul_of_nonneg_left (cellHermite_bounds _).2 (by positivity))
    have hh := cellBasis_bound hr (w - f) (by positivity) hraw x
    change ‖w x - f x‖ ≤ _ at hh
    linarith [mul_nonneg hd (norm_nonneg x)]
  · let B := m.compl₁₂ w w - (LinearMap.mul ℝ (Diag r)).compr₂ w
    have hraw (i j : Fin r) : ‖B (b i) (b j)‖ ≤ 10 ^ 200 * (d ^ 2 + η) := by
      change ‖m (w (b i)) (w (b j)) - w (b i * b j)‖ ≤ _
      have hmul : b i * b j = if i = j then b i else 0 := by
        ext k
        by_cases hij : i = j <;> by_cases hik : i = k <;> by_cases hjk : j = k <;>
          simp_all [b, eq_comm]
      simp only [hmul, apply_ite w, map_zero, hw]
      simpa only [hi] using cellTable_bound H hd hu hm I (I i) (I j) hsmall
    have hh := cellTable_norm hr B (by positivity) hraw x y
    change ‖m (w x) (w y) - w (x * y)‖ ≤ _ at hh
    linarith [mul_nonneg (mul_nonneg (add_nonneg (sq_nonneg d) hη) (norm_nonneg x)) (norm_nonneg y)]
  · let L (s : Diag r) : Diag r →ₗ[ℝ] A :=
      (m.flip (m (w s) z)).comp w - (m (w s)).comp ((m.flip z).comp w)
    have ha (i j : Fin r) : ‖L (b j) (b i)‖ ≤ 10 ^ 180 * η * ‖z‖ := by
      change ‖m (w (b i)) (m (w (b j)) z) - m (w (b j)) (m (w (b i)) z)‖ ≤ _
      rw [hw, hw]
      apply (polyValue_comm H hsmall (cellHermite (I i)) (cellHermite (I j)) z).trans
      calc
        _ ≤ 100 ^ 42 * η * ‖z‖ * 10 ^ 43 * 10 ^ 43 := by
          unfold powerGrowth
          gcongr <;> first
          | (solve | norm_num)
          | exact coefficientSum_nonneg _
          | exact (cellHermite_bounds _).2
          | exact Nat.add_le_add (cellHermite_bounds _).1 (cellHermite_bounds _).1
        _ ≤ _ := by nlinarith [mul_nonneg hη (norm_nonneg z)]
    let K (s : Diag r) : Diag r →ₗ[ℝ] A := -L s
    have hj (j : Fin r) := cellBasis_bound hr (L (b j)) (by positivity) (fun i ↦ ha i j) x
    have hx (j : Fin r) : ‖K x (b j)‖ ≤ 8 * (10 ^ 180 * η * ‖z‖) * ‖x‖ := by
      change ‖-(m (w (b j)) (m (w x) z) - m (w x) (m (w (b j)) z))‖ ≤ _
      rw [neg_sub]
      exact hj j
    have hh := cellBasis_bound hr (K x) (by positivity) hx y
    change ‖-(m (w y) (m (w x) z) - m (w x) (m (w y) z))‖ ≤ _ at hh
    rw [neg_sub] at hh
    linarith [mul_nonneg (mul_nonneg (mul_nonneg hη (norm_nonneg x)) (norm_nonneg y))
      (norm_nonneg z)]

/-- Unit correction of the polynomial cell map by centering at one coordinate. -/
theorem unitalPolynomialMap (H : PowerInput m e η) (hd : 0 ≤ d) (hu : f 1 = e)
    (hf : ∀ x, ‖f x‖ ≤ 5 * ‖x‖)
    (hm : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ d * ‖x‖ * ‖y‖) (hr : r ≤ 8) :
    ∃ g : Diag r →ₗ[ℝ] A, g 1 = e ∧ (∀ x, ‖g x - f x‖ ≤ cellMove * d * ‖x‖) ∧
      (∀ x y, ‖m (g x) (g y) - g (x * y)‖ ≤ cellDefect * (d ^ 2 + η) * ‖x‖ * ‖y‖) ∧
      ∀ x y z, ‖m (g x) (m (g y) z) - m (g y) (m (g x) z)‖ ≤
        cellDefect * η * ‖x‖ * ‖y‖ * ‖z‖ := by
  obtain ⟨w, hw, hprod, hcomm⟩ := polynomialMap H hd hu hf hm hr
  cases r with
  | zero =>
    refine ⟨f, hu, fun x ↦ ?_, fun x y ↦ ?_, fun x y z ↦ ?_⟩ <;>
      rw [Subsingleton.elim x 0] <;> simp only [map_zero, zero_mul, mul_zero, norm_zero,
        LinearMap.zero_apply, sub_self, le_refl]
  | succ r =>
    let b : Fin (r + 1) := 0
    let c : Module.End ℝ (Diag (r + 1)) := LinearMap.id - (LinearMap.proj b).smulRight 1
    let g := w.comp c + (LinearMap.proj b).smulRight e
    have hc (x : Diag (r + 1)) : c x = x - x b • 1 := rfl
    have hg (x : Diag (r + 1)) : g x = w (c x) + x b • e := rfl
    have hnorm (x : Diag (r + 1)) : ‖c x‖ ≤ 2 * ‖x‖ := by
      rw [hc]
      apply (norm_sub_le ..).trans
      rw [norm_smul, norm_one, mul_one]
      linarith [norm_le_pi_norm x b]
    have hη := H.nonneg
    have hunit : ∀ z, m e z = z := H.unit
    refine ⟨g, ?_, fun x ↦ ?_, fun x y ↦ ?_, fun x y z ↦ ?_⟩
    · simp [hg, hc]
    · have hfx : f x = f (c x) + x b • e := by simp [hc, hu]
      rw [hg, hfx, add_sub_add_right_eq_sub]
      apply (hw _).trans
      calc
        _ ≤ 10 ^ 46 * d * (2 * ‖x‖) := by gcongr; exact hnorm x
        _ ≤ _ := by unfold cellMove; linarith [mul_nonneg hd (norm_nonneg x)]
    · have he : c (x * y) = c x * c y + x b • c y + y b • c x := by
        ext k
        simp [hc, Pi.smul_apply, smul_eq_mul]
        ring
      rw [hg, hg, hg, he]
      simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_add,
        hunit, H.comm (w (c x)) e, smul_smul, Pi.mul_apply]
      rw [mul_comm (y b) (x b)]
      convert (hprod (c x) (c y)).trans ?_ using 2 <;> abel_nf
      calc
        _ ≤ 10 ^ 210 * (d ^ 2 + η) * (2 * ‖x‖) * (2 * ‖y‖) := by gcongr <;> exact hnorm _
        _ ≤ _ := by unfold cellDefect; linarith
          [mul_nonneg (mul_nonneg (add_nonneg (sq_nonneg d) hη) (norm_nonneg x)) (norm_nonneg y)]
    · rw [hg, hg]
      simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_add,
        hunit, smul_smul]
      convert (hcomm (c x) (c y) z).trans ?_ using 2 <;> try (rw [mul_comm (y b) (x b)]; abel)
      calc
        _ ≤ 10 ^ 210 * η * (2 * ‖x‖) * (2 * ‖y‖) * ‖z‖ := by gcongr <;> exact hnorm _
        _ ≤ _ := by unfold cellDefect; linarith
          [mul_nonneg (mul_nonneg (mul_nonneg hη (norm_nonneg x)) (norm_nonneg y)) (norm_nonneg z)]

end AlmostIdempotent.N2
