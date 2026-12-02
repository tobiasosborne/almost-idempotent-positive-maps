/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.Frame

/-!
# The ambient linear map of a triangle

## Implementation notes

Describe each source component as a scalar diagonal or a Euclidean edge. Its ambient
image is fixed by the corresponding grid projection, and has comparable norm.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleFrame

open ApproxHurwitz TriangleMatrix

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable {I : Fin 3 ↪ Fin r} {n : ℕ} (T : TriangleFrame d I n)
variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] (F : TriangleCoefficients T.P K)

/-- Sum the six entries in their ambient locations. -/
noncomputable def ambientMap : HermMat K 3 →ₗ[ℝ] A :=
  assemble F (fun i ↦ d.p {I i}) (fun s ↦ (T.image s).comp F.coord.symm.toLinearMap)

/-- Images of the three types of generators for the ambient map. -/
theorem ambient_values :
    T.ambientMap F 1 = d.p (Finset.univ.biUnion fun i ↦ {I i}) ∧
    (∀ i, T.ambientMap F (diag K i) = d.p {I i}) ∧ ∀ s a,
      T.ambientMap F (edge K (row s) (col s) (F.coord a)) = T.image s a := by
  obtain ⟨hu, hd, he⟩ := assemble_values F (fun i ↦ d.p {I i})
    (fun s ↦ (T.image s).comp F.coord.symm.toLinearMap)
  exact ⟨hu.trans (sum_atoms d I), hd, fun s a ↦ by simpa [ambientMap] using he s (F.coord a)⟩

variable [Nontrivial K]

/-- Every source component is a pure diagonal or edge with coefficient bounded by four times
the norm of the matrix. Its grid letter identifies the same ordered endpoints. -/
theorem piece_cases (u : Fin 6) (x : HermMat K 3) :
    (∃ (i : Fin 3) (a : ℝ), pieces F u x = a • diag K i ∧ TriangleGrid.letter u = .corner {i} ∧
      ‖a‖ ≤ 4 * ‖x‖) ∨ (∃ s a, pieces F u x = edge K (row s) (col s) (F.coord a) ∧
      TriangleGrid.letter u = .mixed {row s} {col s} (by simpa using row_ne_col s) ∧
      ‖a‖ ≤ 4 * ‖x‖) := by
  have hd (i : Fin 3) (hd : pieces F u x = F.re (x.val i i) • diag K i)
      (hl : TriangleGrid.letter u = .corner {i}) :=
    And.intro hd (And.intro hl ((entry_bounds F i (i + 1) (by fin_cases i <;> decide) x).1))
  have he (s : Fin 3) (he : pieces F u x = edge K (row s) (col s) (x.val (row s) (col s)))
      (hl : TriangleGrid.letter u = .mixed {row s} {col s} (by simpa using row_ne_col s)) :
      ∃ a, pieces F u x = edge K (row s) (col s) (F.coord a) ∧
        TriangleGrid.letter u = .mixed {row s} {col s} (by simpa using row_ne_col s) ∧
        ‖a‖ ≤ 4 * ‖x‖ := by
    refine ⟨F.coord.symm _, ?_, hl, (entry_bounds F _ _ (row_ne_col s) x).2⟩
    rwa [F.coord.apply_symm_apply]
  fin_cases u
  · exact Or.inl ⟨0, _, hd 0 rfl rfl⟩
  · exact Or.inl ⟨1, _, hd 1 rfl rfl⟩
  · exact Or.inl ⟨2, _, hd 2 rfl rfl⟩
  · exact Or.inr ⟨0, he 0 rfl rfl⟩
  · exact Or.inr ⟨1, he 1 rfl rfl⟩
  · exact Or.inr ⟨2, he 2 rfl rfl⟩

/-- Each component is fixed by its designated projection and satisfies both norm tests. -/
theorem ambient_piece (u : Fin 6) (x : HermMat K 3) :
    let b := fun i ↦ ({I i} : Finset (Fin r))
    let y := T.ambientMap F (pieces F u x)
    (TriangleGrid.letter u).eval d b y = y ∧ ‖y‖ ≤ 8 * ‖x‖ ∧ ‖pieces F u x‖ ≤ 2 * ‖y‖ := by
  obtain ⟨_, hd, he⟩ := T.ambient_values F
  dsimp only
  rcases T.piece_cases F u x with ⟨i, a, hx, hl, ha⟩ | ⟨s, a, hx, hl, ha⟩
  · rw [hx, hl, map_smul, hd, matrix_norm_smul, diag_norm, mul_one, norm_smul]
    have hn := Links.partialNormLower d {I i} (Finset.singleton_nonempty _)
    have hu := (d.partial_bounds {I i}).1
    obtain ⟨_, hg, hs⟩ := Links.gridBounds d
    constructor
    · simp [GridLetter.eval, (cornerProjection d _).2.1]
    constructor
    · nlinarith [mul_le_mul_of_nonneg_left (show ‖d.p {I i}‖ ≤ 2 by linarith) (norm_nonneg a)]
    · nlinarith [mul_le_mul_of_nonneg_left (show 1 / 2 ≤ ‖d.p {I i}‖ by linarith) (norm_nonneg a)]
  · rw [hx, hl, he, edge_norm F (row_ne_col s)]
    refine ⟨by simpa [GridLetter.eval] using T.fix_image s a, ?_, ?_⟩
    · linarith [(T.chart_norm s a).2, norm_nonneg a]
    · linarith [(T.chart_norm s a).1, norm_nonneg (T.image s a)]

end AlmostIdempotent.N2.TriangleFrame
