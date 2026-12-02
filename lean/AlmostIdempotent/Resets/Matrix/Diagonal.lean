/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Correction
public import Mathlib.Algebra.BigOperators.Pi
public import Mathlib.Analysis.Normed.Module.RCLike.Basic

/-!
# Extension from a spectral diagonal

## Implementation notes

The coefficients of a permutation-equivariant linear map have two orbits, the diagonal
and its complement. This gives an equivariant extension using only the ordinary real trace.
Polarization requires independent normalization of the two arguments in the JB norm.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- An endomorphism commuting with every coordinate permutation is a linear combination
of the identity and the sum of the entries times the unit. -/
private theorem permutation_endomorphism {n : ℕ} (hn : 2 ≤ n) (U : Diag n →ₗ[ℝ] Diag n)
    (hU : ∀ (π : Equiv.Perm (Fin n)) x, U (x ∘ π) = (U x) ∘ π) :
    ∃ a b : ℝ, ∀ x, U x = a • x + (b * ∑ i, x i) • 1 := by
  classical
  let e (i : Fin n) : Diag n := Pi.single i 1
  let k (i j : Fin n) := U (e j) i
  have inv (π : Equiv.Perm (Fin n)) (i j : Fin n) : k (π i) (π j) = k i j := by
    have h : e (π j) ∘ π = e j := by ext t; simp [e, Pi.single_apply]
    simpa [k, h, Function.comp_apply] using (congrFun (hU π (e (π j))) i).symm
  let i₀ : Fin n := ⟨0, by omega⟩
  let j₀ : Fin n := ⟨1, by omega⟩
  have h₀ : i₀ ≠ j₀ := fun h ↦ by have := congrArg Fin.val h; simp [i₀, j₀] at this
  let a := k i₀ i₀
  let b := k i₀ j₀
  have coeff (i j : Fin n) : k i j = if i = j then a else b := by
    let π := Equiv.swap i₀ i
    have hi : π i₀ = i := Equiv.swap_apply_left ..
    by_cases h : i = j
    · subst j
      simpa [hi, a] using inv π i₀ i₀
    · have h' : π j₀ ≠ i := hi ▸ π.injective.ne h₀.symm
      let σ := Equiv.swap (π j₀) j
      have hh := inv (π.trans σ) i₀ j₀
      simpa [Equiv.trans_apply, hi, σ, Equiv.swap_apply_of_ne_of_ne h'.symm h, b, h] using hh
  refine ⟨a - b, b, fun x ↦ funext fun i ↦ ?_⟩
  have hx (j : Fin n) : x j * k i j =
      (if j = i then (a - b) * x i else 0) + b * x j := by
    rw [coeff]
    by_cases h : i = j
    · subst j; simp; ring
    · simp [h, Ne.symm h, mul_comm]
  calc
    U x i = U (∑ j, x j • e j) i := congrArg (fun z ↦ U z i) (pi_eq_sum_univ' x)
    _ = ∑ j, x j * k i j := by simp [k, Finset.sum_apply]
    _ = _ := by simp [hx, Finset.sum_add_distrib, Finset.mul_sum]

variable {J : Type*} [UnitalJBAlgebra J]

/-- The diagonal is closed under equivariant normalized cochains if its pointwise
stabilizer has exactly the diagonal as fixed subspace. -/
theorem diagonalOutput_of_fixed {n : ℕ} {G : Set (J ≃ₗ[ℝ] J)} (d : Diag n →ₗᵢ[ℝ] J)
    (r : J →ₗ[ℝ] Diag n)
    (hf : ∀ x, (∀ g ∈ G, (∀ z, g (d z) = d z) → g x = x) → d (r x) = x)
    (C : Product J) (hc : ∀ g ∈ G, ∀ x y, C (g x) (g y) = g (C x y)) (x y : Diag n) :
    d (r (C (d x) (d y))) = C (d x) (d y) :=
  hf _ fun g hg h ↦ by rw [← hc g hg, h, h]

/-- Diagonal data needed to pass the coordinate estimate to the full algebra. The last three
conditions are supplied respectively by sign conjugations, permutations and diagonalization. -/
structure SpectralDiagonal (G : Set (J ≃ₗ[ℝ] J)) (n : ℕ) where
  /-- Inclusion of the real diagonal. -/
  incl : Diag n →ₗᵢ[ℝ] J
  /-- Diagonal coordinates, used only on elements known to be diagonal. -/
  read : J →ₗ[ℝ] Diag n
  /-- The inclusion takes the coordinate unit to the unit. -/
  one_eq : incl 1 = 1
  /-- Products of diagonals are coordinatewise. -/
  mul_eq : ∀ x y, incl (x * y) = incl x * incl y
  /-- Reading the diagonal recovers its entries. -/
  left_inv : ∀ z, read (incl z) = z
  /-- Real trace. -/
  tr : J →ₗ[ℝ] ℝ
  /-- Trace agrees with the sum of the coordinates on diagonals. -/
  tr_diag : ∀ z, tr (incl z) = ∑ i, z i
  /-- The group acts isometrically by unital trace-preserving Jordan maps. -/
  action : ∀ g ∈ G, g 1 = 1 ∧ (∀ x y, g (x * y) = g x * g y) ∧
    (∀ x, ‖g x‖ = ‖x‖) ∧ (∀ x, tr (g x) = tr x)
  /-- Equivariant normalized cochains take pairs of diagonals to diagonals. -/
  closed : ∀ C : Product J, (∀ x y, C x y = C y x) → (∀ x, C 1 x = 0) →
    (∀ g ∈ G, ∀ x y, C (g x) (g y) = g (C x y)) → ∀ x y,
      incl (read (C (incl x) (incl y))) = C (incl x) (incl y)
  /-- Every permutation acts on the diagonal. -/
  perm : ∀ π : Equiv.Perm (Fin n), ∃ g ∈ G, ∀ z, g (incl z) = incl (z ∘ π)
  /-- Every element belongs to the orbit of the diagonal. -/
  spectral : ∀ x, ∃ g ∈ G, ∃ z, x = g (incl z)

/-- Polarization with the factor two valid in arbitrary real norms. -/
private theorem bilinear_bound_of_square (B : Product J) (hs : ∀ x y, B x y = B y x)
    {k : ℝ} (hk : 0 ≤ k) (h : ∀ x, ‖B x x‖ ≤ k * ‖x‖ ^ 2) (x y : J) :
    ‖B x y‖ ≤ 2 * k * ‖x‖ * ‖y‖ := by
  have unit (u v : J) (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) : ‖B u v‖ ≤ 2 * k := by
    have he : (4 : ℝ) • B u v = B (u + v) (u + v) - B (u - v) (u - v) := by
      simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hs v u]
      module
    have hnorm := (norm_sub_le (B (u + v) (u + v)) (B (u - v) (u - v))).trans
      (add_le_add (h _) (h _))
    rw [← he, norm_smul] at hnorm
    norm_num at hnorm
    have h₁ : ‖u + v‖ ≤ 2 := by linarith [norm_add_le u v]
    have h₂ : ‖u - v‖ ≤ 2 := by linarith [norm_sub_le u v]
    nlinarith [mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) h₁ 2) hk,
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) h₂ 2) hk]
  obtain rfl | hx := eq_or_ne x 0
  · simp
  obtain rfl | hy := eq_or_ne y 0
  · simp
  have h' := unit (‖x‖⁻¹ • x) (‖y‖⁻¹ • y) (norm_smul_inv_norm hx) (norm_smul_inv_norm hy)
  simp [norm_smul] at h'
  field_simp [norm_ne_zero_iff.mpr hx, norm_ne_zero_iff.mpr hy] at h'
  linarith

