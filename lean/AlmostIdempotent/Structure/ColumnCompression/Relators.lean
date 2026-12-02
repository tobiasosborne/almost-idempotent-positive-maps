/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Primitive

/-!
# Primitive relators at the moving anchors

## Implementation notes

The only changed image is the real link. Square and half-product estimates use the
two prescribed target anchors, and products with incident old edges are exact words.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

variable [∀ n, HermMat.StandardCase K n]
variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}

attribute [local instance 2000] NormedAddCommGroup.toNorm

omit [∀ n, HermMat.StandardCase K n] [StarModule ℝ K] in
/-- The basis matrix for an entry at label (0,l,0) is the real link. -/
theorem ScalarBasis.link_entry (B : ScalarBasis K k) (p : Fin l) (hp : p.val = 0)
    (u : Entry l k) (hu : u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0) :
    B.entry u = edgeEntry p.castSucc (Fin.last l) 1 := by
  have ha : u.val.1 = p.castSucc := Fin.ext (hu.1.trans hp.symm)
  have hb : u.val.2.1 = Fin.last l := Fin.ext hu.2.1
  have hc : B.element u.val.2.2 = 1 := by
    apply B.injective
    rw [B.image, B.unit, hu.2.2]
    rfl
  simp [ScalarBasis.entry, ha, hb, hc, Fin.castSucc_ne_last]

