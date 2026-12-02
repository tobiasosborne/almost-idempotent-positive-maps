/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Support
public import AlmostIdempotent.Structure.ColumnCompression.Adapted

/-!
# Projection loss of the column polynomial

Approximate each letter by a vector of the enlarged corner, then multiply there. This uses
the norm of the corner projection only on the final difference.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- A corner witness bounds both the raw and corrected vectors and their difference. -/
private def Near (S : Finset (Fin r)) (x : A) (N E : ℝ) : Prop :=
  ‖x‖ ≤ N ∧ ∃ y : d.B S, ‖y‖ ≤ N ∧ ‖x - (y : A)‖ ≤ E

variable {d}

/-- Add the corner representatives and their approximation errors. -/
private theorem Near.add {S : Finset (Fin r)} {x y : A} {N M E F : ℝ}
    (hx : Near d S x N E) (hy : Near d S y M F) : Near d S (x + y) (N + M) (E + F) := by
  obtain ⟨hn, a, ha, he⟩ := hx
  obtain ⟨hm, b, hb, hf⟩ := hy
  refine ⟨(norm_add_le ..).trans (add_le_add hn hm), a + b,
    (norm_add_le ..).trans (add_le_add ha hb), ?_⟩
  change ‖x + y - (a + b : A)‖ ≤ _
  rw [show x + y - ((a : A) + b) = (x - a) + (y - b) by abel]
  exact (norm_add_le ..).trans (add_le_add he hf)

/-- Rescale a corner representative and its error bound. -/
private theorem Near.smul {S : Finset (Fin r)} {x : A} {N E : ℝ}
    (hx : Near d S x N E) (u : ℝ) : Near d S (u • x) (|u| * N) (|u| * E) := by
  obtain ⟨hn, a, ha, he⟩ := hx
  refine ⟨?_, u • a, ?_, ?_⟩
  · rw [norm_smul, Real.norm_eq_abs]
    gcongr
  · rw [norm_smul, Real.norm_eq_abs]
    gcongr
  · change ‖u • x - u • (a : A)‖ ≤ _
    rw [← smul_sub, norm_smul, Real.norm_eq_abs]
    gcongr

