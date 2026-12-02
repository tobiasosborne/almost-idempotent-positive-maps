/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.Bilinear
public import Mathlib.Analysis.InnerProductSpace.Adjoint
public import Mathlib.Analysis.InnerProductSpace.Spectrum

/-!
# Estimates for the projected triangle product
-/

@[expose] public section

namespace AlmostIdempotent.N2.ApproxHurwitz

-- The headline threshold has denominator 10 ^ 1105.
set_option exponentiation.threshold 1105 in
/-- The full tensor error stays in the polar interval throughout the working range. -/
theorem tensorInterval {h : ℝ} (hh : 0 ≤ h) (hs : h ≤ workingDefect n2Threshold) :
    0 ≤ tensorError h ∧ tensorError h ≤ (10 : ℝ) ^ (-49 : ℤ) := by
  obtain ⟨hr, _⟩ := resetParameters
  unfold tensorError edgeError grid t cornerD modFactor
  rw [hr]
  norm_num [tensorFactor, edgeFactor, gridFactor, cornerFactor, coordinateBound,
    workingDefect, workFactor, n2Threshold] at hs ⊢
  constructor <;> linarith

/-- Coarse norm comparisons used to convert a quadratic estimate between charts. -/
theorem normComparison {a b l : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hl : l ≤ 1 / 100)
    (h : |a ^ 2 - b ^ 2| ≤ l * b ^ 2) : a ≤ 1.1 * b ∧ b ≤ 1.1 * a := by
  obtain ⟨hm, hp⟩ := abs_le.mp h
  have hh := mul_le_mul_of_nonneg_right hl (sq_nonneg b)
  constructor
  · apply le_of_pow_le_pow_left₀ (n := 2) (by decide) (by positivity)
    nlinarith
  · apply le_of_pow_le_pow_left₀ (n := 2) (by decide) (by positivity)
    nlinarith [sq_nonneg a]

/-- Comparison of the working, grid and edge scales in the effective interval. -/
theorem edgeScales {h : ℝ} (hh : 0 ≤ h) (hs : h ≤ workingDefect n2Threshold) :
    0 ≤ edgeError h ∧ edgeError h ≤ 1 / 100 ∧ mixedProductBound * grid h + 2 * (1 + h) ≤ 3 := by
  obtain ⟨hn, hu⟩ := tensorInterval hh hs
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hd : 1 ≤ cornerD := by unfold cornerD modFactor cornerFactor; nlinarith
  have ht : h ≤ t h := by
    unfold t
    grw [← hd, ← hr]
    simp
  norm_num [tensorError, tensorFactor] at hn hu
  norm_num [edgeError, edgeFactor, grid, gridFactor, mixedProductBound] at hn hu ⊢
  grind

section Polarization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
variable {L : E →ₗ[ℝ] (E →L[ℝ] E)} {u : ℝ}

/-- The homogeneous Gram estimate follows by normalization of the multiplier index. -/
theorem gramBound (hg : ∀ a, ‖a‖ = 1 → ‖(L a).adjoint * L a - 1‖ ≤ u) (a : E) :
    ‖(L a).adjoint * L a - ‖a‖ ^ 2 • 1‖ ≤ ‖a‖ ^ 2 * u := by
  by_cases ha : a = 0
  · simp [ha]
  let b := ‖a‖⁻¹ • a
  have hb : ‖b‖ = 1 := norm_smul_inv_norm (𝕜 := ℝ) ha
  have he : ‖a‖ • b = a := by simp [b, smul_smul, ha]
  have hid : (L a).adjoint * L a - ‖a‖ ^ 2 • 1 = ‖a‖ ^ 2 • ((L b).adjoint * L b - 1) := by
    have hLa : L a = ‖a‖ • L b := by rw [← map_smul, he]
    rw [hLa]
    simp [smul_smul, smul_sub, pow_two]
  rw [hid, norm_smul, Real.norm_of_nonneg (sq_nonneg _)]
  exact mul_le_mul_of_nonneg_left (hg b hb) (sq_nonneg _)

