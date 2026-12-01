/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.PolynomialCokernel
public import Mathlib.Topology.ContinuousMap.Algebra
import Mathlib.RingTheory.Polynomial.Basic

/-!
# Multiplication by a polynomial matrix in remainder coordinates

## Implementation notes

The monomial basis identifies the quotient by a monic polynomial of degree
`D` with `D` scalar coordinates, including when `D = 0`. To prove continuity
we divide once over the ring of continuous functions and specialize.
-/

@[expose] public section

open Module Polynomial
open scoped Pointwise

namespace Matrix

variable {ι : Type*}

/-- Matrix of multiplication modulo a monic polynomial in the coefficient basis. -/
noncomputable def modMonicMatrix {R : Type*} [CommRing R] (M : Matrix ι ι R[X]) (q : R[X])
    (D : ℕ) : Matrix (ι × Fin D) (ι × Fin D) R :=
  fun i j => ((M i.1 j.1 * X ^ (j.2 : ℕ)) %ₘ q).coeff i.2

/-- Coefficient coordinates of the componentwise monic remainder. -/
private noncomputable def reduceCoeffs (q : ℂ[X]) (D : ℕ) :
    (ι → ℂ[X]) →ₗ[ℂ] (ι × Fin D → ℂ) where
  toFun x i := ((x i.1) %ₘ q).coeff i.2
  map_add' x y := by ext; simp [add_modByMonic]
  map_smul' c x := by ext; simp [smul_modByMonic]

/-- Reconstruct the polynomial vector from its monomial coefficients. -/
private noncomputable def assembleCoeffs {D : ℕ} (x : ι × Fin D → ℂ) (i : ι) : ℂ[X] :=
  ∑ j : Fin D, monomial (j : ℕ) (x (i, j))

/-- Assembling a coefficient vector gives a section of reduction. -/
private theorem reduce_assemble {q : ℂ[X]} (hq : q.Monic) {D : ℕ} (hd : q.natDegree = D)
    (x : ι × Fin D → ℂ) : reduceCoeffs q D (assembleCoeffs x) = x := by
  ext ⟨i, j⟩
  change ((assembleCoeffs x i) %ₘ q).coeff j = _
  rw [(modByMonic_eq_self_iff hq).mpr]
  · exact congrFun ((degreeLTEquiv ℂ D).apply_symm_apply (fun j => x (i, j))) j
  · rw [degree_eq_natDegree hq.ne_zero, hd]
    exact mem_degreeLT.mp ((degreeLTEquiv ℂ D).symm (fun j => x (i, j))).property

/-- Reduction followed by assembly computes the componentwise remainder. -/
private theorem assemble_reduce {q : ℂ[X]} (hq : q.Monic) {D : ℕ} (hd : q.natDegree = D)
    (v : ι → ℂ[X]) (i : ι) :
    assembleCoeffs (reduceCoeffs q D v) i = (v i) %ₘ q :=
  sum_modByMonic_coeff hq (hd ▸ degree_le_natDegree)

/-- A polynomial vector reduces to zero exactly when it is a scalar multiple of the modulus. -/
private theorem reduce_eq_zero {q : ℂ[X]} (hq : q.Monic) {D : ℕ} (hd : q.natDegree = D)
    (v : ι → ℂ[X]) :
    reduceCoeffs q D v = 0 ↔ ∃ w, v = q • w := by
  constructor
  · intro h
    have hz (i : ι) : q ∣ v i := (modByMonic_eq_zero_iff_dvd hq).mp (by
      rw [← assemble_reduce hq hd v i, h]; simp [assembleCoeffs])
    choose w hw using hz
    exact ⟨w, funext hw⟩
  · rintro ⟨w, rfl⟩
    ext ⟨i, j⟩
    simp [reduceCoeffs, smul_eq_mul, self_mul_modByMonic hq]

variable [Fintype ι]