/-- Multiply the representatives in the corner and charge the two input errors. -/
private theorem Near.mul {S : Finset (Fin r)} (hs : S.Nonempty) {x y : A} {N M E F : ℝ}
    (hx : Near d S x N E) (hy : Near d S y M F) :
    Near d S (m x y) (2 * N * M) (2 * E * M + 2 * N * F + grid h * N * M) := by
  obtain ⟨hn, a, ha, he⟩ := hx
  obtain ⟨hm, b, hb, hf⟩ := hy
  have H := anchorBounds d
  have hN := (norm_nonneg x).trans hn
  have hM := (norm_nonneg y).trans hm
  have hE := (norm_nonneg _).trans he
  have hF := (norm_nonneg _).trans hf
  have h₀ := H.nonneg
  have hl : 1 + h ≤ 2 := by linarith [H.ambient]
  have hc : cornerD * h ≤ grid h := by linarith [H.corner]
  obtain ⟨halg, _, hcomp⟩ := cornerAlgebra d S hs
  have hv : 1 + cornerD * h ≤ 2 := by linarith [H.small]
  refine ⟨(d.algebra.norm_mul_le _ _).trans (by gcongr), d.diamond S a b,
    (halg.norm_mul_le _ _).trans (by gcongr), ?_⟩
  have hdiff : m x y - m a b = m (x - a) y + m a (y - b) := by simp [map_sub]
  have haA : ‖(a : A)‖ ≤ N := ha
  have hh : ‖m x y - m a b‖ ≤ 2 * E * M + 2 * N * F := by
    rw [hdiff]
    grw [norm_add_le, d.algebra.norm_mul_le, d.algebra.norm_mul_le, hl, he, hm, haA, hf]
  have hc' := hcomp a b
  rw [norm_sub_rev] at hc'
  exact (norm_sub_le_norm_sub_add_norm_sub _ (m a b) _).trans
    (add_le_add hh (hc'.trans (by gcongr)))

variable (d)

/-- Use the projection itself as a witness whenever its error is known. -/
private theorem near_of_project {S : Finset (Fin r)} (x : A) {N E : ℝ} (hn : ‖x‖ ≤ N)
    (he : ‖d.Q S x - x‖ ≤ E) : Near d S x (N + E) E :=
  ⟨by linarith [(norm_nonneg _).trans he], (d.Q S).rangeRestrict x,
    by change ‖d.Q S x‖ ≤ _; linarith [norm_le_norm_sub_add (d.Q S x) x],
    by rwa [norm_sub_rev]⟩

/-- Increase either bound on an existing corner representative. -/
private theorem Near.mono {S : Finset (Fin r)} {x : A} {N E N' E' : ℝ}
    (hx : Near d S x N E) (hn : N ≤ N') (he : E ≤ E') : Near d S x N' E' := by
  obtain ⟨h, a, ha, h'⟩ := hx
  exact ⟨h.trans hn, a, ha.trans hn, h'.trans he⟩

/-- Use the enlarged projection to approximate a vector of the old corner. -/
private theorem nearOld {S : Finset (Fin r)} {j : Fin r} (hj : j ∉ S) (y : d.B S)
    {M : ℝ} (hM : ‖y‖ ≤ M) : Near d (insert j S) (y : A) (2 * M) (grid h * M) := by
  have H := anchorBounds d
  have hh := near_of_project d (y : A) hM (projectOld d S hj y)
  apply Near.mono d hh
  · have hh' : grid h * ‖y‖ ≤ 1 * M := mul_le_mul (by linarith [H.small]) hM
      (norm_nonneg _) zero_le_one
    linarith
  · exact mul_le_mul_of_nonneg_left hM H.nonneg

/-- The last diagonal atom is nearly fixed by the enlarged projection. -/
private theorem nearAtom (S : Finset (Fin r)) (j : Fin r) :
    Near d (insert j S) (d.p {j}) 3 (grid h) := by
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have h₁ := projection_sub d (insert j S) (d.p {j})
  have h₂ := partialSum_mul_atom d (insert j S) j (Finset.mem_insert_self _ _)
  have hn := partialSum_norm d {j}
  grw [h₂, hn] at h₁
  have he : ‖d.Q (insert j S) (d.p {j}) - d.p {j}‖ ≤ grid h := by linarith only [h₁, hs₀]
  exact Near.mono d (near_of_project d _ hn he) (by linarith only [H.small]) le_rfl

/-- A unit link has a corner representative with error at most the grid scale. -/
private theorem nearLink {S : Finset (Fin r)} {i j : Fin r} (hi : i ∈ S) (hj : j ∉ S)
    (link : d.E {i} {j}) (hl : ‖link‖ = 1) : Near d (insert j S) (link : A) 2 (grid h) := by
  have hh := projectLink d S hi hj link
  rw [hl, mul_one] at hh
  exact Near.mono d (near_of_project d (link : A) (show ‖(link : A)‖ ≤ 1 from hl.le) hh)
    (by linarith only [(anchorBounds d).small]) le_rfl

/-- Raw bounds and projection loss from estimates on the four source coefficients. -/
theorem columnPolynomialProjection (S : Finset (Fin r)) (i j : Fin r) (hi : i ∈ S) (hj : j ∉ S)
    (link : d.E {i} {j}) (hl : ‖link‖ = 1) (x z a b : d.B S) (μ R : ℝ)
    (hx : ‖x‖ ≤ 8 * R) (hz : ‖z‖ ≤ 20 * R) (ha : ‖a‖ ≤ 20 * R) (hb : ‖b‖ ≤ 2)
    (hμ : |μ| ≤ 3 * R) :
    let T := columnValue (d.B S).subtype x z a b μ (d.p {j}) link m
    ‖T‖ ≤ 8000 * R ∧ ‖d.Q (insert j S) T - T‖ ≤ 2 * 10 ^ 15 * grid h * R := by
  let L := insert j S
  have hL : L.Nonempty := Finset.insert_nonempty ..
  let s := grid h
  have H := anchorBounds d
  have hs : 0 ≤ s := H.nonneg
  have hR : 0 ≤ R := by linarith [norm_nonneg x]
  let q := d.p {j}
  have old (y : d.B S) (M : ℝ) (hM : ‖y‖ ≤ M) := nearOld d hj y hM
  have hq := nearAtom d S j
  have ht := nearLink d hi hj link hl
  have Hx := old x _ hx
  have Hz := (old z _ hz).mul hL ht
  have Hb := (old b _ hb).mul hL ((old a _ ha).mul hL ht)
  let T := columnValue (d.B S).subtype x z a b μ q link m
  have hw := ((Hx.add (hq.smul μ)).add (Hz.smul 2)).add (Hb.smul 4)
  have he : Near d L T (8000 * R) (10 ^ 6 * s * R) := by
    apply Near.mono d hw
    · norm_num
      linarith
    · norm_num
      nlinarith [mul_le_mul_of_nonneg_right hμ hs, mul_nonneg hs hR]
  obtain ⟨hn, v, _, hv⟩ := he
  have hf := idempotentFixed _ (cornerProjection d L).1 v
  have hh := (cornerProjection d L).2.2.1 (T - v)
  rw [map_sub, hf, projectionBound] at hh
  refine ⟨hn, (norm_sub_le_norm_sub_add_norm_sub _ (v : A) _).trans ?_⟩
  grw [hh, hv, norm_sub_rev (v : A), hv]
  nlinarith [mul_nonneg hs hR]

end AlmostIdempotent.N2
