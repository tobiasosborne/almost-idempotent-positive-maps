/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.DiskRootCoordinates

/-!
# Continuity of the interior roots in compact coordinates

## Implementation notes

The relation identifying root coordinates with a given polynomial up to scalar
is closed, by cross multiplication at the regular point one. Its projection to
parameter space is a closed map since the coordinate space is compact.
-/

@[expose] public section

namespace Polynomial.DiskRootCoordinates

variable {Y : Type*} [TopologicalSpace Y] {n : ℕ}

/-- Evaluation of the represented polynomial depends continuously on the chart data. -/
private theorem continuous_eval_prod (z : ℂ) :
    Continuous (fun a : Fin n → Chart => (∏ i, factor (a i)).eval z) := by
  simp only [eval_prod]
  apply continuous_finsetProd
  intro i _
  apply Continuous.comp (g := fun a => (factor a).eval z) _ (continuous_apply i)
  apply continuous_sum_dom.mpr
  constructor <;> simp [Function.comp_def, factor] <;> fun_prop

/-- Recognition of proportional polynomials, with a nonvanishing evaluation at one. -/
private theorem exists_scalar_of_cross {p q : ℂ[X]} (hp : p.eval 1 ≠ 0) (hq : q ≠ 0)
    (h : ∀ z, p.eval z * q.eval 1 = q.eval z * p.eval 1) :
    ∃ c : ℂ, c ≠ 0 ∧ p = C c * q := by
  have hq' : q.eval 1 ≠ 0 := by
    intro he
    apply hq
    apply Polynomial.funext
    intro z
    simpa [he, hp] using (h z).symm
  refine ⟨_, div_ne_zero hp hq', Polynomial.funext fun z => ?_⟩
  simp only [eval_mul, eval_C]
  field_simp
  linear_combination h z

/-- Any continuous statistic of the chart data determined by the polynomial
descends to a continuous function of the base parameter. -/
private theorem continuous_descend {Z : Type*} [TopologicalSpace Z] (p : Y → ℂ[X])
    (hd : ∀ x, (p x).natDegree ≤ n) (he : ∀ z, Continuous fun x => (p x).eval z)
    (hu : ∀ x, (p x).eval 1 ≠ 0) (f : Y → Z) (g : (Fin n → Chart) → Z)
    (hg : Continuous g)
    (hfg : ∀ x a c, c ≠ 0 → p x = C c * ∏ i, factor (a i) → f x = g a) : Continuous f := by
  classical
  let R : Set (Y × (Fin n → Chart)) := {v | ∀ z : ℂ,
    (p v.1).eval z * (∏ i, factor (v.2 i)).eval 1 =
    (∏ i, factor (v.2 i)).eval z * (p v.1).eval 1}
  have hR : IsClosed R := by
    unfold R
    rw [Set.ofPred_forall]
    exact isClosed_iInter fun z =>
      isClosed_eq (((he z).comp continuous_fst).mul ((continuous_eval_prod 1).comp continuous_snd))
        (((continuous_eval_prod z).comp continuous_snd).mul ((he 1).comp continuous_fst))
  apply continuous_iff_isClosed.mpr
  intro t ht
  have hh : f ⁻¹' t = Prod.fst '' (R ∩ (g ∘ Prod.snd) ⁻¹' t) := by
    ext x
    constructor
    · intro hx
      obtain ⟨a, c, hc, hp⟩ := exists_coordinates (p x) (fun h => hu x (by simp [h])) (hd x)
      have hgt : g a ∈ t := by rw [← hfg x a c hc hp]; exact hx
      refine ⟨(x, a), ⟨fun z => ?_, hgt⟩, rfl⟩
      change (p x).eval z * _ = _ * (p x).eval 1
      simp only [hp, eval_mul, eval_C]
      ring
    · rintro ⟨⟨x, a⟩, ⟨h, hg'⟩, rfl⟩
      obtain ⟨c, hc, hp⟩ := exists_scalar_of_cross (hu x)
        (Finset.prod_ne_zero_iff.mpr fun i _ => factor_ne_zero (a i)) h
      change f x ∈ t
      rw [hfg x a c hc hp]
      exact hg'
  rw [hh]
  exact isClosedMap_fst_of_compactSpace _ (hR.inter (ht.preimage (hg.comp continuous_snd)))

/-- Taking the monic product of two root multisets respects addition. -/
private theorem monicProduct_sum {ι : Type*} (s : Finset ι) (m : ι → Multiset ℂ) :
    ((∑ i ∈ s, m i).map fun z => X - C z).prod =
      ∏ i ∈ s, ((m i).map fun z => X - C z).prod := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert i s hi ih => simp [hi, ih]

/-- Every coefficient of a finite product of coefficientwise continuous families is continuous. -/
theorem continuous_coeff_prod {ι : Type*} (s : Finset ι) (q : ι → Y → ℂ[X])
    (hc : ∀ i j, Continuous fun y => (q i y).coeff j) (j : ℕ) :
    Continuous fun y => (∏ i ∈ s, q i y).coeff j := by
  classical
  induction s using Finset.induction_on generalizing j with
  | empty => simpa using (continuous_const : Continuous fun _ : Y => (1 : ℂ[X]).coeff j)
  | insert i s hi ih =>
    simp only [Finset.prod_insert hi, coeff_mul]
    exact continuous_finsetSum _ fun ij _ => (hc i ij.1).mul (ih ij.2)

/-- Interior degree and all coefficients of the monic interior factor vary
continuously in a bounded-degree family regular on the circle. -/
theorem continuous_interior (p : Y → ℂ[X]) (hd : ∀ x, (p x).natDegree ≤ n)
    (he : ∀ z, Continuous fun x => (p x).eval z)
    (hu : ∀ x z, ‖z‖ = 1 → (p x).eval z ≠ 0) :
    Continuous (fun x => (p x).unitDiskRoots.card) ∧
      ∀ j, Continuous fun x => (p x).unitDiskFactor.coeff j := by
  classical
  have hr (x : Y) (a : Fin n → Chart) (c : ℂ) (hc : c ≠ 0)
      (hp : p x = C c * ∏ i, factor (a i)) :
      (p x).unitDiskRoots = ∑ i, inside (a i) := by
    rw [hp]
    exact roots_coordinates a c hc (hp ▸ hu x)
  constructor
  · apply continuous_descend p hd he (fun x => hu x 1 (by simp)) _
      (fun a => ∑ i, (inside (a i)).card)
    · apply continuous_finsetSum
      intro i _
      apply Continuous.comp (g := fun a => (inside a).card) _ (continuous_apply i)
      apply continuous_sum_dom.mpr
      constructor <;> exact continuous_const
    · intro x a c hc hp
      rw [hr x a c hc hp, Multiset.card_sum]
  · intro j
    let q (a : Chart) := ((inside a).map fun z => X - C z).prod
    apply continuous_descend p hd he (fun x => hu x 1 (by simp)) _
      (fun a => (∏ i, q (a i)).coeff j)
    · apply continuous_coeff_prod
      intro i l
      apply Continuous.comp (g := fun a => (q a).coeff l) _ (continuous_apply i)
      apply continuous_sum_dom.mpr
      constructor
      · simp [Function.comp_def, q, inside, coeff_sub, coeff_C]
        split_ifs <;> fun_prop
      · exact continuous_const
    · intro x a c hc hp
      simp only [unitDiskFactor, hr x a c hc hp, monicProduct_sum, q]

end Polynomial.DiskRootCoordinates