/-- A column computation identifies the matrix action on assembled polynomial vectors. -/
private theorem modMonicMatrix_mulVec_assemble (M : Matrix ι ι ℂ[X]) (q : ℂ[X]) {D : ℕ}
    (v : ι × Fin D → ℂ) :
    M.modMonicMatrix q D *ᵥ v = reduceCoeffs q D (M *ᵥ assembleCoeffs v) := by
  ext ⟨i, j⟩
  change _ = ((_ : ℂ[X]) %ₘ q).coeff j
  simp only [modMonicMatrix, mulVec, dotProduct, Fintype.sum_prod_type, assembleCoeffs,
    ← C_mul_X_pow_eq_monomial, Finset.mul_sum, ← smul_eq_C_mul]
  change _ = ((lcoeff ℂ j).comp (modByMonicHom q)) _
  simp [mul_comm]

/-- Multiplication commutes with reduction to coefficient coordinates. -/
private theorem modMonicMatrix_mulVec_reduce (M : Matrix ι ι ℂ[X]) {q : ℂ[X]} (hq : q.Monic)
    {D : ℕ} (hd : q.natDegree = D) (v : ι → ℂ[X]) :
    M.modMonicMatrix q D *ᵥ reduceCoeffs q D v = reduceCoeffs q D (M *ᵥ v) := by
  rw [modMonicMatrix_mulVec_assemble, ← sub_eq_zero, ← map_sub, ← Matrix.mulVec_sub,
    reduce_eq_zero hq hd]
  have hv : assembleCoeffs (reduceCoeffs q D v) - v = q • (fun i => -(v i /ₘ q)) := by
    funext i
    simp [assemble_reduce hq hd, modByMonic_eq_sub_mul_div, smul_eq_mul]
  rw [hv, Matrix.mulVec_smul]
  exact ⟨_, rfl⟩

/-- Remainder coordinates give the same cokernel as adjoining scalar multiples of the
modulus to the polynomial relations. -/
theorem finrank_quotient_modMonicMatrix (M : Matrix ι ι ℂ[X]) {q : ℂ[X]} (hq : q.Monic)
    {D : ℕ} (hd : q.natDegree = D) :
    finrank ℂ ((ι × Fin D → ℂ) ⧸ LinearMap.range (M.modMonicMatrix q D).mulVecLin) =
      finrank ℂ ((ι → ℂ[X]) ⧸ M.polyRelations q) := by
  let L := LinearMap.range (M.modMonicMatrix q D).mulVecLin
  let f := L.mkQ.comp (reduceCoeffs q D)
  have he : LinearMap.ker f = (M.polyRelations q).restrictScalars ℂ := by
    ext v
    change L.mkQ (reduceCoeffs q D v) = 0 ↔ v ∈ M.polyRelations q
    rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]
    constructor
    · rintro ⟨w, hw⟩
      change M.modMonicMatrix q D *ᵥ w = _ at hw
      rw [modMonicMatrix_mulVec_assemble] at hw
      obtain ⟨z, hz⟩ := (reduce_eq_zero hq hd (v - M *ᵥ assembleCoeffs w)).mp (by simp [hw])
      exact Submodule.mem_sup.mpr ⟨_, ⟨assembleCoeffs w, rfl⟩, q • z,
        Submodule.smul_mem_pointwise_smul _ _ _ trivial, by
          rw [← hz]; change _ + (v - M *ᵥ _) = v; abel⟩
    · intro hv
      obtain ⟨x, ⟨w, rfl⟩, y, hy, rfl⟩ := Submodule.mem_sup.mp hv
      obtain ⟨z, _, rfl⟩ := (Submodule.mem_smul_pointwise_iff_exists _ _ _).mp hy
      refine ⟨reduceCoeffs q D w, ?_⟩
      rw [map_add, (reduce_eq_zero hq hd _).mpr ⟨z, rfl⟩, add_zero]
      exact modMonicMatrix_mulVec_reduce M hq hd w
  have hs : Function.Surjective f :=
    L.mkQ_surjective.comp fun x => ⟨_, reduce_assemble hq hd x⟩
  rw [← (f.quotKerEquivOfSurjective hs).finrank_eq, he,
    (Submodule.Quotient.restrictScalarsEquiv ℂ _).finrank_eq]

