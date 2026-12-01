/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.SignSymbol
public import AlmostIdempotent.Topology.MatrixGrading
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# Clutching the boundary and central fibers of a projection field

## Implementation notes

Constant coordinate frames at the center and over the boundary suffice. Each frame
has homogeneous columns. The ranks of the two gradings can differ.
-/

@[expose] public section

namespace EquivariantKTheory

/-- An orthonormal frame of homogeneous vectors in a graded complex coordinate space. -/
@[ext] structure GradedFrame {n : ℕ} (ambient : Fin n → Bool) (k : ℕ) where
  /-- Grading on the abstract fiber. -/
  grade : Fin k → Bool
  /-- The frame vectors are the columns. -/
  basisMatrix : Matrix (Fin n) (Fin k) ℂ
  /-- Orthonormal columns. -/
  orthonormal : basisMatrix.conjTranspose * basisMatrix = 1
  /-- Each column lies in the prescribed character summand. -/
  homogeneous : ∀ i j, ambient i ≠ grade j → basisMatrix i j = 0

/-- Constant orthogonal projection onto a frame's column span. -/
noncomputable def GradedFrame.projection {n k : ℕ} {a : Fin n → Bool} (F : GradedFrame a k) :=
  F.basisMatrix * F.basisMatrix.conjTranspose

/-- A continuous family of graded-equivariant orthogonal projections on a polydisk. -/
@[ext] structure DiskProjection (d n : ℕ) (ambient : Fin n → Bool) where
  /-- Ambient endomorphism at a parameter. -/
  matrix : (Fin d → ℂ) → Matrix (Fin n) (Fin n) ℂ
  /-- Continuity of the ambient endomorphisms. -/
  continuousOn : ContinuousOn matrix (Metric.closedBall 0 1)
  /-- Orthogonal projections are self-adjoint. -/
  selfAdjoint : ∀ x, ‖x‖ ≤ 1 → (matrix x).conjTranspose = matrix x
  /-- Projection identity. -/
  idempotent : ∀ x, ‖x‖ ≤ 1 → matrix x * matrix x = matrix x
  /-- Compatibility with the order-two group action. -/
  equivariant : ∀ x, ‖x‖ ≤ 1 → ∀ i j, matrix (-x) i j =
    if ambient i = ambient j then matrix x i j else -matrix x i j

/-- The canonical intertwiner from the image of the second idempotent to the first. -/
private def step {n : ℕ} (p q : Matrix (Fin n) (Fin n) ℂ) := p * q + (1 - p) * (1 - q)

/-- An idempotent transports its own image by the identity. -/
private theorem step_self {n : ℕ} {p : Matrix (Fin n) (Fin n) ℂ} (hp : p * p = p) :
    step p p = 1 := by
  simp [step, sub_mul, mul_sub, hp]

