/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import Mathlib.Analysis.Normed.Module.FiniteDimension
public import Mathlib.Topology.Algebra.InfiniteSum.Module
public import Mathlib.Analysis.RCLike.Lemmas
public import Mathlib.Analysis.InnerProductSpace.Adjoint

/-!
# The spectral idempotent and the range algebra (`dictionary.tex`, section 1)

For a linear `Φ` on `B(H)` put `T = Φ` (as a continuous linear map) and
`P = ½ (1 + (2T - 1) S)`, `S = ∑ₖ C(2k, k) (T - T²)ᵏ`. Since `(1 - x)^{-1/2} = ∑ₖ C(2k,k) (x/4)ᵏ`,
`S = (1 - 4(T - T²))^{-1/2}` by its binomial series whenever `‖T - T²‖ < 1/4`; this is Kitaev's
`θ(2Φ - 1)` (his Prop. 3.1). Outside the convergence range `tsum` returns `0` and the definition
has no meaning; every theorem about it assumes `‖Φ² - Φ‖ ≤ η < 1/4`.

The range algebra is `R = P(B(H)_sa)` with `a • b = P(a ∘ b)`, a real subspace of `B(H)` with
the subtype norm and the Loewner order. To keep the definition total and free of proof
obligations, `P` is applied to self-adjoint elements as `herm ∘ P ∘ herm`,
`herm X = ½ (X + X*)`, which equals `P` on `B(H)_sa` once one knows that `P` preserves
self-adjointness (proved, and stated in the main theorem N1).
-/

@[expose] public section

namespace AlmostIdempotent

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- The spectral idempotent `P = ½ (1 + (2Φ - 1) ∑ₖ C(2k, k) (Φ - Φ²)ᵏ)` of `Φ`, as a continuous
linear map on `B(H)`. -/
noncomputable def spectralIdempotentCLM (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) :
    (E →L[ℂ] E) →L[ℂ] (E →L[ℂ] E) :=
  let T := LinearMap.toContinuousLinearMap Φ
  (2⁻¹ : ℂ) • (1 + (2 • T - 1) * ∑' k : ℕ, ((Nat.choose (2 * k) k : ℂ)) • (T - T ^ 2) ^ k)

/-- The spectral idempotent of `Φ` as a linear map. -/
noncomputable def spectralIdempotent (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) :
    (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E) :=
  (spectralIdempotentCLM Φ).toLinearMap

/-- The hermitian part `X ↦ ½ (X + X*)`, a real-linear map on `B(H)`. -/
noncomputable def hermPart : (E →L[ℂ] E) →ₗ[ℝ] (E →L[ℂ] E) where
  toFun X := (2⁻¹ : ℝ) • (X + star X)
  map_add' X Y := by rw [star_add, add_add_add_comm, smul_add]
  map_smul' c X := by
    rw [RingHom.id_apply, star_smul, star_trivial, ← smul_add, smul_comm]

/-- The spectral idempotent on hermitian elements: `X ↦ herm (P (herm X))`, a real-linear map on
`B(H)` that agrees with `P` on `B(H)_sa` (see the module docstring) and has hermitian values. -/
noncomputable def spectralIdempotentSA (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) :
    (E →L[ℂ] E) →ₗ[ℝ] (E →L[ℂ] E) :=
  hermPart ∘ₗ ((spectralIdempotent Φ).restrictScalars ℝ) ∘ₗ hermPart

/-- The range algebra `R = P(B(H)_sa)`, a real subspace of `B(H)`. -/
noncomputable def rangeAlgebra (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) : Submodule ℝ (E →L[ℂ] E) :=
  LinearMap.range (spectralIdempotentSA Φ)

/-- The product `a • b = P(a ∘ b)` on the range algebra, as a bilinear map. -/
noncomputable def rangeMul (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) :
    rangeAlgebra Φ →ₗ[ℝ] rangeAlgebra Φ →ₗ[ℝ] rangeAlgebra Φ :=
  LinearMap.mk₂ ℝ
    (fun a b ↦ ⟨spectralIdempotentSA Φ ((2⁻¹ : ℝ) • ((a : E →L[ℂ] E) * b + (b : E →L[ℂ] E) * a)),
      LinearMap.mem_range_self _ _⟩)
    (by
      intro a₁ a₂ b
      apply Subtype.ext
      simp only [Submodule.coe_add, add_mul, mul_add, smul_add, map_add]
      abel)
    (by
      intro c a b
      apply Subtype.ext
      simp only [Submodule.coe_smul, smul_mul_assoc, mul_smul_comm, ← smul_add,
        smul_comm (2⁻¹ : ℝ) c, map_smul])
    (by
      intro a b₁ b₂
      apply Subtype.ext
      simp only [Submodule.coe_add, add_mul, mul_add, smul_add, map_add]
      abel)
    (by
      intro c a b
      apply Subtype.ext
      simp only [Submodule.coe_smul, smul_mul_assoc, mul_smul_comm, ← smul_add,
        smul_comm (2⁻¹ : ℝ) c, map_smul])

/-- The unit of the range algebra, `P 1` (which equals `1`). -/
noncomputable def rangeOne (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) : rangeAlgebra Φ :=
  ⟨spectralIdempotentSA Φ 1, LinearMap.mem_range_self _ _⟩

end AlmostIdempotent
