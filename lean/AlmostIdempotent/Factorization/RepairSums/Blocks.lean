/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# Scalar weights on the central block units

## Implementation notes

The four special coordinate families are indexed by their disjoint sum. Multiplication by
a central scalar vector scales each block and kills the exceptional component.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ}

/-- Compression by a self-adjoint operator, followed by the positive ambient map. -/
noncomputable def compress (h : Data Φ η) (e : SA E) : SA E →ₗ[ℝ] SA E := by
  let C : SA E →ₗ[ℝ] SA E :=
    { toFun := fun x : SA E ↦ ⟨(e : Op E) * (x : Op E) * (e : Op E), by
        change IsSelfAdjoint ((e : Op E) * (x : Op E) * (e : Op E))
        simp only [IsSelfAdjoint, star_mul, e.property.star_eq, x.property.star_eq, mul_assoc]⟩
      map_add' := fun x y ↦ Subtype.ext (by
        change (e : Op E) * ((x : Op E) + (y : Op E)) * (e : Op E) = _
        rw [mul_add, add_mul]; rfl)
      map_smul' := fun t x ↦ Subtype.ext (by
        change (e : Op E) * (t • (x : Op E)) * (e : Op E) = _
        rw [mul_smul_comm, smul_mul_assoc]; rfl) }
  exact (onSA h.positive).comp C

/-- Compression preserves the operator cone. -/
theorem compress_pos (h : Data Φ η) (e x : SA E) (hx : 0 ≤ x) :
    0 ≤ compress h e x := by
  change 0 ≤ Φ ((e : Op E) * (x : Op E) * (e : Op E))
  exact h.positive _ (e.property.conjugate_nonneg hx)

/-- The finite index set of the four special block families. -/
abbrev Block (s : ModelSpec) :=
  Fin s.spin.length ⊕ Fin s.real.length ⊕ Fin s.complex.length ⊕ Fin s.quaternion.length

/-- The component of a model element supported on one entire block. -/
noncomputable def part (i : Block s) (x : JBModel s) : JBModel s :=
  i.elim (fun i ↦ spinInsert i (spinGet i x)) (Sum.elim (fun i ↦ realInsert i (realGet i x))
    (Sum.elim (fun i ↦ complexInsert i (complexGet i x))
      (fun i ↦ quaternionInsert i (quaternionGet i x))))

/-- Scale each special block by the corresponding scalar, setting the exceptional part to zero. -/
noncomputable def weights (x : JBModel s) : (Block s → ℝ) →ₗ[ℝ] JBModel s where
  toFun c := (fun i ↦ c (.inl i) • x.1 i,
    fun i ↦ c (.inr (.inl i)) • x.2.1 i, fun i ↦ c (.inr (.inr (.inl i))) • x.2.2.1 i,
    fun i ↦ c (.inr (.inr (.inr i))) • x.2.2.2.1 i, 0)
  map_add' c d := by ext <;> simp [add_smul]
  map_smul' t c := by ext <;> simp [smul_smul]

/-- A single weight picks out the supported component. -/
theorem weights_single (x : JBModel s) (i : Block s) :
    weights x (Pi.single i 1) = part i x := by
  classical
  rcases i with i | i | i | i <;>
    refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ ?_))) <;> funext j <;>
    first
    | rfl
    | by_cases h : j = i <;> subst_vars <;>
      simp_all [weights, part, spinInsert, spinGet, realInsert, realGet, complexInsert, complexGet,
        quaternionInsert, quaternionGet, Pi.single_apply]
    | simp [weights, part, spinInsert, realInsert, complexInsert, quaternionInsert, Pi.single_apply]

/-- Blockwise weighting is contractive for the two supremum norms. -/
theorem weights_bound (x : JBModel s) (c : Block s → ℝ) :
    ‖weights x c‖ ≤ ‖c‖ * ‖x‖ := by
  have hn := mul_nonneg (norm_nonneg c) (norm_nonneg x)
  refine max_le ?_ (max_le ?_ (max_le ?_ (max_le ?_ ?_))) <;>
    apply (pi_norm_le_iff_of_nonneg hn).2 <;> intro i
  · exact (norm_smul _ _).le.trans (mul_le_mul (norm_le_pi_norm c _) ((norm_le_pi_norm x.1 i).trans
      (norm_fst_le x)) (norm_nonneg _) (norm_nonneg _))
  · exact (norm_smul _ _).le.trans (mul_le_mul (norm_le_pi_norm c _)
      ((norm_le_pi_norm x.2.1 i).trans ((norm_fst_le _).trans (norm_snd_le x)))
      (norm_nonneg _) (norm_nonneg _))
  · exact (norm_smul _ _).le.trans (mul_le_mul (norm_le_pi_norm c _)
      ((norm_le_pi_norm x.2.2.1 i).trans ((norm_fst_le _).trans ((norm_snd_le _).trans
        (norm_snd_le x)))) (norm_nonneg _) (norm_nonneg _))
  · exact (norm_smul _ _).le.trans (mul_le_mul (norm_le_pi_norm c _)
      ((norm_le_pi_norm x.2.2.2.1 i).trans ((norm_fst_le _).trans ((norm_snd_le _).trans
        ((norm_snd_le _).trans (norm_snd_le x))))) (norm_nonneg _) (norm_nonneg _))
  · exact (norm_zero (E := Albert)).le.trans hn

/-- The all-ones weight is the identity when the exceptional coordinate family is empty. -/
theorem weights_one (hs : s.albert = 0) (x : JBModel s) : weights x 1 = x := by
  have : IsEmpty (Fin s.albert) := hs ▸ Fin.isEmpty'
  refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Subsingleton.elim _ _))))
    <;> funext i <;> simp [weights]

/-- Multiplication by a weighted unit acts by multiplying block weights. -/
theorem weights_one_mul (a b : Block s → ℝ) (x : JBModel s) :
    weights (1 : JBModel s) a * weights x b = weights x (a * b) := by
  refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ ?_))) <;> funext i <;>
    simp [weights, smul_mul_assoc, mul_smul_comm, smul_smul, mul_comm]

end AlmostIdempotent.Factorization.RepairSums