/-- The elementary transport intertwines the two idempotents. -/
private theorem step_intertwines {n : ℕ} {p q : Matrix (Fin n) (Fin n) ℂ}
    (hp : p * p = p) (hq : q * q = q) : p * step p q = step p q * q := by
  have hp' : p * (1 - p) = 0 := by simp [mul_sub, hp]
  have hq' : (1 - q) * q = 0 := by simp [sub_mul, hq]
  rw [step, mul_add, add_mul, ← mul_assoc, hp, ← mul_assoc, hp', zero_mul, add_zero,
    mul_assoc, hq, mul_assoc, hq', mul_zero, add_zero]

/-- Conjugation by the grading preserves the elementary transport. -/
private theorem gradeTwist_step {n : ℕ} (a : Fin n → Bool) (p q : Matrix (Fin n) (Fin n) ℂ) :
    Matrix.gradeTwist a a (step p q) =
      step (Matrix.gradeTwist a a p) (Matrix.gradeTwist a a q) := by
  have add (u v : Matrix (Fin n) (Fin n) ℂ) :
      Matrix.gradeTwist a a (u + v) = Matrix.gradeTwist a a u + Matrix.gradeTwist a a v := by
    simp [Matrix.gradeTwist, Matrix.mul_add, Matrix.add_mul]
  have sub (u : Matrix (Fin n) (Fin n) ℂ) :
      Matrix.gradeTwist a a (1 - u) = 1 - Matrix.gradeTwist a a u := by
    simp [Matrix.gradeTwist, Matrix.mul_sub, Matrix.sub_mul]
  simp only [step, add, Matrix.gradeTwist_mul a a a, sub]

namespace DiskProjection

variable {d n : ℕ} {a : Fin n → Bool} (P : DiskProjection d n a)

/-- Compactness gives a single step size for all segments in the disk. -/
private theorem exists_step_radius :
    ∃ δ > 0, ∀ x y, ‖x‖ ≤ 1 → ‖y‖ ≤ 1 → dist x y < δ →
      (step (P.matrix x) (P.matrix y)).det ≠ 0 := by
  let D := Metric.closedBall (0 : Fin d → ℂ) 1
  let f := fun v : (Fin d → ℂ) × (Fin d → ℂ) => (step (P.matrix v.1) (P.matrix v.2)).det
  have h₁ : ContinuousOn (fun v => P.matrix v.1) (D ×ˢ D) :=
    P.continuousOn.comp continuous_fst.continuousOn fun _ hv => hv.1
  have h₂ : ContinuousOn (fun v => P.matrix v.2) (D ×ˢ D) :=
    P.continuousOn.comp continuous_snd.continuousOn fun _ hv => hv.2
  have hf : ContinuousOn f (D ×ˢ D) := continuous_id.matrix_det.comp_continuousOn
    ((h₁.mul h₂).add ((continuousOn_const.sub h₁).mul (continuousOn_const.sub h₂)))
  have hD : IsCompact D := isCompact_closedBall _ _
  obtain ⟨δ, hδ, h⟩ := Metric.uniformContinuousOn_iff.mp
    ((hD.prod hD).uniformContinuousOn_of_continuous hf) 1 one_pos
  refine ⟨δ, hδ, fun x y hx hy hxy hz => ?_⟩
  have hxD : x ∈ D := by simpa [D] using hx
  have hyD : y ∈ D := by simpa [D] using hy
  have hl := h (x, x) ⟨hxD, hxD⟩ (x, y) ⟨hxD, hyD⟩ (by simpa [Prod.dist_eq] using hxy)
  simp [f, step_self (P.idempotent x hx), hz] at hl

/-- Product of consecutive intertwiners in path order. -/
private def transportProduct (p : ℕ → (Fin d → ℂ) → Matrix (Fin n) (Fin n) ℂ) :
    ℕ → (Fin d → ℂ) → Matrix (Fin n) (Fin n) ℂ
  | 0, _ => 1
  | i + 1, x => transportProduct p i x * step (p i x) (p (i + 1) x)

/-- An equivariant continuous matrix taking the fiber at each point to the fiber at zero. -/
private theorem exists_transport :
    ∃ T : (Fin d → ℂ) → Matrix (Fin n) (Fin n) ℂ,
      ContinuousOn T (Metric.closedBall 0 1) ∧ ∀ x, ‖x‖ ≤ 1 →
        (T x).det ≠ 0 ∧ P.matrix 0 * T x = T x * P.matrix x ∧
        T (-x) = Matrix.gradeTwist a a (T x) := by
  obtain ⟨δ, hδ, hstep⟩ := P.exists_step_radius
  obtain ⟨m, hm⟩ := exists_nat_one_div_lt hδ
  let r (i : ℕ) : ℝ := i / (m + 1)
  have hr {i : ℕ} (hi : i ≤ m + 1) : ‖r i‖ ≤ 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity : 0 ≤ (i : ℝ) / (m + 1))]
    exact (div_le_one (by positivity)).mpr (by exact_mod_cast hi)
  have hmem {i : ℕ} (hi : i ≤ m + 1) {x : Fin d → ℂ} (hx : ‖x‖ ≤ 1) :
      ‖r i • x‖ ≤ 1 := by
    rw [norm_smul]
    exact (mul_le_of_le_one_left (norm_nonneg _) (hr hi)).trans hx
  let p (i : ℕ) (x : Fin d → ℂ) := P.matrix (r i • x)
  have hcont {i : ℕ} (hi : i ≤ m + 1) : ContinuousOn (p i) (Metric.closedBall 0 1) :=
    P.continuousOn.comp (continuous_const_smul _).continuousOn fun x hx => by
      simpa using hmem hi (x := x) (by simpa using hx)
  have htw {i : ℕ} (hi : i ≤ m + 1) {x : Fin d → ℂ} (hx : ‖x‖ ≤ 1) :
      p i (-x) = Matrix.gradeTwist a a (p i x) := by
    ext j l
    simpa [p, Matrix.gradeTwist_apply] using P.equivariant (r i • x) (hmem hi hx) j l
  have ht (i : ℕ) (hi : i ≤ m + 1) :
      ContinuousOn (transportProduct p i) (Metric.closedBall 0 1) ∧ ∀ x, ‖x‖ ≤ 1 →
        (transportProduct p i x).det ≠ 0 ∧
        P.matrix 0 * transportProduct p i x = transportProduct p i x * p i x ∧
        transportProduct p i (-x) = Matrix.gradeTwist a a (transportProduct p i x) := by
    induction i with
    | zero => simp [transportProduct, p, r, continuousOn_const]
    | succ i ih =>
      have hi' := Nat.le_of_succ_le hi
      obtain ⟨hc, ih⟩ := ih hi'
      refine ⟨hc.mul (((hcont hi').mul (hcont hi)).add
        ((continuousOn_const.sub (hcont hi')).mul (continuousOn_const.sub (hcont hi)))), ?_⟩
      intro x hx
      obtain ⟨hu, he, ht⟩ := ih x hx
      have hd : dist (r i • x) (r (i + 1) • x) < δ := by
        rw [dist_comm, dist_eq_norm, ← sub_smul, norm_smul]
        have hsub : r (i + 1) - r i = 1 / (m + 1) := by simp [r, add_div]
        rw [hsub, Real.norm_of_nonneg (by positivity)]
        exact (mul_le_of_le_one_right (by positivity) hx).trans_lt hm
      refine ⟨by simpa [transportProduct, Matrix.det_mul] using
        mul_ne_zero hu (hstep _ _ (hmem hi' hx) (hmem hi hx) hd), ?_, ?_⟩
      · change _ * (_ * _) = (_ * _) * _
        rw [← mul_assoc, he, mul_assoc, step_intertwines (P.idempotent _ (hmem hi' hx))
          (P.idempotent _ (hmem hi hx)), ← mul_assoc]
      · simp only [transportProduct, Matrix.gradeTwist_mul a a a, gradeTwist_step, ht,
          htw hi' hx, htw hi hx]
  refine ⟨transportProduct p (m + 1), ?_⟩
  simpa [p, r, (by positivity : (m : ℝ) + 1 ≠ 0)] using ht (m + 1) le_rfl

end DiskProjection

/-- The matrix of a homogeneous frame intertwines its two diagonal sign actions. -/
private theorem GradedFrame.gradeTwist_basisMatrix {n k : ℕ} {a : Fin n → Bool}
    (F : GradedFrame a k) : Matrix.gradeTwist a F.grade F.basisMatrix = F.basisMatrix := by
  ext i j
  rw [Matrix.gradeTwist_apply]
  split <;> simp_all [F.homogeneous]

/-- Parallel transport along radial segments compares the two frames by an invertible
boundary symbol. We transport from the boundary towards the center. -/
theorem DiskProjection.exists_symbol {d n k : ℕ} {a : Fin n → Bool} (P : DiskProjection d n a)
    (center boundary : GradedFrame a k) (hc : P.matrix 0 = center.projection)
    (hb : ∀ x, ‖x‖ = 1 → P.matrix x = boundary.projection) :
    ∃ T : SignSymbol d k, T.source = boundary.grade ∧ T.target = center.grade := by
  obtain ⟨T, hT, h⟩ := P.exists_transport
  let C := center.basisMatrix
  let B := boundary.basisMatrix
  let S (x : Fin d → ℂ) := C.conjTranspose * T x * B
  refine ⟨⟨boundary.grade, center.grade, S, ?_, ?_, ?_⟩, rfl, rfl⟩
  · rw [continuousOn_iff_continuous_domRestrict] at hT ⊢
    exact (continuous_const.matrix_mul hT).matrix_mul continuous_const
  · intro x hx i j
    rw [← Matrix.gradeTwist_apply]
    have he := (h x hx).2.2
    simp only [S, Matrix.gradeTwist_mul center.grade a boundary.grade,
      Matrix.gradeTwist_mul center.grade a a, Matrix.gradeTwist_conjTranspose,
      C, B, center.gradeTwist_basisMatrix, boundary.gradeTwist_basisMatrix, he]
  · intro x hx
    obtain ⟨hu, he, _⟩ := h x hx.le
    rw [hc, hb x hx] at he
    change (C * C.conjTranspose) * T x = T x * (B * B.conjTranspose) at he
    have hB : B.conjTranspose * B = 1 := boundary.orthonormal
    have hC : C * (C.conjTranspose * T x * B) = T x * B := by
      rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, he]
      simp [Matrix.mul_assoc, hB]
    have hinv : (B.conjTranspose * (T x)⁻¹ * C) * S x = 1 := by
      rw [Matrix.mul_assoc, show C * S x = _ from hC, ← Matrix.mul_assoc,
        Matrix.nonsing_inv_mul_cancel_right _ _ (isUnit_iff_ne_zero.mpr hu), hB]
    have hd := congrArg Matrix.det hinv
    rw [Matrix.det_mul, Matrix.det_one] at hd
    exact right_ne_zero_of_mul_eq_one hd

end EquivariantKTheory