/-- For a spectral diagonal with at least two coordinates, extend the permutation-equivariant
correction by the real trace and polarize its defect on squares. -/
theorem SpectralDiagonal.invariantCorrection {n : ℕ} (hn : 2 ≤ n)
    {G : Set (J ≃ₗ[ℝ] J)} (d : SpectralDiagonal G n) : InvariantCorrection G := by
  intro C b D hb hD hs he hC hF hg
  let I := d.incl.toLinearMap
  let P := ((C.comp I).compl₂ I).compr₂ d.read
  have hP (x y : Diag n) : d.incl (P x y) = C (d.incl x) (d.incl y) :=
    d.closed C hs he hg x y
  have hvar (x y : Diag n) :
      d.incl (firstVariation P x y) = firstVariation C (d.incl x) (d.incl y) := by
    simp only [firstVariation, map_add, map_sub, d.mul_eq, hP]
  have hperm (π : Equiv.Perm (Fin n)) (x y : Diag n) :
      P (x ∘ π) (y ∘ π) = (P x y) ∘ π := by
    obtain ⟨g, h, hπ⟩ := d.perm π
    apply d.incl.injective
    rw [← hπ (P x y), hP, hP, ← hπ x, ← hπ y, hg g h]
  obtain ⟨U, hU, hUb, hUπ, hUD⟩ := diagonalCorrection P
    (fun x y ↦ d.incl.injective (by rw [hP, hP, hs]))
    (fun x ↦ d.incl.injective (by rw [hP, d.one_eq, he, map_zero]))
    (fun x y ↦ by simpa only [← hP, d.incl.norm_map] using hC (d.incl x) (d.incl y))
    (fun x y ↦ by simpa only [← hvar, d.incl.norm_map] using hF (d.incl x) (d.incl y)) hperm
  obtain ⟨α, β, hα⟩ := permutation_endomorphism hn U hUπ
  let V : J →ₗ[ℝ] J := α • LinearMap.id + β • d.tr.smulRight 1
  have hV (z : Diag n) : V (d.incl z) = d.incl (U z) := by
    simp [V, hα, d.tr_diag, d.one_eq, smul_smul]
  have hVg (g : J ≃ₗ[ℝ] J) (h : g ∈ G) (x : J) : V (g x) = g (V x) := by
    obtain ⟨h1, _, _, htr⟩ := d.action g h
    simp [V, htr, h1]
  let m := LinearMap.mul ℝ J
  let R := C - differential m V
  have hR (x y : J) : R x y = C x y - coboundary V x y := rfl
  have hRs (x y : J) : R x y = R y x := by
    rw [hR, hR, hs, coboundary, coboundary, mul_comm x y, mul_comm (V x) y, mul_comm x (V y)]
    abel
  have hRg (g : J ≃ₗ[ℝ] J) (h : g ∈ G) (x y : J) : R (g x) (g y) = g (R x y) := by
    obtain ⟨_, hm, _, _⟩ := d.action g h
    simp only [hR, coboundary, map_sub, hg g h, ← hm, hVg g h]
  have hRD (x : Diag n) : R (d.incl x) (d.incl x) = d.incl (P x x - coboundary U x x) := by
    simp only [hR, coboundary, map_sub, d.mul_eq, hP, ← hV]
  refine ⟨V, ?_, ?_, ?_⟩
  · rw [← d.one_eq, hV, hU, map_zero]
  · intro x
    obtain ⟨g, h, z, rfl⟩ := d.spectral x
    simpa only [hVg g h, hV, (d.action g h).2.2.1, d.incl.norm_map] using hUb z
  · intro x y
    have hsq (z : J) : ‖R z z‖ ≤ (4 * D) * ‖z‖ ^ 2 := by
      obtain ⟨g, h, t, rfl⟩ := d.spectral z
      simpa only [hRg g h, hRD, (d.action g h).2.2.1, d.incl.norm_map, sq, mul_assoc]
        using hUD t t
    have hh := bilinear_bound_of_square R hRs (by positivity) hsq x y
    change ‖R x y‖ ≤ _
    calc
      _ ≤ _ := hh
      _ = _ := by ring

end AlmostIdempotent.N2
