/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ModelSpecs
import AlmostIdempotent.Jordan.JBOrder
import AlmostIdempotent.Jordan.Models.Instances
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Coordinate identifications of the canonical JB models

## Implementation notes

The inductive splitting of a dependent tuple into head and tail avoids transporting
matrix coefficients across index equalities for concatenated lists.
-/

@[expose] public section

set_option backward.isDefEq.respectTransparency false

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- Exact change of model presentation, including its unit and norm (dictionary §2;
t2-effective 4.3, 5). -/
def SameModel (J K : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
    [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K] : Prop :=
  ∃ f : J ≃ₗᵢ[ℝ] K, f 1 = 1 ∧ ∀ x y, f (x * y) = f x * f y

section Presentations

variable {J K L : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
  [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K]
  [NormedAddCommGroup L] [NormedSpace ℝ L] [One L] [Mul L]

/-- Compose two coordinate identifications. -/
private theorem SameModel.comp (f : SameModel J K) (g : SameModel K L) : SameModel J L := by
  obtain ⟨f, hf, hm⟩ := f
  obtain ⟨g, hg, hn⟩ := g
  exact ⟨f.trans g, by simp [hf, hg], fun x y ↦ by simp [hm, hn]⟩

/-- Reverse a coordinate identification. -/
private theorem SameModel.rev (h : SameModel J K) : SameModel K J := by
  obtain ⟨f, hu, hm⟩ := h
  exact ⟨f.symm, f.injective (by simpa using hu.symm), fun x y ↦ f.injective (by simp [hm])⟩

/-- Discard a trivial family on the left of a product. -/
private theorem discardLeft [Subsingleton J] : SameModel (J × K) K := by
  let : Unique J := uniqueOfSubsingleton 0
  let f : (J × K) ≃ₗᵢ[ℝ] K :=
    { LinearEquiv.uniqueProd with
      norm_map' := fun x ↦ by
        change ‖x.2‖ = max ‖x.1‖ ‖x.2‖
        simp [norm_of_subsingleton x.1] }
  exact ⟨f, rfl, fun _ _ ↦ rfl⟩

/-- Discard a trivial family on the right of a product. -/
private theorem discardRight [Subsingleton K] : SameModel (J × K) J := by
  let : Unique K := uniqueOfSubsingleton 0
  let f : (J × K) ≃ₗᵢ[ℝ] J :=
    { LinearEquiv.prodUnique with
      norm_map' := fun x ↦ by
        change ‖x.1‖ = max ‖x.1‖ ‖x.2‖
        simp [norm_of_subsingleton x.2] }
  exact ⟨f, rfl, fun _ _ ↦ rfl⟩

/-- Evaluation on a singleton is a unital isometric Jordan isomorphism. -/
private theorem evalUnique {ι : Type*} [Unique ι] [Fintype ι]
    (X : ι → Type*) [∀ i, NormedAddCommGroup (X i)] [∀ i, NormedSpace ℝ (X i)]
    [∀ i, One (X i)] [∀ i, Mul (X i)] : SameModel (∀ i, X i) (X default) := by
  let f : (∀ i, X i) ≃ₗᵢ[ℝ] X default :=
    { LinearEquiv.piUnique ℝ X with
      norm_map' := fun x ↦ by
        apply le_antisymm (norm_le_pi_norm x default)
        exact (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2 fun i ↦
          by cases Subsingleton.elim i default; rfl }
  exact ⟨f, rfl, fun _ _ ↦ rfl⟩

/-- The scalar is the unique entry of a one-by-one real matrix. -/
private theorem scalarMatrix : SameModel ℝ (HermMat ℝ 1) := by
  let f : ℝ ≃ₗᵢ[ℝ] HermMat ℝ 1 :=
    { toFun := fun t ↦ t • 1
      invFun := fun x ↦ x.val 0 0
      left_inv := fun t ↦ by simp
      right_inv := fun x ↦ by
        apply HermMat.val_injective
        ext i j
        fin_cases i
        fin_cases j
        simp
      map_add' := fun a b ↦ add_smul a b _
      map_smul' := fun a b ↦ mul_smul a b _
      norm_map' := fun a ↦ by
        have hne : (1 : HermMat ℝ 1) ≠ 0 := by
          intro h
          have H := congrArg (fun x : HermMat ℝ 1 ↦ x.val 0 0) h
          norm_num at H
        let : Nontrivial (HermMat ℝ 1) := ⟨⟨1, 0, hne⟩⟩
        change ‖a • (1 : HermMat ℝ 1)‖ = ‖a‖
        rw [norm_smul, RealJordanAlgebra.norm_jb_one, mul_one] }
  exact ⟨f, by change (1 : ℝ) • (1 : HermMat ℝ 1) = 1; simp, fun x y ↦ by
    change (x * y) • 1 = (x • 1) * (y • (1 : HermMat ℝ 1))
    rw [smul_mul_assoc, mul_smul_comm, one_mul, smul_smul]⟩

end Presentations

/-- Coordinate identifications for initial scalar and spin factors (HOS §2.9;
t2-effective 5.1). -/
theorem ModelCoordinates.scalar_spin (k : ℕ) :
    SameModel ℝ (JBModel scalarSpec) ∧ SameModel (SpinFactor (1 + k)) (JBModel (spinSpec k)) := by
  rw [show scalarSpec = ⟨[], [1], [], [], 0⟩ from rfl]
  dsimp only [JBModel, spinSpec, List.length_nil, List.length_cons]
  constructor
  · apply scalarMatrix.comp
    exact (discardLeft.comp (discardRight.comp
      (evalUnique (fun i : Fin 1 ↦ HermMat ℝ ([1].get i))))).rev
  · exact (discardRight.comp
      (evalUnique (fun i : Fin 1 ↦ SpinFactor ([1 + k].get i)))).rev

/-- Classical and exceptional single-block presentations (dictionary §2; t2-effective 5–6). -/
theorem ModelCoordinates.single_blocks (n : ℕ) :
    SameModel (HermMat ℝ n) (JBModel (matrixSpec 1 n)) ∧
    SameModel (HermMat ℂ n) (JBModel (matrixSpec 2 n)) ∧
    SameModel (HermMat ℍ[ℝ] n) (JBModel (matrixSpec 4 n)) ∧
    SameModel Albert (JBModel (matrixSpec 8 3)) := by
  rw [show matrixSpec 1 n = ⟨[], [n], [], [], 0⟩ from rfl,
    show matrixSpec 2 n = ⟨[], [], [n], [], 0⟩ from rfl,
    show matrixSpec 4 n = ⟨[], [], [], [n], 0⟩ from rfl,
    show matrixSpec 8 3 = ⟨[], [], [], [], 1⟩ from rfl]
  dsimp only [JBModel, List.length_nil, List.length_cons]
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact (discardLeft.comp (discardRight.comp
      (evalUnique (fun i : Fin 1 ↦ HermMat ℝ ([n].get i))))).rev
  · exact (discardLeft.comp (discardLeft.comp (discardRight.comp
      (evalUnique (fun i : Fin 1 ↦ HermMat ℂ ([n].get i)))))).rev
  · exact (discardLeft.comp (discardLeft.comp (discardLeft.comp (discardRight.comp
      (evalUnique (fun i : Fin 1 ↦ HermMat ℍ[ℝ] ([n].get i))))))).rev
  · exact (discardLeft.comp (discardLeft.comp (discardLeft.comp
      (discardLeft.comp (evalUnique (fun _ : Fin 1 ↦ Albert)))))).rev

section Regroup

variable {J K L M : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
  [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K]
  [NormedAddCommGroup L] [NormedSpace ℝ L] [One L] [Mul L]
  [NormedAddCommGroup M] [NormedSpace ℝ M] [One M] [Mul M]

/-- Identity coordinates. -/
private theorem reflModel : SameModel J J := ⟨.refl _ _, rfl, fun _ _ ↦ rfl⟩

/-- Coordinate identifications may be applied to both factors of a product. -/
private theorem SameModel.pair (a : SameModel J K) (b : SameModel L M) :
    SameModel (J × L) (K × M) := by
  obtain ⟨f, hf, hm⟩ := a
  obtain ⟨g, hg, hn⟩ := b
  let e : (J × L) ≃ₗᵢ[ℝ] (K × M) :=
    { f.toLinearEquiv.prodCongr g.toLinearEquiv with
      norm_map' := fun x ↦ by
        change max ‖f x.1‖ ‖g x.2‖ = max ‖x.1‖ ‖x.2‖
        simp }
  exact ⟨e, Prod.ext hf hg, fun x y ↦ Prod.ext (hm _ _) (hn _ _)⟩

/-- Regroup pairs by factor type. -/
private theorem interchange : SameModel ((J × K) × (L × M)) ((J × L) × (K × M)) := by
  let e : ((J × K) × (L × M)) ≃ₗᵢ[ℝ] ((J × L) × (K × M)) :=
    { LinearEquiv.prodProdProdComm ℝ _ _ _ _ with
      norm_map' := fun x ↦ by
        change max (max _ _) (max _ _) = max (max _ _) (max _ _)
        ac_rfl }
  exact ⟨e, rfl, fun _ _ ↦ rfl⟩

/-- Associating a triple of factors preserves products and the unit. -/
private theorem associate : SameModel ((J × K) × L) (J × K × L) :=
  ⟨LinearIsometryEquiv.prodAssoc ℝ _ _ _, rfl, fun _ _ ↦ rfl⟩

/-- Split the first coordinate off a dependent tuple. -/
private theorem headTail {n : ℕ} (X : Fin (n + 1) → Type*)
    [∀ i, NormedAddCommGroup (X i)] [∀ i, NormedSpace ℝ (X i)]
    [∀ i, One (X i)] [∀ i, Mul (X i)] :
    SameModel (∀ i, X i) (X 0 × ((i : Fin n) → X i.succ)) := by
  let e : (∀ i, X i) ≃ₗᵢ[ℝ] (X 0 × ((i : Fin n) → X i.succ)) :=
    { (Fin.consEquiv X).symm with
      map_add' := fun _ _ ↦ rfl
      map_smul' := fun _ _ ↦ rfl
      norm_map' := fun x ↦ by
        change max ‖x 0‖ ‖Fin.tail x‖ = ‖x‖
        apply le_antisymm
        · exact max_le (norm_le_pi_norm x 0)
            ((pi_norm_le_iff_of_nonneg (norm_nonneg x)).2 fun i ↦ norm_le_pi_norm x i.succ)
        · apply (pi_norm_le_iff_of_nonneg (le_max_of_le_left (norm_nonneg _))).2
          exact Fin.cases (le_max_left ..) (fun i ↦
            (norm_le_pi_norm (Fin.tail x) i).trans (le_max_right ..)) }
  exact ⟨e, rfl, fun _ _ ↦ rfl⟩

/-- A list-indexed product splits at an append, including either empty list. -/
private theorem appendFamily (X : ℕ → Type*) [∀ n, NormedAddCommGroup (X n)]
    [∀ n, NormedSpace ℝ (X n)] [∀ n, One (X n)] [∀ n, Mul (X n)] (a b : List ℕ) :
    SameModel (((i : Fin a.length) → X (a.get i)) × ((i : Fin b.length) → X (b.get i)))
      ((i : Fin (a ++ b).length) → X ((a ++ b).get i)) := by
  induction a with
  | nil =>
    simp only [List.length_nil, List.nil_append]
    exact discardLeft
  | cons k a ih =>
    exact ((headTail (fun i : Fin (a.length + 1) ↦ X ((k :: a).get i))).pair reflModel).comp
      (associate.comp ((reflModel.pair ih).comp
        (headTail (fun i : Fin ((a ++ b).length + 1) ↦ X ((k :: (a ++ b)).get i))).rev))

/-- The constant family of Albert summands splits at the sum of its ranks. -/
private theorem appendConstant (m n : ℕ) : SameModel ((Fin m → J) × (Fin n → J))
    (Fin (m + n) → J) := by
  induction m with
  | zero => rw [Nat.zero_add]; exact discardLeft
  | succ m ih =>
    rw [Nat.succ_add]
    exact ((headTail (fun _ : Fin (m + 1) ↦ J)).pair reflModel).comp
      (associate.comp ((reflModel.pair ih).comp (headTail (fun _ : Fin ((m + n) + 1) ↦ J)).rev))

end Regroup

/-- Regroup the two collections of summands with their supremum norm
(dictionary §2; t2-assembly 2). -/
theorem ModelCoordinates.join (a b : ModelSpec) :
    SameModel (JBModel a × JBModel b) (JBModel (joinSpec a b)) := by
  exact interchange.comp ((appendFamily SpinFactor a.spin b.spin).pair <|
    interchange.comp ((appendFamily (HermMat ℝ) a.real b.real).pair <|
      interchange.comp ((appendFamily (HermMat ℂ) a.complex b.complex).pair <|
        interchange.comp ((appendFamily (HermMat ℍ[ℝ]) a.quaternion b.quaternion).pair
          (appendConstant a.albert b.albert)))))

end AlmostIdempotent.N2
