/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.BinomialSeries
public import Mathlib.Algebra.QuaternionBasis
public import Mathlib.Analysis.InnerProductSpace.Adjoint
public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.Analysis.Quaternion
public import Mathlib.LinearAlgebra.Eigenspace.Basic
public import Mathlib.LinearAlgebra.Dimension.Free
public import Mathlib.Tactic.LinearCombination
public import Mathlib.Tactic.Module
public import Mathlib.Tactic.NoncommRing

/-!
# Operator lemmas for the approximate Hurwitz dimension bound

## Implementation notes

The polar correction uses the real central binomial series evaluated at one quarter of the
Gram defect. Its terms commute with every operator commuting with the Gram operator. For the
dimension count, the two anticommuting complex structures generate a quaternionic scalar action.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ApproxHurwitz.Dimension

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

local notation "D" => E →L[ℝ] E

omit [FiniteDimensional ℝ E] in
/-- Two anticommuting complex structures define a quaternionic vector space. -/
theorem four_dvd_finrank {P Q : Module.End ℝ E} (hp : P * P = -1) (hq : Q * Q = -1)
    (ha : P * Q = -(Q * P)) : 4 ∣ Module.finrank ℝ E := by
  let b : QuaternionAlgebra.Basis (Module.End ℝ E) (-1 : ℝ) 0 (-1) :=
    ⟨P, Q, P * Q, by simpa using hp, by simpa using hq, rfl,
      by simpa using congrArg Neg.neg ha.symm⟩
  let : Module (Quaternion ℝ) E := Module.compHom E b.liftHom.toRingHom
  have : IsScalarTower ℝ (Quaternion ℝ) E := IsScalarTower.of_algebraMap_smul fun r x ↦ by
    change b.liftHom (algebraMap ℝ (Quaternion ℝ) r) x = r • x
    rw [AlgHom.commutes]
    rfl
  exact ⟨_, by simpa [Quaternion.finrank_eq_four] using
    (Module.finrank_mul_finrank ℝ (Quaternion ℝ) E).symm⟩

/-- A skew isometry squares to minus one. -/
theorem mul_self_eq_neg_one {J : D} (hs : J.adjoint = -J) (ho : J.adjoint * J = 1) :
    J * J = -1 := by
  rw [hs, neg_mul] at ho
  exact neg_eq_iff_eq_neg.mp ho

/-- A Gram estimate gives a bound for the operator norm. -/
theorem norm_le_two {B : D} {u : ℝ} (hb : ‖B.adjoint * B - 1‖ ≤ u) (hu : u ≤ 1) :
    ‖B‖ ≤ 2 := by
  have h := norm_sub_norm_le (B.adjoint * B) (1 : D)
  have he : ‖B.adjoint * B‖ = ‖B‖ * ‖B‖ := ContinuousLinearMap.norm_adjoint_comp_self B
  have h₁ : ‖(1 : D)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  nlinarith

/-- A skew isometry is contractive, including on the zero space. -/
theorem norm_le_one {J : D} (ho : J.adjoint * J = 1) : ‖J‖ ≤ 1 := by
  have he : ‖J.adjoint * J‖ = ‖J‖ * ‖J‖ := ContinuousLinearMap.norm_adjoint_comp_self J
  rw [ho] at he
  have h₁ : ‖(1 : D)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  nlinarith

omit [FiniteDimensional ℝ E] in
/-- The anticommutator of operators of known norms. -/
theorem norm_anti_le (X Y : D) : ‖X * Y + Y * X‖ ≤ 2 * ‖X‖ * ‖Y‖ := by
  linarith [norm_add_le (X * Y) (Y * X), norm_mul_le X Y, norm_mul_le Y X]

omit [FiniteDimensional ℝ E] in
/-- Perturbing one input of an anticommutator. -/
theorem norm_anti_perturb (X Y Z : D) :
    ‖X * Z + Z * X‖ ≤ ‖X * Y + Y * X‖ + 2 * ‖X‖ * ‖Z - Y‖ := by
  calc
    _ = ‖(X * Y + Y * X) + (X * (Z - Y) + (Z - Y) * X)‖ := by congr 1; noncomm_ring
    _ ≤ _ := (norm_add_le _ _).trans (add_le_add le_rfl (norm_anti_le _ _))