/-- The cross term in the Gram polynomial on an orthonormal pair. -/
theorem gramCross (hg : ∀ a, ‖a‖ = 1 → ‖(L a).adjoint * L a - 1‖ ≤ u)
    {a b : E} (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℝ a b = 0) :
    ‖(L a).adjoint * L b + (L b).adjoint * L a‖ ≤ 2 * u := by
  have hp := gramBound hg (a + b)
  have hm := gramBound hg (a - b)
  rw [norm_add_sq_real, ha, hb, hab] at hp
  rw [norm_sub_sq_real, ha, hb, hab] at hm
  norm_num only [one_pow, mul_zero, add_zero, sub_zero, one_add_one_eq_two] at hp hm
  let G := fun t : E ↦ (L t).adjoint * L t - (2 : ℝ) • 1
  have hid : G (a + b) - G (a - b) = (2 : ℝ) • ((L a).adjoint * L b + (L b).adjoint * L a) := by
    simp only [G, map_add, map_sub, two_smul]
    noncomm_ring
  have H := norm_sub_le (G (a + b)) (G (a - b))
  rw [hid, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
  change ‖G (a + b)‖ ≤ _ at hp
  change ‖G (a - b)‖ ≤ _ at hm
  linarith

/-- A unit multiplier satisfying the Gram test has norm at most two. -/
theorem multiplierBound {X : E →L[ℝ] E} (hg : ‖X.adjoint * X - 1‖ ≤ u) (hs : u ≤ 1) :
    ‖X‖ ≤ 2 := by
  have H := norm_add_le (X.adjoint * X - 1) (1 : E →L[ℝ] E)
  rw [sub_add_cancel] at H
  have H' : ‖X.adjoint * X‖ = ‖X‖ * ‖X‖ := ContinuousLinearMap.norm_adjoint_comp_self X
  rw [H'] at H
  have hI : ‖(1 : E →L[ℝ] E)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  nlinarith [sq_nonneg (‖X‖ - 1)]

/-- Replacing the distinguished multiplier by the identity in a cross term gives skewness. -/
theorem skewBound {X Y : E →L[ℝ] E} (hx : ‖X‖ ≤ 2) (hy : ‖Y - 1‖ ≤ u)
    (hc : ‖X.adjoint * Y + Y.adjoint * X‖ ≤ 2 * u) : ‖X + X.adjoint‖ ≤ 6 * u := by
  have hy' : ‖(Y - 1).adjoint‖ ≤ u := by rwa [LinearIsometryEquiv.norm_map]
  have hx' : ‖X.adjoint‖ ≤ 2 := by rwa [LinearIsometryEquiv.norm_map]
  have hu := (norm_nonneg _).trans hy
  have h₁ := (norm_mul_le X.adjoint (Y - 1)).trans
    (mul_le_mul hx' hy (norm_nonneg _) (by norm_num))
  have h₂ := (norm_mul_le (Y - 1).adjoint X).trans
    (mul_le_mul hy' hx (norm_nonneg _) hu)
  have hid : X + X.adjoint = (X.adjoint * Y + Y.adjoint * X) -
      X.adjoint * (Y - 1) - (Y - 1).adjoint * X := by
    rw [map_sub, ContinuousLinearMap.adjoint_one]
    noncomm_ring
  rw [hid]
  calc
    _ ≤ (2 * u + 2 * u) + u * 2 := (norm_sub_le ..).trans
      (add_le_add ((norm_sub_le ..).trans (add_le_add hc h₁)) h₂)
    _ = _ := by ring

/-- Replacing both adjoints in a cross term gives the anticommutator estimate. -/
theorem antiBound {X Y : E →L[ℝ] E} (hu : 0 ≤ u) (hx : ‖X‖ ≤ 2) (hy : ‖Y‖ ≤ 2)
    (hs : ‖X + X.adjoint‖ ≤ 6 * u) (ht : ‖Y + Y.adjoint‖ ≤ 6 * u)
    (hc : ‖X.adjoint * Y + Y.adjoint * X‖ ≤ 2 * u) : ‖X * Y + Y * X‖ ≤ 26 * u := by
  have h₁ := (norm_mul_le (X + X.adjoint) Y).trans
    (mul_le_mul hs hy (norm_nonneg _) (by positivity))
  have h₂ := (norm_mul_le (Y + Y.adjoint) X).trans
    (mul_le_mul ht hx (norm_nonneg _) (by positivity))
  have hid : X * Y + Y * X = (X + X.adjoint) * Y + (Y + Y.adjoint) * X -
      (X.adjoint * Y + Y.adjoint * X) := by noncomm_ring
  rw [hid]
  exact ((norm_sub_le ..).trans (add_le_add ((norm_add_le ..).trans (add_le_add h₁ h₂)) hc)).trans
    (by linarith)

end Polarization

section Polar

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
variable {u : ℝ}

/-- The real Rayleigh quotient converts the pointwise composition error into a Gram bound. -/
theorem gramOfSphere (T : E →L[ℝ] E) (hu : 0 ≤ u)
    (ht : ∀ x, ‖x‖ = 1 → |‖T x‖ ^ 2 - 1| ≤ u) : ‖T.adjoint * T - 1‖ ≤ u := by
  let G := T.adjoint * T - 1
  have hG : G.IsSymmetric := ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp
    ((IsSelfAdjoint.star_mul_self T).sub (IsSelfAdjoint.one _))
  rw [show ‖T.adjoint * T - 1‖ = ‖G‖ from rfl, G.norm_eq_iSup_rayleighQuotient hG]
  apply ciSup_le
  intro x
  by_cases hx : x = 0
  · simpa [hx] using hu
  let y := ‖x‖⁻¹ • x
  have hy : ‖y‖ = 1 := norm_smul_inv_norm (𝕜 := ℝ) hx
  rw [← G.rayleigh_smul x (c := ‖x‖⁻¹) (by simp [hx])]
  change |G.reApplyInnerSelf y / ‖y‖ ^ 2| ≤ _
  rw [ContinuousLinearMap.reApplyInnerSelf_apply]
  change |inner ℝ (T.adjoint (T y) - y) y / ‖y‖ ^ 2| ≤ u
  simpa [inner_sub_left, ContinuousLinearMap.adjoint_inner_left, real_inner_self_eq_norm_sq,
    hy] using ht y hy

omit [FiniteDimensional ℝ E] in
/-- A diagonal operator on an orthonormal basis is bounded by the supremum of its entries. -/
private theorem diagonal_bound {ι : Type*} [Fintype ι] (b : OrthonormalBasis ι ℝ E)
    (T : E →L[ℝ] E) (c : ι → ℝ) (hc : ∀ i, |c i| ≤ u) (hu : 0 ≤ u)
    (ht : ∀ i, T (b i) = c i • b i) : ‖T‖ ≤ u := by
  classical
  apply T.opNorm_le_bound hu
  intro x
  apply (sq_le_sq₀ (norm_nonneg _) (by positivity)).mp
  rw [mul_pow, ← b.sum_sq_norm_inner_right, ← b.sum_sq_norm_inner_right x, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i _
  have hi : inner ℝ (b i) (T x) = c i * inner ℝ (b i) x := by
    conv_lhs => rw [← b.sum_repr x]
    simp [map_sum, map_smul, ht, inner_sum, real_inner_smul_right,
      orthonormal_iff_ite.mp b.orthonormal, b.repr_apply_apply, mul_comm]
  rw [hi, norm_mul, mul_pow]
  exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (abs_nonneg _) (hc i) _) (sq_nonneg _)

/-- Normalize the images of a Gram eigenbasis to obtain the output polar isometry. -/
theorem polarBasis [Nontrivial E] (T : E →L[ℝ] E) (hu : 0 ≤ u) (hs : u < 1)
    (ht : ∀ x, ‖x‖ = 1 → |‖T x‖ ^ 2 - 1| ≤ u) :
    ∃ O : E ≃ₗᵢ[ℝ] E, ‖O.toContinuousLinearEquiv.toContinuousLinearMap ∘L T - 1‖ ≤ u := by
  classical
  let G := T.adjoint * T
  have hG : G.IsSymmetric :=
    ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp (IsSelfAdjoint.star_mul_self T)
  let b := hG.eigenvectorBasis rfl
  let r := fun i ↦ ‖T (b i)‖
  have hsq i : |r i ^ 2 - 1| ≤ u := ht _ (b.orthonormal.1 i)
  have hr i : 0 < r i := by
    have := (abs_le.mp (hsq i)).1
    have hn : 0 ≤ r i := norm_nonneg _
    by_contra! h
    rw [le_antisymm h hn] at this
    linarith
  have hdiff i : |r i - 1| ≤ u := by
    rw [← mul_one |r i - 1|]
    calc
      _ ≤ |r i - 1| * |r i + 1| := by
        gcongr
        rw [abs_of_pos (by linarith [hr i])]
        linarith [hr i]
      _ = |r i ^ 2 - 1| := by rw [← abs_mul]; ring_nf
      _ ≤ u := hsq i
  let w := fun i ↦ (r i)⁻¹ • T (b i)
  have hw : Orthonormal ℝ w := by
    refine ⟨fun i ↦ ?_, fun i j hij ↦ ?_⟩
    · exact norm_smul_inv_norm (𝕜 := ℝ) (norm_pos_iff.mp (hr i))
    · have h := hG.apply_eigenvectorBasis rfl j
      change T.adjoint (T (b j)) = _ • b j at h
      simp only [w, real_inner_smul_left, real_inner_smul_right,
        ← T.adjoint_inner_right, h, b.orthonormal.2 hij, mul_zero]
  let : Nonempty (Fin (Module.finrank ℝ E)) := ⟨⟨0, Module.finrank_pos⟩⟩
  let basis := basisOfLinearIndependentOfCardEqFinrank hw.linearIndependent (by simp)
  have hbasis : ⇑basis = w := coe_basisOfLinearIndependentOfCardEqFinrank _ _
  let f := basis.toOrthonormalBasis (hbasis.symm ▸ hw)
  have hf : ⇑f = w := (Module.Basis.coe_toOrthonormalBasis ..).trans hbasis
  let O := f.equiv b (Equiv.refl _)
  have hO i : O (w i) = b i := by rw [← hf]; exact f.equiv_apply_basis b (Equiv.refl _) i
  refine ⟨O, diagonal_bound b _ (fun i ↦ r i - 1) hdiff hu fun i ↦ ?_⟩
  have hi : T (b i) = r i • w i := by simp [w, smul_smul, (hr i).ne']
  change O (T (b i)) - b i = _
  rw [hi, map_smul, hO, sub_smul, one_smul]

end Polar

section Edges

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- On a mixed edge the multipliers at its endpoints act by one half and a disjoint
singleton multiplier acts by zero, within one tenth of the grid tolerance. -/
theorem edgeActions {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (x : d.E {i} {j}) :
    ‖m (d.p {i}) x - (1 / 2 : ℝ) • (x : A)‖ ≤ grid h * ‖x‖ / 10 ∧
    ‖m (d.p {j}) x - (1 / 2 : ℝ) • (x : A)‖ ≤ grid h * ‖x‖ / 10 ∧
    ‖m (d.p {k}) x‖ ≤ grid h * ‖x‖ / 10 := by
  classical
  let blocks : Fin 3 → Finset (Fin r) := ![{i}, {j}, {k}]
  have hb : Pairwise (fun i j ↦ Disjoint (blocks i) (blocks j)) := by
    intro a b hab
    fin_cases a <;> fin_cases b <;> simp_all [blocks, ne_comm]
  let M := GridLetter.mixed ({0} : Finset (Fin 3)) {1} (by decide)
  have hid : IsIdempotentElem (d.H {i} {j}) := by
    simpa [IsIdempotentElem, pow_two] using (mixedProjection d {i} {j} (by simpa using hij)).1
  have fix : d.H {i} {j} x = (x : A) := by
    obtain ⟨v, hv⟩ := x.property
    rw [← hv]
    exact LinearMap.congr_fun hid v
  have action (v : Fin 3) (c : ℝ) (hc : 0 ≤ c ∧ c ≤ 1) (hv : c = if v = 2 then 0 else 1 / 2) :
      ‖m (d.p (blocks v)) x - c • (x : A)‖ ≤ grid h * ‖x‖ / 10 := by
    let terms : List (ℝ × List GridLetter) :=
      [(10, [.multiplier {v}, M]), (- (10 * c), [M])]
    have key := gridRule d blocks hb terms (by simp [terms]) (by
      simp [terms, abs_of_nonneg hc.1, abs_mul]; linarith) (by
      intro a ha
      simp only [Fin.sum_univ_three] at ha
      by_cases h₀ : (a 0).val = 0
      · simp [terms, M, GridLetter.symbol, h₀]
      by_cases h₁ : (a 1).val = 0
      · simp [terms, M, GridLetter.symbol, h₁]
      have h₀' : (a 0).val = 1 := by omega
      have h₁' : (a 1).val = 1 := by omega
      have h₂ : (a 2).val = 0 := by omega
      fin_cases v <;> norm_num [terms, M, GridLetter.symbol, hv, h₀', h₁', h₂]) (x : A)
    have H : ‖(10 : ℝ) • (m (d.p (blocks v)) x - c • (x : A))‖ ≤ grid h * ‖x‖ := by
      simpa [terms, M, GridLetter.eval, blocks, fix, smul_sub, smul_smul, sub_eq_add_neg,
        mul_apply_eq_comp] using key
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 10)] at H
    linarith
  exact ⟨action 0 _ (by norm_num) (by norm_num), action 1 _ (by norm_num) (by norm_num),
    by simpa [blocks] using action 2 0 (by norm_num) (by norm_num)⟩

omit [FiniteDimensional ℝ A] in
include d in
/-- Budgets for the algebra defect, inclusion distortion and mixed-projection displacement. -/
private theorem smallScales :
    0 ≤ t h ∧ h ≤ t h ∧ resetBound * h ≤ t h ∧ t h ≤ grid h / 10 ^ 6 ∧
      grid h ≤ 1 / 10 ^ 6 ∧ 0 ≤ grid h := by
  obtain ⟨hl, he, _⟩ := edgeScales d.nonneg d.small
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hd : 1 ≤ cornerD := by unfold cornerD modFactor cornerFactor; nlinarith
  have h₁ : h ≤ resetBound * h := by nlinarith [mul_nonneg (sub_nonneg.mpr hr) d.nonneg]
  have h₂ : resetBound * h ≤ t h := by
    unfold t
    nlinarith [mul_nonneg (sub_nonneg.mpr hd) d.distortion_nonneg]
  norm_num [edgeError, edgeFactor, grid, gridFactor] at he hl ⊢
  grind

omit [FiniteDimensional ℝ A] in
include d in
/-- The ambient product has bilinear norm at most two on the working interval. -/
private theorem mulBound (a b : A) : ‖m a b‖ ≤ 2 * ‖a‖ * ‖b‖ := by
  obtain ⟨_, hh, _, ht, hg, _⟩ := smallScales d
  exact (d.algebra.norm_mul_le a b).trans (by gcongr; linarith)

omit [FiniteDimensional ℝ A] in
/-- Each singleton partial sum has norm at most two after the reset. -/
private theorem partialBound (i : Fin r) : ‖d.p {i}‖ ≤ 2 := by
  linarith [d.p_norm_le {i}, d.distortion_le]

/-- Multiplier commutator evaluated at the test vector. -/
private noncomputable def bracket (m : Product A) (a b v : A) := m a (m b v) - m b (m a v)

omit [FiniteDimensional ℝ A] in
include d in
/-- Polarizing the cubic Jordan commutator bounds its odd coefficient. -/
private theorem oddBound (a b v : A) (ha : ‖a‖ ≤ 2) (hb : ‖b‖ ≤ 1) :
    ‖bracket m b (m a a) v + (2 : ℝ) • bracket m a (m a b) v‖ ≤ 28 * h * ‖v‖ := by
  let J := fun x ↦ bracket m x (m x x) v
  have hj (x : A) : ‖J x‖ ≤ h * ‖x‖ ^ 3 * ‖v‖ := by
    simpa only [J, bracket, d.algebra.comm (m (m x x) v) x, d.algebra.comm v x] using
      d.algebra.jordan x v
  have hid : bracket m b (m a a) v + (2 : ℝ) • bracket m a (m a b) v =
      (1 / 2 : ℝ) • (J (a + b) - J (a - b)) - J b := by
    simp only [J, bracket, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply,
      d.algebra.comm b a]
    module
  have hh := d.nonneg
  have H (x : A) (t : ℝ) (hx : ‖x‖ ≤ t) := (hj x).trans
    (by gcongr : h * ‖x‖ ^ 3 * ‖v‖ ≤ h * t ^ 3 * ‖v‖)
  have hp := H (a + b) 3 (by linarith [norm_add_le a b])
  have hm := H (a - b) 3 (by linarith [norm_sub_le a b])
  rw [hid]
  refine (norm_sub_le ..).trans ?_
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  linarith [norm_sub_le (J (a + b)) (J (a - b)), H b 1 hb]

omit [FiniteDimensional ℝ A] in
include d in
/-- Bound both words in a multiplier commutator using the ambient product estimate. -/
private theorem bracketBound {a b v : A} {c f t : ℝ}
    (ha : ‖a‖ ≤ c) (hb : ‖b‖ ≤ f) (hv : ‖v‖ ≤ t) :
    ‖bracket m a b v‖ ≤ 8 * c * f * t := by
  have h₁ := (norm_nonneg _).trans ha
  have h₂ := (norm_nonneg _).trans hb
  have h₃ := (norm_nonneg _).trans hv
  calc
    _ ≤ ‖m a (m b v)‖ + ‖m b (m a v)‖ := norm_sub_le ..
    _ ≤ 2 * c * (2 * f * t) + 2 * f * (2 * c * t) := by
      apply add_le_add <;> refine (mulBound d ..).trans ?_ <;> gcongr <;>
        exact (mulBound d ..).trans (by gcongr)
    _ = _ := by ring

omit [FiniteDimensional ℝ A] in
/-- At the endpoint omitted by the second input, multiplication of the two edges has
approximate eigenvalue one half. -/
private theorem halfProduct {i : Fin r} {x y : A} (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1)
    (hpx : ‖m (d.p {i}) x - (1 / 2 : ℝ) • x‖ ≤ grid h / 10)
    (hpy : ‖m (d.p {i}) y‖ ≤ grid h / 10) :
    ‖m (d.p {i}) (m x y) - (1 / 2 : ℝ) • m x y‖ ≤ 10 * grid h := by
  let p := d.p {i}
  have hh := d.nonneg
  obtain ⟨_, hht, hdt, hts, _, hs⟩ := smallScales d
  have hp : ‖p‖ ≤ 2 := partialBound d i
  have H := oddBound d p y x hp hy
  have B := bracketBound d hy (d.residual_le {i}) hx
  have C := bracketBound d hp hpy hx
  have D := (mulBound d y (m p x - (1 / 2 : ℝ) • x)).trans
    (mul_le_mul (mul_le_mul_of_nonneg_left hy (by norm_num : (0 : ℝ) ≤ 2)) hpx
      (norm_nonneg _) (by norm_num))
  let R := bracket m y (m p p) x + (2 : ℝ) • bracket m p (m p y) x
  have he : m p (m x y) - (1 / 2 : ℝ) • m x y =
      bracket m y (m p p - p) x + (2 : ℝ) • bracket m p (m p y) x - R +
        m y (m p x - (1 / 2 : ℝ) • x) := by
    simp only [R, bracket, map_sub, map_smul, LinearMap.sub_apply, d.algebra.comm x y]
    module
  rw [he]
  refine (norm_add_le ..).trans ?_
  apply le_trans (add_le_add ((norm_sub_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)) le_rfl)
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  change ‖R‖ ≤ _ at H
  have hR : ‖R‖ ≤ 28 * h := H.trans (mul_le_of_le_one_right (by positivity) hx)
  change ‖bracket m y (m p p - p) x‖ ≤ _ at B
  linarith

/-- Approximation by the mixed projection from approximate half eigenvalues at both ends. -/
private theorem projectionError {i k : Fin r} (hik : i ≠ k) (v : A) (hv : ‖v‖ ≤ 2)
    (hi : ‖m (d.p {i}) v - (1 / 2 : ℝ) • v‖ ≤ 10 * grid h)
    (hk : ‖m (d.p {k}) v - (1 / 2 : ℝ) • v‖ ≤ 10 * grid h) :
    ‖(2 : ℝ) • d.H {i} {k} v - (2 : ℝ) • v‖ ≤ 1200 * grid h := by
  let P := m (d.p {i})
  let Q := m (d.p {k})
  let F := (4 : ℝ) • P (Q v)
  have H : ‖d.H {i} {k} v - F‖ ≤ mixMove * t h * ‖v‖ := by
    simpa only [F, P, Q, LinearMap.smul_apply, mul_apply_eq_comp, ← Nat.cast_smul_eq_nsmul ℝ,
      Nat.cast_ofNat]
      using (mixedProjection d {i} {k} (by simpa using hik)).2.2 v
  obtain ⟨ht, _, _, _, _, hg⟩ := smallScales d
  have hmove : mixMove * t h ≤ grid h := by
    norm_num [grid, gridFactor, mixMove]; linarith
  have H' := H.trans (mul_le_mul hmove hv (norm_nonneg _) hg)
  have C := (mulBound d (d.p {i}) (Q v - (1 / 2 : ℝ) • v)).trans
    (mul_le_mul (mul_le_mul_of_nonneg_left (partialBound d _) (by norm_num : (0 : ℝ) ≤ 2))
      hk (norm_nonneg _) (by norm_num))
  have hid : F - v = (4 : ℝ) • P (Q v - (1 / 2 : ℝ) • v) +
      (2 : ℝ) • (P v - (1 / 2 : ℝ) • v) := by simp only [F, map_sub, map_smul]; module
  have hh := norm_add_le ((4 : ℝ) • P (Q v - (1 / 2 : ℝ) • v))
    ((2 : ℝ) • (P v - (1 / 2 : ℝ) • v))
  rw [← hid, norm_smul, norm_smul] at hh
  norm_num only [Real.norm_ofNat] at hh
  rw [← smul_sub, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  change ‖P v - _‖ ≤ _ at hi
  change ‖P (Q v - _)‖ ≤ _ at C
  linarith [norm_sub_le_norm_sub_add_norm_sub (d.H {i} {k} v) F v]

/-- Record the two endpoint and one spectator estimates for either ordering of an edge. -/
private theorem orderedActions {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p : Fin r × Fin r} (hp : p = (i, j) ∨ p = (j, i)) (x : d.E {p.1} {p.2}) :
    ‖m (d.p {i}) x - (1 / 2 : ℝ) • (x : A)‖ ≤ grid h * ‖x‖ / 10 ∧
    ‖m (d.p {j}) x - (1 / 2 : ℝ) • (x : A)‖ ≤ grid h * ‖x‖ / 10 ∧
    ‖m (d.p {k}) x‖ ≤ grid h * ‖x‖ / 10 := by
  rcases hp with rfl | rfl
  · exact edgeActions d hij hjk hik x
  · obtain ⟨a, b, c⟩ := edgeActions d hij.symm hik hjk x
    exact ⟨b, a, c⟩

/-- The doubled product of unit incident edges is concentrated on the opposite edge. -/
private theorem incidentUnit {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : p = (i, j) ∨ p = (j, i)) (hq : q = (j, k) ∨ q = (k, j))
    (hs : s = (i, k) ∨ s = (k, i)) (x : d.E {p.1} {p.2}) (y : d.E {q.1} {q.2})
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    ‖(2 : ℝ) • d.H {s.1} {s.2} (m x y) - (2 : ℝ) • m x y‖ ≤ 1200 * grid h ∧
      ‖m (d.p {k}) (m x y) - (1 / 2 : ℝ) • m x y‖ ≤ 10 * grid h := by
  have X := orderedActions d hij hjk hik hp x
  have Y := orderedActions d hjk hik.symm hij.symm hq y
  rw [hx, mul_one] at X
  rw [hy, mul_one] at Y
  have hi := halfProduct d (x := (x : A)) (y := (y : A)) hx.le hy.le X.1 Y.2.2
  have hk := halfProduct d (x := (y : A)) (y := (x : A)) hy.le hx.le Y.2.1 X.2.2
  rw [d.algebra.comm (y : A) x] at hk
  have hv : ‖m x y‖ ≤ 2 := (mulBound d ..).trans (by
    change 2 * ‖x‖ * ‖y‖ ≤ 2
    rw [hx, hy]
    norm_num)
  refine ⟨?_, hk⟩
  rcases hs with rfl | rfl
  · exact projectionError d hik _ hv hi hk
  · exact projectionError d hik.symm _ hv hk hi

/-- Extend the projected product estimate homogeneously in the second input. -/
private theorem incidentRight {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : p = (i, j) ∨ p = (j, i)) (hq : q = (j, k) ∨ q = (k, j))
    (hs : s = (i, k) ∨ s = (k, i)) (x : d.E {p.1} {p.2}) (y : d.E {q.1} {q.2})
    (hx : ‖x‖ = 1) : ‖(2 : ℝ) • d.H {s.1} {s.2} (m x y) - (2 : ℝ) • m x y‖ ≤
      1200 * grid h * ‖y‖ := by
  by_cases hy : y = 0
  · simp [hy]
  let b := ‖y‖⁻¹ • y
  have H := (incidentUnit d hij hjk hik hp hq hs x b hx (norm_smul_inv_norm (𝕜 := ℝ) hy)).1
  have eqn : y = ‖y‖ • b := by simp [b, smul_smul, hy]
  calc
    _ = ‖‖y‖ • ((2 : ℝ) • d.H {s.1} {s.2} (m x b) - (2 : ℝ) • m x b)‖ := by
      conv_lhs => rw [eqn]
      simp only [Submodule.coe_smul, map_smul, smul_sub, smul_comm ‖y‖ (2 : ℝ)]
    _ ≤ _ := by rw [norm_smul, Real.norm_of_nonneg (norm_nonneg _), mul_comm]; gcongr

omit [FiniteDimensional ℝ A] in
/-- Disjoint singleton partial sums multiply to within the diagonal inclusion error of zero. -/
private theorem separateSingletons {i k : Fin r} (hik : i ≠ k) :
    ‖m (d.p {i}) (d.p {k})‖ ≤ resetBound * h := by
  let f (i : Fin r) : Diag r := fun j ↦ if j = i then 1 else 0
  have hf i : ‖f i‖ ≤ 1 := by
    apply (pi_norm_le_iff_of_nonneg zero_le_one).2
    intro j
    simp [f]; split <;> norm_num
  have he : f i * f k = 0 := by ext j; by_cases h : j = i <;> simp [f, h, hik]
  have H := d.incl.map_mul (f i) (f k)
  change ‖m (d.map _) (d.map _) - d.map (f i * f k)‖ ≤ _ at H
  rw [he, map_zero, sub_zero] at H
  refine (le_of_eq ?_).trans (H.trans ?_)
  · simp [Diagonal.p, f]
  · have hh := d.distortion_nonneg
    calc
      _ ≤ resetBound * h * 1 * 1 := by gcongr <;> apply hf
      _ = _ := by ring

omit [FiniteDimensional ℝ A] in
include d in
/-- Apply the product estimate to upper bounds for the norms of the two arguments. -/
private theorem mulBoundOf {a b : A} {c f : ℝ} (ha : ‖a‖ ≤ c) (hb : ‖b‖ ≤ f) :
    ‖m a b‖ ≤ 2 * c * f := by
  have hc := (norm_nonneg _).trans ha
  exact (mulBound d ..).trans (by gcongr)

omit [FiniteDimensional ℝ A] in
/-- Evaluate the odd Jordan coefficient at the opposite singleton and insert the edge square. -/
private theorem squareCancel {i j k : Fin r} (hjk : j ≠ k) (hik : i ≠ k) {x y : A}
    (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1)
    (hsq : ‖m x x - (d.p {i} + d.p {j})‖ ≤ edgeError h)
    (hxk : ‖m (d.p {k}) x‖ ≤ grid h / 10)
    (hyi : ‖m (d.p {i}) y‖ ≤ grid h / 10)
    (hyj : ‖m (d.p {j}) y - (1 / 2 : ℝ) • y‖ ≤ grid h / 10)
    (hyk : ‖m (d.p {k}) y - (1 / 2 : ℝ) • y‖ ≤ grid h / 10)
    (hz : ‖m (d.p {k}) (m x y) - (1 / 2 : ℝ) • m x y‖ ≤ 10 * grid h) :
    ‖(4 : ℝ) • m x (m x y) - y‖ ≤ 100 * edgeError h := by
  let r := d.p {i} + d.p {j}
  let p := d.p {k}
  let z := m x y
  let C := bracket m y (m x x) p + (2 : ℝ) • bracket m x z p
  have hh := d.nonneg
  have hp := partialBound d k
  obtain ⟨_, hh', hd, ht, _, hs⟩ := smallScales d
  have hr : ‖r‖ ≤ 4 := (norm_add_le ..).trans (by linarith [partialBound d i, partialBound d j])
  have hrp : ‖m r p‖ ≤ 2 * (resetBound * h) := by
    simp only [r, map_add, LinearMap.add_apply]
    exact (norm_add_le ..).trans (by linarith [separateSingletons d hik, separateSingletons d hjk])
  have hry : ‖m r y - (1 / 2 : ℝ) • y‖ ≤ grid h / 5 := by
    simp only [r, map_add, LinearMap.add_apply, add_sub_assoc]
    exact (norm_add_le ..).trans (by linarith)
  have hc : ‖C‖ ≤ 56 * h := (oddBound d x y p (by linarith) hy).trans (by
    calc
      _ ≤ 28 * h * 2 := by gcongr
      _ = _ := by ring)
  have hb := bracketBound d hy hsq hp
  have hm₁ := mulBoundOf d hy hrp
  have hm₂ := mulBoundOf d hr hyk
  have hm₃ := mulBoundOf d hx hz
  have hz' : ‖z‖ ≤ 2 := (mulBoundOf d hx hy).trans (by norm_num)
  have hm₄ := mulBoundOf d hz' hxk
  let D := bracket m y (m x x - r) p
  let a := m y (m r p)
  let b := m r (m p y - (1 / 2 : ℝ) • y)
  let c := m r y - (1 / 2 : ℝ) • y
  let f := m x (m p z - (1 / 2 : ℝ) • z)
  let g := m z (m p x)
  have hid : (4 : ℝ) • m x z - y =
      (4 : ℝ) • (C - D - a + b + (1 / 2 : ℝ) • c - (2 : ℝ) • f + (2 : ℝ) • g) := by
    simp only [C, D, a, b, c, f, g, bracket, map_sub, LinearMap.sub_apply, map_smul,
      d.algebra.comm p y, d.algebra.comm p z, d.algebra.comm p x]
    module
  change ‖(4 : ℝ) • m x z - y‖ ≤ _
  rw [hid, norm_smul, Real.norm_ofNat]
  have H : ‖C - D - a + b + (1 / 2 : ℝ) • c - (2 : ℝ) • f + (2 : ℝ) • g‖ ≤
      ‖C‖ + ‖D‖ + ‖a‖ + ‖b‖ + ‖(1 / 2 : ℝ) • c‖ + ‖(2 : ℝ) • f‖ + ‖(2 : ℝ) • g‖ := by
    apply (norm_add_le ..).trans (add_le_add ?_ le_rfl)
    apply (norm_sub_le ..).trans (add_le_add ?_ le_rfl)
    apply (norm_add_le ..).trans (add_le_add ?_ le_rfl)
    apply (norm_add_le ..).trans (add_le_add ?_ le_rfl)
    apply (norm_sub_le ..).trans (add_le_add ?_ le_rfl)
    exact norm_sub_le ..
  simp only [norm_smul, Real.norm_ofNat, norm_div, norm_one] at H
  change ‖D‖ ≤ _ at hb
  change ‖a‖ ≤ _ at hm₁
  change ‖b‖ ≤ _ at hm₂
  change ‖c‖ ≤ _ at hry
  change ‖f‖ ≤ _ at hm₃
  change ‖g‖ ≤ _ at hm₄
  norm_num [edgeError, edgeFactor] at hb ⊢
  linarith

/-- Replace each product in the nested cancellation estimate by its projected product. -/
private theorem cancelOnSphere {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : p = (i, j) ∨ p = (j, i)) (hq : q = (j, k) ∨ q = (k, j))
    (hs : s = (i, k) ∨ s = (k, i)) (x : d.E {p.1} {p.2}) (y : d.E {q.1} {q.2})
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1)
    (hsq : ‖m x x - (d.p {i} + d.p {j})‖ ≤ edgeError h) :
    let z := (2 : ℝ) • d.H {s.1} {s.2} (m x y)
    ‖z - (2 : ℝ) • m x y‖ ≤ 1200 * grid h ∧
      ‖(2 : ℝ) • d.H {q.1} {q.2} (m x z) - (y : A)‖ ≤ 200 * edgeError h := by
  let z : d.E {s.1} {s.2} := (2 : ℝ) • (d.H {s.1} {s.2}).rangeRestrict (m x y)
  have ⟨H, Hk⟩ := incidentUnit d hij hjk hik hp hq hs x y hx hy
  change ‖(z : A) - (2 : ℝ) • m x y‖ ≤ _ at H
  refine ⟨H, ?_⟩
  have X := orderedActions d hij hjk hik hp x
  have Y := orderedActions d hjk hik.symm hij.symm hq y
  rw [hx, mul_one] at X
  rw [hy, mul_one] at Y
  have SC := squareCancel d (x := (x : A)) (y := (y : A)) hjk hik hx.le hy.le hsq
    X.2.2 Y.2.2 Y.1 Y.2.1 Hk
  obtain ⟨_, _, _, _, hgs, hg⟩ := smallScales d
  have hn : ‖(2 : ℝ) • m x y‖ ≤ 4 := by
    rw [norm_smul, Real.norm_ofNat]
    linarith [mulBoundOf d (a := (x : A)) (b := (y : A)) hx.le hy.le]
  have hz : ‖z‖ ≤ 5 := by
    have := norm_add_le ((z : A) - (2 : ℝ) • m x y) ((2 : ℝ) • m x y)
    rw [sub_add_cancel] at this
    change ‖(z : A)‖ ≤ _
    linarith
  have R := incidentRight d hij.symm hik hjk hp.symm hs hq x z hx
  have hR := R.trans (mul_le_mul_of_nonneg_left hz (by positivity))
  have M := mulBoundOf d (a := (x : A)) hx.le H
  have hid : (2 : ℝ) • m x (z : A) - (4 : ℝ) • m x (m x y) =
      (2 : ℝ) • m x ((z : A) - (2 : ℝ) • m x y) := by
    simp only [map_sub, map_smul]; module
  have hM : ‖(2 : ℝ) • m x (z : A) - (4 : ℝ) • m x (m x y)‖ ≤ 4800 * grid h := by
    rw [hid, norm_smul, Real.norm_ofNat]
    linarith
  change ‖(2 : ℝ) • d.H {q.1} {q.2} (m x (z : A)) - (y : A)‖ ≤ _
  refine (norm_sub_le_norm_sub_add_norm_sub _ ((2 : ℝ) • m x (z : A)) _).trans ?_
  have hmid := norm_sub_le_norm_sub_add_norm_sub ((2 : ℝ) • m x (z : A)) ((4 : ℝ) • m x (m x y)) y
  norm_num [edgeError, edgeFactor] at SC ⊢
  linarith

/-- Homogeneity extends ordered cancellation on the ambient spheres to arbitrary vectors on
the selected edge ranges. -/
theorem cancelOnEdges {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    {p q s : Fin r × Fin r} (hp : p = (i, j) ∨ p = (j, i)) (hq : q = (j, k) ∨ q = (k, j))
    (hs : s = (i, k) ∨ s = (k, i))
    (hsq : ∀ x : d.E {p.1} {p.2}, ‖x‖ = 1 → ‖m x x - (d.p {i} + d.p {j})‖ ≤ edgeError h)
    (x : d.E {p.1} {p.2}) (y : d.E {q.1} {q.2}) :
    let z := (2 : ℝ) • d.H {s.1} {s.2} (m x y)
    ‖z - (2 : ℝ) • m x y‖ ≤ mixedProductBound * grid h * ‖x‖ * ‖y‖ ∧
      ‖(2 : ℝ) • d.H {q.1} {q.2} (m x z) - ‖x‖ ^ 2 • (y : A)‖ ≤
        inverseEdgeBound * edgeError h * ‖x‖ ^ 2 * ‖y‖ := by
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  let a := ‖x‖⁻¹ • x
  let b := ‖y‖⁻¹ • y
  have ha : ‖a‖ = 1 := norm_smul_inv_norm (𝕜 := ℝ) hx
  have hb : ‖b‖ = 1 := norm_smul_inv_norm (𝕜 := ℝ) hy
  obtain ⟨P,Q⟩ := cancelOnSphere d hij hjk hik hp hq hs a b ha hb (hsq a ha)
  have ex : (x : A) = ‖x‖ • (a : A) := by simp [a, smul_smul, hx]
  have ey : (y : A) = ‖y‖ • (b : A) := by simp [b, smul_smul, hy]
  let z := (2 : ℝ) • d.H {s.1} {s.2} (m a b)
  change ‖z - _‖ ≤ _ at P
  change ‖(2 : ℝ) • d.H {q.1} {q.2} (m a z) - (b : A)‖ ≤ _ at Q
  have mulxy : m x y = (‖x‖ * ‖y‖) • m a b := by
    conv_lhs => rw [ex, ey]
    simp [smul_smul, mul_comm]
  dsimp only
  rw [mulxy, map_smul, smul_comm (2 : ℝ) (‖x‖ * ‖y‖), smul_comm (2 : ℝ) (‖x‖ * ‖y‖),
    ← smul_sub]
  constructor
  · rw [norm_smul, Real.norm_of_nonneg (by positivity)]
    calc
      _ ≤ (‖x‖ * ‖y‖) * (1200 * grid h) := by gcongr
      _ = _ := by unfold mixedProductBound; ring
  · change ‖(2 : ℝ) • d.H {q.1} {q.2} (m x ((‖x‖ * ‖y‖) • z)) - ‖x‖ ^ 2 • (y : A)‖ ≤ _
    have eqn : (2 : ℝ) • d.H {q.1} {q.2} (m x ((‖x‖ * ‖y‖) • z)) - ‖x‖ ^ 2 • (y : A) =
        (‖x‖ ^ 2 * ‖y‖) • ((2 : ℝ) • d.H {q.1} {q.2} (m a z) - (b : A)) := by
      conv_lhs => rw [ex, ey]
      simp only [map_smul, LinearMap.smul_apply, smul_sub, smul_smul]
      module
    rw [eqn, norm_smul, Real.norm_of_nonneg (by positivity)]
    calc
      _ ≤ (‖x‖ ^ 2 * ‖y‖) * (200 * edgeError h) := by gcongr
      _ = _ := by unfold inverseEdgeBound; ring

end Edges

end AlmostIdempotent.N2.ApproxHurwitz