/-- An old edge from the first anchor has exactly its defining product with the link. -/
theorem incident_edge_pair (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (F : Frame K D.n l)
    (B : ScalarBasis K k) (p i : Fin l) (hp : p.val = 0) (hi : i ≠ p)
    (hf : ∀ t, F.matrix t p = if t = D.a then 1 else 0)
    (V : Entry l k → A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then (D.link : A) else D.raw re (sandwich F.withLast.matrix (B.entry u)))
    (a b : Entry l k) (ha : a.val.1.val = 0 ∧ a.val.2.1.val = l ∧ a.val.2.2.val = 0)
    (hb : B.entry b = edgeEntry p.castSucc i.castSucc (B.element b.val.2.2))
    (ho : b.val.2.1.val < l) : pairError m V a b = 0 := by
  let L := (D.raw re).comp (sandwich F.withLast.matrix)
  let v := B.element b.val.2.2
  have hn : i.castSucc ≠ (0 : Fin (l + 1)) := by
    intro he
    apply hi
    exact Fin.ext ((congrArg Fin.val he).trans hp.symm)
  have he : B.extend V (edgeEntry i.castSucc (Fin.last l) (star v)) =
      (2 : ℝ) • m (D.old (sandwich F.matrix (edgeEntry p i v))) D.link := by
    rw [B.extend_agree V L D.link hv]
    · change D.raw re (sandwich _ _) = _
      rw [raw_framed_column_edge D re F p i hi hf, edgeEntry_reverse]
    · simp [edgeEntry, hn, Fin.castSucc_ne_last]
  have hvb : V b = D.old (sandwich F.matrix (edgeEntry p i v)) := by
    rw [hv, ite_eq_right (by rintro ⟨_, hx, _⟩; omega),
      raw_framed_block D re F _ (fun j ↦ B.old_last b ho j.castSucc),
      B.old_last b ho, map_zero, zero_smul, add_zero, hb, principal_edge]
  rw [B.pair_eq, B.link_entry p hp a ha, hb, double_incident_edge _ _ _ (Fin.castSucc_ne_last _)
    ((Fin.castSucc_injective _).ne hi.symm) (Fin.castSucc_ne_last i).symm,
    show B.element b.val.2.2 = v from rfl, he, hvb, hv a, ite_eq_left ha, d.algebra.comm]
  exact sub_self _

/-- The extension takes the source endpoint diagonals and real link to the prescribed
old anchor, last atom and normalized mixed vector. -/
theorem incident_values (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (F : Frame K D.n l) (B : ScalarBasis K k) (p : Fin l) (hp : p.val = 0)
    (hf : ∀ t, F.matrix t p = if t = D.a then 1 else 0)
    (V : Entry l k → A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then (D.link : A) else D.raw re (sandwich F.withLast.matrix (B.entry u))) :
    B.extend V (diagonalEntry p.castSucc) = D.old (diagonalEntry D.a) ∧
    B.extend V (diagonalEntry (Fin.last l)) = d.p {D.j} ∧
    B.extend V (edgeEntry p.castSucc (Fin.last l) 1) = D.link := by
  let L := (D.raw re).comp (sandwich F.withLast.matrix)
  have he (X : HermMat K (l + 1)) (hX : X.val 0 (Fin.last l) = 0) :=
    B.extend_agree V L D.link hv X hX
  have hn : (0 : Fin (l + 1)) ≠ Fin.last l := by
    have := p.isLt
    intro e
    have heq : (0 : ℕ) = l := congrArg Fin.val e
    omega
  have hk : 0 < k := by have H := B.size; simp at H; omega
  let u := columnEntry 0 (by omega : 0 < l) (⟨0, hk⟩ : Fin k)
  have hu : u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0 := ⟨rfl, rfl, rfl⟩
  refine ⟨?_, ?_, ?_⟩
  · have hz (x : Fin (l + 1)) : (diagonalEntry (K := K) p.castSucc).val x (Fin.last l) = 0 := by
      simp [diagonalEntry_val, Fin.castSucc_ne_last]
    rw [he _ (hz 0)]
    change D.raw re (sandwich _ _) = _
    rw [raw_framed_block D re F _ (fun i ↦ hz i.castSucc), hz, map_zero, zero_smul, add_zero,
      principal_diagonal, sandwich_diagonal_coordinate F p D.a hf]
  · rw [he _ (by simp [diagonalEntry_val, hn.symm])]
    exact raw_framed_last D re hr F
  · rw [← B.link_entry p hp u hu, B.extend_entry, hv, ite_eq_left hu]

/-- Old entries nearly annihilate the last atom. This estimate uses the original
old inclusion, before any projection of the two inputs. -/
theorem old_new_pair (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (F : Frame K D.n l) (B : ScalarBasis K k) (V : Entry l k → A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then (D.link : A) else D.raw re (sandwich F.withLast.matrix (B.entry u)))
    (a b : Entry l k) (ha : a.val.2.1.val < l) (hb : b.val.1.val = l) :
    ‖pairError m V a b‖ ≤ 2 * relatorBound * grid h := by
  let x := sandwich F.matrix (principalBlockLinear (B.entry a))
  have h₀ : 0 < l := by omega
  have hva : V a = D.old x := by
    rw [hv, ite_eq_right (by rintro ⟨_, hx, _⟩; omega),
      raw_framed_block D re F _ (fun j ↦ B.old_last a ha j.castSucc),
      B.old_last a ha, map_zero, zero_smul, add_zero]
  have hvb : V b = d.p {D.j} := by
    rw [hv, ite_eq_right (by rintro ⟨hx, _, _⟩; omega), B.last_entry b hb,
      raw_framed_last D re hr F]
  have hc : ‖principalBlockLinear (B.entry a)‖ ≤ ‖B.entry a‖ :=
    norm_restrict_le re hr _ Fin.castSucc (Fin.castSucc_injective _)
  have hn : ‖x‖ ≤ 1 := (F.norm_sandwich_le re hr _).trans (hc.trans (B.norm_entry_le a))
  rw [B.pair_eq, B.last_entry b hb, old_mul_last _ (B.old_last a ha), smul_zero, map_zero,
    sub_zero, hva, hvb, norm_smul]
  have hs := (anchorBounds d).nonneg
  grw [D.old_new, hn]
  norm_num [relatorBound]
  linarith

end AlmostIdempotent.N2.ColumnCompression