/-- Projection onto the subspace anticommuting with the complex structure. -/
noncomputable def project (J X : D) : D := (2⁻¹ : ℝ) • (X + J * X * J)

/-- The projection is skew when its argument is skew. -/
theorem project_skew {J X : D} (hj : star J = -J) (hx : star X = -X) :
    star (project J X) = -project J X := by
  simp only [project, star_smul, star_trivial, star_add, star_mul, hj, hx, neg_neg,
    neg_mul, mul_neg, mul_assoc, ← smul_neg, neg_add]

omit [FiniteDimensional ℝ E] in
/-- The projection enforces anticommutation. -/
theorem project_anti {J : D} (hj : J * J = -1) (X : D) :
    project J X * J = -(J * project J X) := by
  simp only [project, smul_mul_assoc, mul_smul_comm, ← smul_neg]
  congr 1
  simp [add_mul, mul_add, mul_assoc, hj, ← mul_assoc J J]

omit [FiniteDimensional ℝ E] in
/-- Anticommuting with an earlier generator is preserved by the next projection. -/
theorem project_preserves {I J X : D} (hi : I * J = -(J * I)) (hx : X * I = -(I * X)) :
    project J X * I = -(I * project J X) := by
  simp only [project, smul_mul_assoc, mul_smul_comm, ← smul_neg]
  congr 1
  simp only [add_mul, mul_add, neg_add, hx]
  congr 1
  linear_combination (norm := noncomm_ring)
    J * X * hi - J * hx * J + hi * X * J

omit [FiniteDimensional ℝ E] in
/-- Distance moved by the projection is at most half the anticommutation error. -/
theorem project_dist {J : D} (hj : J * J = -1) (hn : ‖J‖ ≤ 1) (X : D) :
    ‖project J X - X‖ ≤ 1 / 2 * ‖X * J + J * X‖ := by
  have he : project J X - X = (2⁻¹ : ℝ) • (J * (X * J + J * X)) := by
    rw [project, mul_add, ← mul_assoc J J, hj, neg_one_mul, ← mul_assoc]
    module
  rw [he, norm_smul]
  norm_num
  nlinarith [norm_mul_le J (X * J + J * X),
    mul_le_mul_of_nonneg_right hn (norm_nonneg (X * J + J * X))]

omit [FiniteDimensional ℝ E] in
/-- Differences are contracted by the projection. -/
theorem project_contract {J : D} (hj : ‖J‖ ≤ 1) (X Y : D) :
    ‖project J X - project J Y‖ ≤ ‖X - Y‖ := by
  have he : project J X - project J Y = project J (X - Y) := by
    simp only [project, ← smul_sub, mul_sub, sub_mul]
    module
  rw [he, project, norm_smul]
  norm_num
  have hmul (Z : D) : ‖J * Z * J‖ ≤ ‖Z‖ := calc
    _ ≤ ‖J * Z‖ * ‖J‖ := norm_mul_le _ _
    _ ≤ (1 * ‖Z‖) * 1 := by gcongr; exact (norm_mul_le _ _).trans (by gcongr)
    _ = _ := by ring
  linarith [norm_add_le (X - Y) (J * (X - Y) * J), hmul (X - Y)]

