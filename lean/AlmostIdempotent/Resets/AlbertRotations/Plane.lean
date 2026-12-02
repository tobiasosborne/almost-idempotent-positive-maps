/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Edges
public import AlmostIdempotent.Resets.AlbertRotations.Flow
import Mathlib.Tactic.Module
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

/-!
# Rotation of a frame atom in a principal pair

## Implementation notes

The commutator fixes the sum of the two atoms. Their difference and a unit
edge form a generator plane, so moving either atom needs only one exponential.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open NormedSpace

/-- The exponential fixes the kernel of its generator. -/
theorem albertFlow_fixed (E : Albert →L[ℝ] Albert) {x : Albert} (hx : E x = 0) (t : ℝ) :
    exp (t • E) x = x := by
  let F (s : ℝ) := exp (s • E) x
  have d (s : ℝ) : HasDerivAt F 0 s := by
    simpa [F, hx] using (hasDerivAt_exp_smul_const E s).clm_apply (hasDerivAt_const s x)
  simpa [F] using is_const_of_deriv_eq_zero (fun s ↦ (d s).differentiableAt)
    (fun s ↦ (d s).deriv) t 0

/-- The exponential acts by the ordinary sine and cosine on a generator plane. -/
theorem albertFlow_plane (E : Albert →L[ℝ] Albert) (u v : Albert) (h₁ : E u = v)
    (h₂ : E v = -u) (t : ℝ) :
    exp (t • E) u = Real.cos t • u + Real.sin t • v := by
  let z (s : ℝ) := Real.cos s • u + Real.sin s • v
  have dz (s : ℝ) : HasDerivAt z (E (z s)) s := by
    simpa [z, h₁, h₂, add_comm, Pi.add_def] using! ((Real.hasDerivAt_cos s).smul_const u).add
      ((Real.hasDerivAt_sin s).smul_const v)
  let F (s : ℝ) := exp (-s • E) (z s)
  have dF (s : ℝ) : HasDerivAt F 0 s := by
    have d := (hasDerivAt_exp_smul_const E (-s)).scomp s (hasDerivAt_id s).neg
    simpa [F, Function.comp_def] using d.clm_apply (dz s)
  have h := is_const_of_deriv_eq_zero (fun s ↦ (dF s).differentiableAt) (fun s ↦ (dF s).deriv) t 0
  have k : exp (-t • E) (z t) = u := by simpa [F, z] using h
  exact (congrArg (fun x : Albert ↦ exp (t • E) x) k).symm.trans (albertFlow_cancel E t (z t))

/-- Each frame member is idempotent and distinct frame members annihilate one another. -/
theorem albertAtom_mul (i j : Fin 3) : albertAtom i * albertAtom j =
    if i = j then albertAtom i else 0 := by
  unfold albertAtom
  rw [← albertDiag_mul]
  split_ifs with h
  · subst j
    congr 1
    ext k
    by_cases h : k = i <;> simp [h]
  · rw [← map_zero albertDiag]
    congr 1
    ext k
    by_cases h' : k = i <;> simp_all [Pi.single_apply]

