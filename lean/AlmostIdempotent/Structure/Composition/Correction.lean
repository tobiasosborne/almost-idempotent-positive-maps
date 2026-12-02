/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Composition.Polar
public import AlmostIdempotent.Structure.Composition.Anticommutation
public import AlmostIdempotent.Approx.EffectiveConstants

/-!
# Correction of the normalized Clifford generators

First impose skew-adjointness and the old anticommutation relations. Polar
correction of a skew-adjoint operator preserves all these relations.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Clifford

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

/-- Polar correction preserves skewness and every anticommutation relation. -/
theorem polar_skew (S : V →L[ℝ] V) (hs : star S = -S) {r : ℝ} (hr : 0 ≤ r) (hr₁ : r < 1)
    (hS : ∀ x, ‖x‖ = 1 → |‖S x‖ - 1| ≤ r) :
    ∃ J : V →L[ℝ] V, Generator J ∧ ‖J - S‖ ≤ r ∧
      ∀ L, L * S = -(S * L) → L * J = -(J * L) := by
  obtain ⟨K, hK, hc, hnorm, hdiff⟩ := exists_polar_clm S hr hr₁ hS
  have hsk : Commute S K := hc _ (by
    rw [hs, neg_mul]
    exact ((Commute.refl S).mul_right (Commute.refl S)).neg_right)
  have hsa : star (S * K) = -(S * K) := by rw [star_mul, hK.star_eq, hs, mul_neg, hsk.eq]
  have hsq : star (S * K) * (S * K) = 1 := (S * K).norm_map_iff_adjoint_comp_self.mp hnorm
  rw [hsa, neg_mul] at hsq
  refine ⟨S * K, ⟨hsa, neg_eq_iff_eq_neg.mp hsq, ?_⟩, hdiff, ?_⟩
  · exact ContinuousLinearMap.opNorm_le_bound _ zero_le_one fun x ↦ by rw [hnorm, one_mul]
  · intro L hl
    have hlk : Commute L K := hc L (by
      change L * (star S * S) = star S * S * L
      simp only [hs, neg_mul, mul_neg]
      rw [← mul_assoc L, hl, neg_mul, mul_assoc S L, hl, mul_neg, neg_neg, mul_assoc])
    rw [← mul_assoc L, hl, neg_mul, mul_assoc S, hlk.eq, ← mul_assoc]

/-- The anticommutator norm is stable under a change of either generator. -/
private theorem anti_perturb {R : Type*} [NormedRing R] (P X A Y : R) :
    ‖P * X + X * P‖ ≤ ‖A * Y + Y * A‖ + 2 * ‖P - A‖ * ‖Y‖ + 2 * ‖P‖ * ‖X - Y‖ := by
  let D := P - A
  let E := X - Y
  have hid : P * X + X * P = A * Y + Y * A + (D * Y + Y * D) + (P * E + E * P) := by
    dsimp [D, E]; noncomm_ring
  rw [hid]
  have h₁ := (norm_add_le (D * Y) (Y * D)).trans (add_le_add (norm_mul_le ..) (norm_mul_le ..))
  have h₂ := (norm_add_le (P * E) (E * P)).trans (add_le_add (norm_mul_le ..) (norm_mul_le ..))
  have h₃ := norm_add_le (A * Y + Y * A) (D * Y + Y * D)
  have h₄ := norm_add_le (A * Y + Y * A + (D * Y + Y * D)) (P * E + E * P)
  dsimp only [D, E] at *
  linarith