/-- Successive contractive projections accumulate at most half the sum of the defects. -/
theorem project_family (J : ℕ → D) (X : D) (hx : star X = -X) (k : ℕ) {e : ℝ}
    (hj : ∀ i < k, star (J i) = -J i ∧ J i * J i = -1 ∧ ‖J i‖ ≤ 1)
    (ha : ∀ i j, i < j → j < k → J i * J j = -(J j * J i))
    (he : ∀ i < k, ‖X * J i + J i * X‖ ≤ e) :
    ∃ S : D, star S = -S ∧ (∀ i < k, S * J i = -(J i * S)) ∧
      ‖S - X‖ ≤ k * (1 / 2 * e) := by
  induction k with
  | zero => exact ⟨X, hx, by simp, by simp⟩
  | succ k ih =>
    obtain ⟨Y, hy, hY, hd⟩ := ih (fun i hi ↦ hj i (by omega))
      (fun i j hij hjk ↦ ha i j hij (by omega)) (fun i hi ↦ he i (by omega))
    obtain ⟨hsk, hsq, hn⟩ := hj k (by omega)
    refine ⟨project (J k) Y, project_skew hsk hy, ?_, ?_⟩
    · intro i hi
      rcases Nat.lt_succ_iff_lt_or_eq.mp hi with hi | rfl
      · exact project_preserves (ha i k hi (by omega)) (hY i hi)
      · exact project_anti hsq Y
    · have h₁ := project_contract hn Y X
      have h₂ := project_dist hsq hn X
      have h₃ := norm_sub_le_norm_sub_add_norm_sub (project (J k) Y) (project (J k) X) X
      push_cast
      linarith [he k (by omega)]