/-- The diagonal difference and the unit edge both have JB norm one. -/
theorem albertPair_norm (i j : Fin 3) (hij : i ≠ j) (c : Octonion) (hc : c.normSq = 1) :
    ‖albertAtom i - albertAtom j‖ = 1 ∧ ‖albertEdge i j c‖ = 1 := by
  let p := albertAtom i
  let q := albertAtom j
  have pp : p * p = p := by simp [p, albertAtom_mul]
  have qq : q * q = q := by simp [q, albertAtom_mul]
  have pq : p * q = 0 := by simp [p, q, albertAtom_mul, hij]
  have qp := (mul_comm q p).trans pq
  have sq : (p - q) * (p - q) = p + q := by simp [sub_mul, mul_sub, pp, qq, qp, pq]
  have idp : (p + q) * (p + q) = p + q := by simp [add_mul, mul_add, pp, qq, qp, pq]
  have nz : p + q ≠ 0 := by
    intro h
    have e := congrArg (fun z ↦ albertEntries z i) h
    simp [p, q, albertAtom, hij] at e
  have normsq (x : Albert) : ‖x * x‖ = ‖x‖ ^ 2 :=
    (HermMat.unitalJBLaws (𝕜 := Octonion) (n := 3)).norm_sq x
  have s := normsq (p + q)
  rw [idp] at s
  have hpos : 0 < ‖p + q‖ := norm_pos_iff.mpr nz
  have hn : ‖p + q‖ = 1 := by
    have hh : ‖p + q‖ * (‖p + q‖ - 1) = 0 := by nlinarith only [s]
    exact sub_eq_zero.mp ((mul_eq_zero.mp hh).resolve_left hpos.ne')
  have hu := normsq (p - q)
  rw [sq, hn] at hu
  have hw := normsq (albertEdge i j c)
  rw [albertEdge_sq i j hij, hc, one_smul, hn] at hw
  change ‖p - q‖ = 1 ∧ _
  have one (z : ℝ) (hz : 0 ≤ z) (hs : 1 = z ^ 2) : z = 1 :=
    (sq_eq_sq₀ hz zero_le_one).mp (hs.symm.trans (one_pow 2).symm)
  exact ⟨one _ (norm_nonneg _) hu, one _ (norm_nonneg _) hw⟩

/-- A principal-pair generator annihilates each atom outside its block. -/
theorem albertPair_fixed (i j k : Fin 3) (hik : i ≠ k) (hjk : j ≠ k) (c : Octonion) (t : ℝ) :
    let h := albertAtom i - albertAtom j
    let w := albertEdge i j c
    let E := albertProduct h * albertProduct w - albertProduct w * albertProduct h
    NormedSpace.exp (t • E) (albertAtom k) = albertAtom k := by
  apply albertFlow_fixed
  change (albertAtom i - albertAtom j) * (albertEdge i j c * albertAtom k) -
    albertEdge i j c * ((albertAtom i - albertAtom j) * albertAtom k) = 0
  have hk : albertAtom k * albertEdge i j c = 0 := by
    simpa [albertAtom, Pi.single_apply, hik, hjk, hik.symm, hjk.symm] using
      albertDiag_mul_edge (Pi.single k 1) i j c
  rw [mul_comm (albertEdge i j c), hk]
  simp [sub_mul, albertAtom_mul, hik, hjk]

/-- The generator on the principal block annihilates the atom sum and exchanges the
difference and negative edge as an infinitesimal rotation. -/
private theorem principalGenerator (i j : Fin 3) (hij : i ≠ j) (c : Octonion)
    (hc : c.normSq = 1) :
    let p := albertAtom i
    let q := albertAtom j
    let h := p - q
    let w := albertEdge i j c
    let E := albertProduct h * albertProduct w - albertProduct w * albertProduct h
    E h = -w ∧ E (-w) = -h ∧ E (p + q) = 0 := by
  intro p q h w E
  have pp : p * p = p := by simp [p, albertAtom_mul]
  have qq : q * q = q := by simp [q, albertAtom_mul]
  have pq : p * q = 0 := by simp [p, q, albertAtom_mul, hij]
  have qp : q * p = 0 := (mul_comm q p).trans pq
  have pw : p * w = (2⁻¹ : ℝ) • w := by
    simpa [p, albertAtom, w, Pi.single_apply, hij.symm] using
      albertDiag_mul_edge (Pi.single i 1) i j c
  have qw : q * w = (2⁻¹ : ℝ) • w := by
    simpa [q, albertAtom, w, Pi.single_apply, hij] using
      albertDiag_mul_edge (Pi.single j 1) i j c
  have ww : w * w = p + q := by simpa [w, hc] using albertEdge_sq i j hij c
  have hh : h * h = p + q := by simp [h, sub_mul, mul_sub, pp, qq, qp, pq]
  have hw : h * w = 0 := by simp [h, sub_mul, pw, qw]
  have sw : (p + q) * w = w := by rw [add_mul, pw, qw]; module
  have sh : (p + q) * h = h := by simp [h, mul_sub, add_mul, pp, qq, pq, qp]
  have Eeval (x : Albert) : E x = h * (w * x) - w * (h * x) := rfl
  have Eh : E h = -w := by rw [Eeval, mul_comm w h, hw, mul_zero, hh, mul_comm w, sw, zero_sub]
  have Ew : E (-w) = -h := by
    rw [map_neg, Eeval, ww, mul_comm h, sh, hw, mul_zero, sub_zero]
  have Es : E (p + q) = 0 := by rw [Eeval, mul_comm w, sw, mul_comm h (p + q), sh, mul_comm w h,
    sub_self]
  exact ⟨Eh, Ew, Es⟩

/-- Rotate the atom difference and a unit edge while fixing the sum of the two atoms. -/
theorem albertPairFlow (i j : Fin 3) (hij : i ≠ j) (c : Octonion) (hc : c.normSq = 1)
    (t : ℝ) :
    let p := albertAtom i
    let q := albertAtom j
    let h := p - q
    let w := albertEdge i j c
    let E := albertProduct h * albertProduct w - albertProduct w * albertProduct h
    NormedSpace.exp (t • E) p = (2⁻¹ : ℝ) • (p + q + (Real.cos t • h - Real.sin t • w)) := by
  dsimp only
  obtain ⟨Eh, Ew, Es⟩ := principalGenerator i j hij c hc
  generalize albertProduct (albertAtom i - albertAtom j) * albertProduct (albertEdge i j c) -
    albertProduct (albertEdge i j c) * albertProduct (albertAtom i - albertAtom j) = E
    at Eh Ew Es ⊢
  have decomp : albertAtom i = (2⁻¹ : ℝ) •
      ((albertAtom i + albertAtom j) + (albertAtom i - albertAtom j)) := by module
  conv_lhs => rw [decomp]
  rw [map_smul, map_add, albertFlow_fixed E Es, albertFlow_plane E _ _ Eh Ew]
  module

/-- The Peirce-zero projection for one diagonal atom. -/
noncomputable def albertCompress (k : Fin 3) (x : Albert) : Albert :=
  x - (3 : ℝ) • (albertAtom k * x) + (2 : ℝ) • (albertAtom k * (albertAtom k * x))

/-- The Peirce-zero projection deletes exactly the row and column of its frame member. -/
theorem albertCompress_val (k : Fin 3) (x : Albert) (i j : Fin 3) :
    (albertCompress k x).val i j = if i = k ∨ j = k then 0 else x.val i j := by
  simp only [albertCompress, albertAtom, HermMat.add_val, HermMat.sub_val, HermMat.smul_val,
    Matrix.add_apply, Matrix.sub_apply, Matrix.smul_apply, albertDiag_mul_val, Pi.single_apply]
  by_cases hi : i = k <;> by_cases hj : j = k <;> simp [hi, hj, eq_comm, smul_smul] <;> module

/-- A trace-one idempotent with zero diagonal entry already lies in the complementary block. -/
theorem albertCompress_eq_self {p : Albert} (hp : p * p = p) {k : Fin 3}
    (hk : albertEntries p k = 0) : albertCompress k p = p := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  rw [albertCompress_val]
  split_ifs with h
  · rcases h with hi | hj
    · subst i
      exact (albertRow_zero hp hk j).symm
    · subst j
      rw [← p.isHermitian.apply i k, albertRow_zero hp hk i, star_zero]
  · rfl

/-- An automorphism fixing the removed atom commutes with compression. -/
theorem albertCompress_map (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    {k : Fin 3} (hk : g (albertAtom k) = albertAtom k) (x : Albert) :
    g (albertCompress k x) = albertCompress k (g x) := by
  simp only [albertCompress, map_add, map_sub, map_smul, hg, hk]

/-- Normalize the possibly vanishing octonion edge, using the real unit at zero. -/
theorem albertEdge_direction (c : Octonion) :
    ∃ u : Octonion, u.normSq = 1 ∧ Real.sqrt c.normSq • u = c := by
  by_cases hc : c = 0
  · subst c
    exact ⟨1, by simp [Octonion.normSq], by simp [Octonion.normSq]⟩
  let r := Real.sqrt c.normSq
  have hr : r ^ 2 = c.normSq := Real.sq_sqrt
    (add_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg)
  have hn : r ≠ 0 := by
    intro h
    apply hc (octNormSq_eq_zero _)
    rw [← hr, h, zero_pow (by decide : 2 ≠ 0)]
  refine ⟨r⁻¹ • c, ?_, by rw [← show r = Real.sqrt c.normSq from rfl, smul_smul,
    mul_inv_cancel₀ hn, one_smul]⟩
  change Quaternion.normSq (r⁻¹ • c.fst) + Quaternion.normSq (r⁻¹ • c.snd) = 1
  rw [Quaternion.normSq_smul, Quaternion.normSq_smul, ← mul_add]
  change r⁻¹ ^ 2 * c.normSq = 1
  rw [← hr, ← mul_pow, inv_mul_cancel₀ hn, one_pow]

/-- On a trace-one two-by-two block the diagonal difference and twice the edge length
are the cosine and negative sine of a principal angle. -/
theorem albertPair_angle {a b q : ℝ} (ht : a + b = 1) (hq : q ^ 2 = a * b) :
    ∃ t : ℝ, |t| ≤ Real.pi ∧ Real.cos t = a - b ∧ Real.sin t = -(2 * q) := by
  let z : ℂ := ⟨a - b, -(2 * q)⟩
  have hz : ‖z‖ = 1 := by
    have h := Complex.sq_norm z
    rw [Complex.normSq_apply] at h
    change ‖z‖ ^ 2 = (a - b) * (a - b) + (-(2 * q)) * (-(2 * q)) at h
    nlinarith [norm_nonneg z, congrArg (· ^ 2) ht]
  have h0 : z ≠ 0 := fun h ↦ by simp [h] at hz
  exact ⟨z.arg, Complex.abs_arg_le_pi _, by simp [Complex.cos_arg h0, hz, z],
    by rw [Complex.sin_arg, hz, div_one]⟩

/-- The diagonal difference and twice the aligned edge form a vector of length equal to
the sum of the two diagonal entries. The angle works even for a zero block. -/
theorem albertPair_clear_angle {a b q : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hq : q ^ 2 = a * b) :
    ∃ t : ℝ, |t| ≤ Real.pi ∧ (a + b) * Real.cos t = a - b ∧
      (a + b) * Real.sin t = -(2 * q) := by
  by_cases hs : a + b = 0
  · have h₀ : a = 0 := by linarith
    have h₁ : b = 0 := by linarith
    have h₂ : q = 0 := by nlinarith
    exact ⟨0, by simp [Real.pi_pos.le], by simp [h₀, h₁], by simp [h₀, h₁, h₂]⟩
  let d := a + b
  have ht : a / d + b / d = 1 := by rw [← add_div]; exact div_self hs
  have hn : (q / d) ^ 2 = a / d * (b / d) := by rw [div_pow, hq, div_mul_div_comm, pow_two]
  obtain ⟨t, h, hc, hsin⟩ := albertPair_angle ht hn
  refine ⟨t, h, ?_, ?_⟩
  · change d * Real.cos t = _
    rw [hc]
    field_simp [show d ≠ 0 from hs]
  · change d * Real.sin t = _
    rw [hsin]
    field_simp [show d ≠ 0 from hs]

/-- The Peirce-zero projection is the sum of the two remaining diagonal entries and
their common edge. -/
theorem albertCompress_form (p : Albert) (i j k : Fin 3) (hij : i ≠ j) (hik : i ≠ k)
    (hjk : j ≠ k) : albertCompress k p =
      albertEntries p i • albertAtom i + albertEntries p j • albertAtom j +
        albertEdge i j (p.val i j) := by
  have re (n : Fin 3) : albertEntries p n • (1 : Octonion) = p.val n n :=
    (oct_eq_real_of_selfAdjoint (p.isHermitian.apply _ _)).symm
  have indices (n : Fin 3) : n = i ∨ n = j ∨ n = k := by omega
  apply HermMat.ext
  apply Matrix.ext
  intro l m
  rcases indices l with rfl | rfl | rfl <;> rcases indices m with rfl | rfl | rfl
  all_goals
    simp [albertCompress_val, albertAtom_val, albertEdge, hij, hik, hjk, hij.symm,
      p.isHermitian.apply, re]

/-- Rotate a frame atom to the normalized principal block of a trace-one idempotent.
A zero block satisfies the same formula without division. -/
theorem albertCompress_transport {p : Albert} (hp : p * p = p) (ht : ∑ l, albertEntries p l = 1)
    (i j k : Fin 3) (hij : i ≠ j) (hik : i ≠ k) (hjk : j ≠ k) :
    ∃ (c : Octonion) (t : ℝ), c.normSq = 1 ∧ |t| ≤ Real.pi ∧
      (albertEntries p i + albertEntries p j) •
        NormedSpace.exp (t • (albertProduct (albertAtom i - albertAtom j) *
          albertProduct (albertEdge i j c) - albertProduct (albertEdge i j c) *
          albertProduct (albertAtom i - albertAtom j))) (albertAtom i) = albertCompress k p := by
  let a := albertEntries p i
  let b := albertEntries p j
  let q := Real.sqrt (p.val i j).normSq
  have hq : q ^ 2 = a * b :=
    (Real.sq_sqrt (add_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg)).trans
      (albertIdempotent_entry hp ht i j hij)
  obtain ⟨c, hc, hdir⟩ := albertEdge_direction (p.val i j)
  obtain ⟨t, hcost, hcos, hsin⟩ := albertPair_clear_angle
    (albertIdempotent_diag_nonneg hp i) (albertIdempotent_diag_nonneg hp j) hq
  have de : albertEdge i j (p.val i j) = q • albertEdge i j c :=
    (congrArg (albertEdgeMap i j) hdir.symm).trans ((albertEdgeMap i j).map_smul q c)
  let u := albertAtom i
  let v := albertAtom j
  let w := albertEdge i j c
  refine ⟨c, t, hc, hcost, ?_⟩
  rw [albertPairFlow i j hij c hc, albertCompress_form p i j k hij hik hjk, de]
  change (a + b) • ((2⁻¹ : ℝ) • (u + v + (Real.cos t • (u - v) - Real.sin t • w))) =
    a • u + b • v + q • w
  calc
    _ = (2⁻¹ : ℝ) • ((a + b) • (u + v) + ((a + b) * Real.cos t) • (u - v) -
          ((a + b) * Real.sin t) • w) := by module
    _ = _ := by rw [hcos, hsin]; module

end AlmostIdempotent.N2