/-- Multiplication of polynomial matrices descends to multiplication in remainder coordinates. -/
theorem modMonicMatrix_mul (M N : Matrix ι ι ℂ[X]) {q : ℂ[X]} (hq : q.Monic)
    {D : ℕ} (hd : q.natDegree = D) :
    (M * N).modMonicMatrix q D = M.modMonicMatrix q D * N.modMonicMatrix q D := by
  apply Matrix.toLin'.injective
  apply LinearMap.ext
  intro v
  obtain ⟨w, rfl⟩ : ∃ w, reduceCoeffs q D w = v := ⟨_, reduce_assemble hq hd v⟩
  change _ *ᵥ _ = _ *ᵥ _
  rw [← mulVec_mulVec, modMonicMatrix_mulVec_reduce _ hq hd, modMonicMatrix_mulVec_reduce _ hq hd,
    modMonicMatrix_mulVec_reduce _ hq hd, mulVec_mulVec]

/-- The identity acts as the identity on the coefficient quotient. -/
theorem modMonicMatrix_one [DecidableEq ι] {q : ℂ[X]} (hq : q.Monic)
    {D : ℕ} (hd : q.natDegree = D) :
    (1 : Matrix ι ι ℂ[X]).modMonicMatrix q D = 1 := by
  apply Matrix.toLin'.injective
  apply LinearMap.ext
  intro v
  obtain ⟨w, rfl⟩ : ∃ w, reduceCoeffs q D w = v := ⟨_, reduce_assemble hq hd v⟩
  change _ *ᵥ _ = _ *ᵥ _
  rw [modMonicMatrix_mulVec_reduce _ hq hd, one_mulVec, one_mulVec]

/-- Polynomial division by a fixed-degree monic family is continuous in all coefficients. -/
theorem continuous_modMonicMatrix {Y : Type*} [TopologicalSpace Y]
    (M : Y → Matrix ι ι ℂ[X]) (q : Y → ℂ[X]) {b D : ℕ}
    (hb : ∀ x i j, (M x i j).natDegree ≤ b)
    (hM : ∀ i j n, Continuous fun x => (M x i j).coeff n)
    (hq : ∀ x, (q x).Monic) (hd : ∀ x, (q x).natDegree = D)
    (hc : ∀ n, Continuous fun x => (q x).coeff n) :
    Continuous fun x => (M x).modMonicMatrix (q x) D := by
  let ev (x : Y) := (ContinuousMap.evalAlgHom ℂ ℂ x).toRingHom
  let c (n : ℕ) : C(Y, ℂ) := ⟨_, hc n⟩
  let g : C(Y, ℂ)[X] := X ^ D + ∑ n : Fin D, C (c n) * X ^ (n : ℕ)
  have hg : g.Monic := monic_X_pow_add (degree_sum_fin_lt _)
  have hg' (x : Y) : g.map (ev x) = q x := by
    conv_rhs => rw [(hq x).as_sum, hd x, ← Fin.sum_univ_eq_sum_range]
    simp [g, ev, c, Polynomial.map_sum]
  apply continuous_matrix
  intro i j
  let m (n : ℕ) : C(Y, ℂ) := ⟨_, hM i.1 j.1 n⟩
  let f : C(Y, ℂ)[X] := ∑ n ∈ Finset.range (b + 1), monomial n (m n)
  have hf (x : Y) : f.map (ev x) = M x i.1 j.1 := by
    conv_rhs => rw [(M x i.1 j.1).as_sum_range' _ (Nat.lt_succ_of_le (hb x _ _))]
    simp [f, ev, m, Polynomial.map_sum]
  apply (((f * X ^ (j.2 : ℕ)) %ₘ g).coeff i.2).continuous.congr
  intro x
  change (ev x) _ = _
  rw [← coeff_map, map_modByMonic _ hg, Polynomial.map_mul, Polynomial.map_pow, map_X, hf, hg']
  rfl

end Matrix