/-- The binomial inverse square root near the identity, with its commutation and tail bounds. -/
theorem inverse_sqrt_near (G : D) (hs : star G = G) (hg : ‖G - 1‖ < 1 / 2) :
    ∃ F : D, star F = F ∧ F ^ 2 * G = 1 ∧ ‖F - 1‖ ≤ 2 * ‖G - 1‖ ∧
      ∀ C : D, Commute C G → Commute C F := by
  let d := (4⁻¹ : ℝ) • (1 - G)
  have he : (4 : ℕ) • d = 1 - G := by dsimp [d]; module
  have hn : 4 * ‖d‖ = ‖G - 1‖ := by
    simp [d, norm_smul, norm_sub_rev (1 : D) G]
  let q := ‖G - 1‖
  have hq : q < 1 := by dsimp [q]; linarith
  have hg₀ := summable_geometric_of_lt_one (norm_nonneg _) hq
  let term (k : ℕ) := (Nat.choose (2 * k) k : ℝ) • d ^ k
  have hterm (k : ℕ) : ‖term (k + 1)‖ ≤ q ^ (k + 1) := by
    dsimp [term, q]
    rw [norm_smul, Real.norm_natCast, ← hn, mul_pow]
    exact mul_le_mul (by exact_mod_cast Nat.centralBinom_le_four_pow (k + 1))
      (norm_pow_le' _ (by omega)) (norm_nonneg _) (by positivity)
  have hsum : Summable fun k ↦ ‖term k‖ := (summable_nat_add_iff 1).mp
    (((summable_nat_add_iff 1).mpr hg₀).of_nonneg_of_le (fun _ ↦ norm_nonneg _) hterm)
  refine ⟨∑' k, term k, ?_, ?_, ?_, ?_⟩
  · have hd : star d = d := by simp [d, star_smul, hs]
    rw [tsum_star]
    exact tsum_congr fun k ↦ by simp [term, star_smul, hd]
  · have hsq : (∑' k, term k) ^ 2 = ∑' k : ℕ, ((4 : ℕ) • d) ^ k := by
      rw [pow_two, tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hsum hsum]
      apply tsum_congr
      intro n
      calc
        _ = ∑ k ∈ Finset.range (n + 1),
            ((Nat.choose (2 * k) k * Nat.choose (2 * (n - k)) (n - k) : ℕ) : ℝ) • d ^ n := by
          apply Finset.sum_congr rfl
          intro k hk
          dsimp [term]
          rw [smul_mul_assoc, mul_smul_comm, smul_smul, ← pow_add,
            Nat.add_sub_of_le (Nat.le_of_lt_succ (Finset.mem_range.mp hk)), Nat.cast_mul]
        _ = _ := by
          rw [← Finset.sum_smul, ← Nat.cast_sum, N1.centralBinom_convolution]
          simp only [← Nat.cast_smul_eq_nsmul ℝ, Nat.cast_pow, smul_pow]
    rw [hsq, he]
    have hh := geom_series_mul_neg (1 - G) (show ‖1 - G‖ < 1 by rwa [norm_sub_rev])
    simpa using hh
  · rw [hsum.of_norm.tsum_eq_zero_add]
    simp only [term, mul_zero, Nat.choose_zero_right, Nat.cast_one, pow_zero, one_smul,
      add_sub_cancel_left]
    have ht : Summable (fun k : ℕ ↦ ‖term (k + 1)‖) := (summable_nat_add_iff 1).mpr hsum
    calc
      _ ≤ ∑' k : ℕ, ‖term (k + 1)‖ := norm_tsum_le_tsum_norm (f := fun k ↦ term (k + 1)) ht
      _ ≤ ∑' k : ℕ, q ^ (k + 1) := ht.tsum_le_tsum hterm
        ((summable_nat_add_iff 1).mpr hg₀)
      _ = (1 - q)⁻¹ - 1 := by linarith [hg₀.tsum_eq_zero_add,
        tsum_geometric_of_lt_one (norm_nonneg _) hq, show q ^ 0 = 1 from pow_zero _]
      _ ≤ 2 * q := by
        rw [sub_le_iff_le_add, inv_le_iff_one_le_mul₀ (by linarith : 0 < 1 - q)]
        dsimp [q]
        nlinarith [mul_nonneg (norm_nonneg (G - 1)) (show 0 ≤ 1 - 2 * ‖G - 1‖ by linarith)]
  · intro C hC
    have hc : Commute C d := ((Commute.one_right C).sub_right hC).smul_right _
    rw [Commute, SemiconjBy, ← hsum.of_norm.tsum_mul_left, ← hsum.of_norm.tsum_mul_right]
    exact tsum_congr fun k ↦ ((hc.pow_right k).smul_right _).eq

/-- Polar correction for a skew operator close to a near-isometry. -/
theorem polar_skew {B S : D} {u d : ℝ} (hb : ‖B.adjoint * B - 1‖ ≤ u)
    (hu : u ≤ d) (hd : d ≤ 1 / 1000) (hS : star S = -S) (hSB : ‖S - B‖ ≤ 5 * d) :
    ∃ T : D, star T = -T ∧ star T * T = 1 ∧ ‖T - B‖ ≤ 100 * d ∧
      ∀ J : D, S * J = -(J * S) → T * J = -(J * T) := by
  have hd₀ : 0 ≤ d := by linarith [norm_nonneg (S - B)]
  let G := star S * S
  have hB : ‖B‖ ≤ 3 / 2 := by
    have he : ‖B.adjoint * B‖ = ‖B‖ * ‖B‖ := ContinuousLinearMap.norm_adjoint_comp_self B
    have h₁ : ‖(1 : D)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
    nlinarith [norm_sub_norm_le (B.adjoint * B) (1 : D)]
  have hnS : ‖S‖ ≤ 2 := by linarith [norm_sub_norm_le S B]
  have hg : ‖G - 1‖ ≤ 21 * d := by
    have he : G - 1 = star S * (S - B) + star (S - B) * B + (star B * B - 1) := by
      dsimp [G]; rw [star_sub]; noncomm_ring
    have h₁ : ‖star S * (S - B)‖ ≤ 2 * (5 * d) := (norm_mul_le _ _).trans (by
      rw [norm_star]; gcongr)
    have h₂ : ‖star (S - B) * B‖ ≤ (5 * d) * (3 / 2) := (norm_mul_le _ _).trans (by
      rw [norm_star]; gcongr)
    rw [he]
    change ‖star B * B - 1‖ ≤ u at hb
    linarith [norm_add_le (star S * (S - B)) (star (S - B) * B),
      norm_add_le (star S * (S - B) + star (S - B) * B) (star B * B - 1), norm_nonneg (S - B)]
  obtain ⟨F, hF, hFG, hdist, hcomm⟩ := inverse_sqrt_near G (by simp [G]) (by linarith)
  have hSG : Commute S G := by
    change S * (star S * S) = star S * S * S
    rw [hS]; noncomm_ring
  have hSF := (hcomm S hSG).eq
  refine ⟨S * F, ?_, ?_, ?_, ?_⟩
  · simp [star_mul, hS, hF, hSF]
  · rw [star_mul, hF]
    change F * star S * (S * F) = 1
    rw [mul_assoc, ← mul_assoc (star S)]
    change F * (G * F) = 1
    rw [(hcomm G (.refl G)).eq, ← mul_assoc, ← pow_two, hFG]
  · have he : S * F - S = S * (F - 1) := by noncomm_ring
    have h := norm_mul_le S (F - 1)
    have hh : ‖S‖ * ‖F - 1‖ ≤ 2 * (2 * (21 * d)) := by gcongr; linarith
    have hdiff : ‖S * F - S‖ ≤ ‖S‖ * ‖F - 1‖ := by rwa [he]
    linarith [norm_sub_le_norm_sub_add_norm_sub (S * F) S B]
  · intro J hJ
    have hJG : Commute J G := by
      change J * (star S * S) = star S * S * J
      rw [hS]
      linear_combination (norm := noncomm_ring) S * hJ - hJ * S
    rw [mul_assoc, ← (hcomm J hJG).eq, ← mul_assoc, hJ, neg_mul, mul_assoc]

omit [FiniteDimensional ℝ E] in
/-- The anticommutator with an odd product of three contractions. -/
theorem anti_triple_le {A P Q R : D} {e : ℝ} (hp : ‖P‖ ≤ 1) (hq : ‖Q‖ ≤ 1) (hr : ‖R‖ ≤ 1)
    (hP : ‖A * P + P * A‖ ≤ e) (hQ : ‖A * Q + Q * A‖ ≤ e) (hR : ‖A * R + R * A‖ ≤ e) :
    ‖A * (P * Q * R) + P * Q * R * A‖ ≤ 3 * e := by
  have he : A * (P * Q * R) + P * Q * R * A =
      (A * P + P * A) * Q * R - P * (A * Q + Q * A) * R + P * Q * (A * R + R * A) := by
    noncomm_ring
  have right (X Y : D) (h : ‖Y‖ ≤ 1) : ‖X * Y‖ ≤ ‖X‖ := by
    simpa using (norm_mul_le X Y).trans (mul_le_mul_of_nonneg_left h (norm_nonneg _))
  have left (X Y : D) (h : ‖X‖ ≤ 1) : ‖X * Y‖ ≤ ‖Y‖ := by
    simpa using (norm_mul_le X Y).trans (mul_le_mul_of_nonneg_right h (norm_nonneg _))
  rw [he]
  refine (norm_add_le _ _).trans ((add_le_add (norm_sub_le _ _) le_rfl).trans ?_)
  linarith [(right ((A * P + P * A) * Q) R hr).trans ((right _ Q hq).trans hP),
    (right (P * (A * Q + Q * A)) R hr).trans ((left P _ hp).trans hQ),
    (left (P * Q) _ ((right P Q hq).trans hp)).trans hR]

/-- An involution has a unit eigenvector with the opposite eigenspace of at most half dimension. -/
theorem choose_sign (K : Module.End ℝ E) (hk : K * K = 1) (hn : 0 < Module.finrank ℝ E) :
    ∃ s : ℝ, (s = 1 ∨ s = -1) ∧ 2 * Module.finrank ℝ (K.eigenspace (-s)) ≤ Module.finrank ℝ E ∧
      ∃ v : E, ‖v‖ = 1 ∧ K v = s • v := by
  have hK (v : E) : K (K v) = v := LinearMap.congr_fun hk v
  have he : IsCompl (K.eigenspace 1) (K.eigenspace (-1)) := by
    constructor
    · rw [Submodule.disjoint_def]
      intro x hx hy
      rw [Module.End.mem_eigenspace_iff] at hx hy
      simp only [one_smul, neg_one_smul] at hx hy
      have hh := hx.symm.trans hy
      calc
        x = (2⁻¹ : ℝ) • (x + x) := by module
        _ = 0 := by conv_lhs => arg 2; rhs; rw [hh]
                    simp
    · rw [codisjoint_iff, eq_top_iff]
      intro x _
      apply Submodule.mem_sup.mpr
      refine ⟨(2⁻¹ : ℝ) • (x + K x), ?_, (2⁻¹ : ℝ) • (x - K x), ?_, by module⟩
      · simp [hK, add_comm]
      · simp [hK]
  have hsum := Submodule.finrank_add_eq_of_isCompl he
  have choose (s : ℝ) (hbig : 0 < Module.finrank ℝ (K.eigenspace s)) :
      ∃ v : E, ‖v‖ = 1 ∧ K v = s • v := by
    have := Module.nontrivial_of_finrank_pos hbig
    obtain ⟨v, hv⟩ := exists_norm_eq (K.eigenspace s) (show (0 : ℝ) ≤ 1 by norm_num)
    exact ⟨v, hv, Module.End.mem_eigenspace_iff.mp v.property⟩
  rcases le_total (Module.finrank ℝ (K.eigenspace 1)) (Module.finrank ℝ (K.eigenspace (-1))) with
    h | h
  · refine ⟨-1, Or.inr rfl, ?_, choose _ (by omega)⟩
    rw [neg_neg]
    omega
  · exact ⟨1, Or.inl rfl, by omega, choose _ (by omega)⟩

/-- Extending by four leading zero coordinates identifies the tail directions. -/
noncomputable def tailMap (n : ℕ) :
    EuclideanSpace ℝ (Fin (n - 4)) →ₗ[ℝ] EuclideanSpace ℝ (Fin n) :=
  (WithLp.linearEquiv 2 ℝ _).symm.toLinearMap ∘ₗ
    LinearMap.pi (fun i : Fin n ↦ if h : 4 ≤ i.val then
      LinearMap.proj (R := ℝ) (ι := Fin (n - 4)) (φ := fun _ ↦ ℝ) ⟨i.val - 4, by omega⟩ else 0)
    ∘ₗ (WithLp.linearEquiv 2 ℝ _).toLinearMap

/-- Extension by zero is injective. -/
theorem tail_injective (n : ℕ) : Function.Injective (tailMap n) := by
  intro x y he
  ext i
  have h := congrArg (fun z : EuclideanSpace ℝ (Fin n) ↦ z ⟨i.val + 4, by omega⟩) he
  simpa [tailMap] using h

/-- The first four coordinates of every tail direction vanish. -/
theorem tail_apply_zero {n : ℕ} (x : EuclideanSpace ℝ (Fin (n - 4))) (i : Fin n) (hi : i.val < 4) :
    tailMap n x i = 0 := by simp [tailMap, show ¬4 ≤ i.val by omega]

/-- A near-isometry cannot send a unit eigenvector back into the same sign space if
its anticommutator with the involution is small. -/
theorem impossible_eigen_image {A K : D} {v : E} {s u : ℝ} (hs : s = 1 ∨ s = -1)
    (hv : ‖v‖ = 1) (hKv : K v = s • v) (hw : K (A v) = s • A v)
    (hg : ‖A.adjoint * A - 1‖ ≤ u) (hu : u ≤ 1 / 4) (ha : ‖A * K + K * A‖ ≤ 1 / 4) : False := by
  have he : (A * K + K * A) v = s • A v + s • A v := by
    change A (K v) + K (A v) = _
    rw [hKv, map_smul, hw]
  have h₁ := (A * K + K * A).le_opNorm v
  rw [he, ← add_smul, norm_smul, hv, mul_one] at h₁
  have hs₂ : ‖s + s‖ = 2 := by rcases hs with rfl | rfl <;> norm_num
  rw [hs₂] at h₁
  have h₂ := (A.adjoint * A - 1).le_opNorm v
  change ‖A.adjoint (A v) - v‖ ≤ _ at h₂
  rw [hv, mul_one, norm_sub_rev] at h₂
  have hA := norm_le_two hg (by linarith)
  have h₃ : ‖A.adjoint (A v)‖ ≤ 2 * ‖A v‖ := (A.adjoint.le_opNorm _).trans (by
    change ‖star A‖ * _ ≤ _
    rw [norm_star]; gcongr)
  linarith [norm_sub_norm_le v (A.adjoint (A v))]

end AlmostIdempotent.N2.ApproxHurwitz.Dimension