/-- Add one new multiplier when all old generators have already been corrected to
within the previous induction radius. -/
theorem correct_next (l : List (V →L[ℝ] V)) (A : V →L[ℝ] V) {u v : ℝ}
    (hu : 0 ≤ u) (hv : 100 * u ≤ v) (hs : 14 * v + u < 1 / 2) (hl : l.length ≤ 6)
    (hg : ∀ J ∈ l, Generator J) (hp : l.Pairwise fun I J ↦ I * J = -(J * I))
    (hsk : ‖A + star A‖ ≤ 6 * u) (hnear : ∀ x, ‖x‖ = 1 → |‖A x‖ - 1| ≤ u)
    (hanti : ∀ J ∈ l, ‖J * A + A * J‖ ≤ 26 * u + 4 * v) :
    ∃ J : V →L[ℝ] V, Generator J ∧ ‖J - A‖ ≤ 100 * v ∧
      ∀ I ∈ l, I * J = -(J * I) := by
  let X := (1 / 2 : ℝ) • (A - star A)
  have hX : star X = -X := by simp [X, ← smul_neg]
  have hx : ‖X - A‖ ≤ 3 * u := by
    have hh : X - A = (-1 / 2 : ℝ) • (A + star A) := by dsimp [X]; module
    rw [hh, norm_smul]
    norm_num
    linarith
  have ha (J) (hj : J ∈ l) : ‖J * X + X * J‖ ≤ 32 * u + 4 * v := by
    apply (anti_perturb J X J A).trans
    simp only [sub_self, norm_zero, mul_zero, zero_mul, add_zero]
    have hn := (hg J hj).norm_le
    linarith [hanti J hj, mul_le_mul hn hx (norm_nonneg _) zero_le_one]
  let S := impose l X
  have hs₀ : ‖S - A‖ ≤ 14 * v := by
    apply (norm_sub_le_norm_sub_add_norm_sub S X A).trans
    have hh := impose_move l X hg ha
    have hl' : (l.length : ℝ) ≤ 6 := by exact_mod_cast hl
    have hr : 0 ≤ (32 * u + 4 * v) / 2 := by linarith
    linarith [mul_le_mul_of_nonneg_right hl' hr]
  have hss (x : V) (hx : ‖x‖ = 1) : |‖S x‖ - 1| ≤ 14 * v + u := by
    have hsub : ‖S x - A x‖ ≤ 14 * v := by
      simpa [hx] using ((S - A).le_opNorm x).trans
        (mul_le_mul_of_nonneg_right hs₀ (norm_nonneg x))
    exact (abs_sub_le (‖S x‖) (‖A x‖) 1).trans
      (add_le_add ((abs_norm_sub_norm_le ..).trans hsub) (hnear x hx))
  obtain ⟨J, hj, hmove, hrel⟩ := polar_skew S (impose_skew l X hg hX) (by linarith)
    (by linarith) hss
  refine ⟨J, hj, (norm_sub_le_norm_sub_add_norm_sub J S A).trans (by linarith), ?_⟩
  exact fun I hi ↦ hrel I (impose_anti l X hg hp I hi)

/-- The induction hypothesis refers only to the corrected prefix; entries outside the
prefix may be filled arbitrarily. -/
private def CorrectedPrefix {R : Type*} [NormedRing R] [StarRing R] {n : ℕ}
    (A J : Fin n → R) (k : ℕ) (u : ℝ) : Prop :=
  (∀ i, i.val < k → Generator (J i) ∧ ‖J i - A i‖ ≤ 100 ^ (k + 1) * u) ∧
  ∀ i j, i < j → j.val < k → J i * J j = -(J j * J i)

/-- Correct at most seven normalized generators, retaining the already corrected
prefix exactly at every extension. -/
theorem correct_generators {n : ℕ} (hn : n ≤ 7) (A : Fin n → V →L[ℝ] V)
    {u : ℝ} (hu : 0 ≤ u) (hs : polarSmall * u + u < 1 / 2)
    (hsk : ∀ i, ‖A i + star (A i)‖ ≤ 6 * u) (hnorm : ∀ i, ‖A i‖ ≤ 2)
    (hnear : ∀ i x, ‖x‖ = 1 → |‖A i x‖ - 1| ≤ u)
    (hanti : ∀ i j, i < j → ‖A i * A j + A j * A i‖ ≤ 26 * u) :
    ∃ J : Fin n → V →L[ℝ] V, (∀ i, Generator (J i) ∧ ‖J i - A i‖ ≤ 10 ^ 16 * u) ∧
      ∀ i j, i < j → J i * J j = -(J j * J i) := by
  classical
  have step (k : ℕ) (hk : k ≤ n) : ∃ J, CorrectedPrefix A J k u := by
    induction k with
    | zero => exact ⟨A, by simp [CorrectedPrefix]⟩
    | succ k ih =>
      let a : Fin n := ⟨k, hk⟩
      obtain ⟨J, hgen, hrel⟩ := ih (by omega)
      let emb (i : Fin k) : Fin n := ⟨i.val, by omega⟩
      let l := List.ofFn (fun i ↦ J (emb i))
      let v := (100 : ℝ) ^ (k + 1) * u
      have hlen : l.length ≤ 6 := by simp only [l, List.length_ofFn]; omega
      have hv : 100 * u ≤ v := by
        dsimp [v]
        gcongr
        calc
          (100 : ℝ) = 100 ^ 1 := (pow_one _).symm
          _ ≤ 100 ^ (k + 1) := pow_le_pow_right₀ (by norm_num) (by omega)
      have hvs : 14 * v + u < 1 / 2 := by
        apply lt_of_le_of_lt _ hs
        unfold v polarSmall
        rw [← mul_assoc]
        apply add_le_add _ le_rfl
        apply mul_le_mul_of_nonneg_right _ hu
        apply mul_le_mul_of_nonneg_left _ (by norm_num)
        exact pow_le_pow_right₀ (by norm_num) (by omega)
      have hg (K) (hK : K ∈ l) : Generator K := by
        obtain ⟨i, rfl⟩ := List.mem_ofFn.mp hK
        exact (hgen (emb i) i.isLt).1
      have hp : l.Pairwise fun I J ↦ I * J = -(J * I) :=
        List.pairwise_ofFn.mpr fun {i j} hij ↦ hrel (emb i) (emb j) hij j.isLt
      have ha (K) (hK : K ∈ l) : ‖K * A a + A a * K‖ ≤ 26 * u + 4 * v := by
        obtain ⟨i, rfl⟩ := List.mem_ofFn.mp hK
        let j := emb i
        have hdist : ‖J j - A j‖ ≤ v := (hgen j i.isLt).2
        have hh := anti_perturb (J j) (A a) (A j) (A a)
        simp only [sub_self, norm_zero, mul_zero, add_zero] at hh
        have h := mul_le_mul hdist (hnorm a) (norm_nonneg _) (by dsimp [v]; positivity)
        linarith [hanti j a i.isLt]
      obtain ⟨K, hK, hd, hc⟩ := correct_next l (A a) hu hv hvs hlen hg hp
        (hsk a) (hnear a) ha
      let J' (i : Fin n) := if i = a then K else J i
      have he : 100 * v = 100 ^ (k + 1 + 1) * u := by simp [v, pow_succ]; ring
      refine ⟨J', ?_, ?_⟩
      · intro i hi
        by_cases heq : i = a
        · simpa [J', heq, ← he] using And.intro hK hd
        · have hi' : i.val < k := by
            have : i.val ≠ k := fun he ↦ heq (Fin.ext he)
            omega
          obtain ⟨hg', hd'⟩ := hgen i hi'
          simp only [J', ite_false, heq]
          exact ⟨hg', hd'.trans (by rw [← he]; change v ≤ 100 * v; linarith)⟩
      · intro i j hij hj
        have hi : i.val < k := by change i.val < j.val at hij; omega
        have hia : i ≠ a := fun h ↦ hi.ne (congrArg Fin.val h)
        by_cases heq : j = a
        · have hmem : J i ∈ l := List.mem_ofFn.mpr ⟨⟨i.val, hi⟩, rfl⟩
          simpa [J', hia, heq] using hc _ hmem
        · have hj' : j.val < k := by
            have : j.val ≠ k := fun he ↦ heq (Fin.ext he)
            omega
          simpa [J', hia, heq] using hrel i j hij hj'
  obtain ⟨J, hg, hp⟩ := step n le_rfl
  refine ⟨J, fun i ↦ ⟨(hg i i.isLt).1, (hg i i.isLt).2.trans ?_⟩,
    fun i j hij ↦ hp i j hij j.isLt⟩
  apply mul_le_mul_of_nonneg_right _ hu
  calc
    (100 : ℝ) ^ (n + 1) ≤ 100 ^ 8 := pow_le_pow_right₀ (by norm_num) (by omega)
    _ = _ := by norm_num

end AlmostIdempotent.N2.Clifford
