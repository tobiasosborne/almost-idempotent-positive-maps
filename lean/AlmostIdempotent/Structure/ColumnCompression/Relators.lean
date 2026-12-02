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

/-- Primitive local table entries satisfy twice the relator budget. Nonincident old
entries against the link are the separate commutator seeds. -/
theorem primitive_relators (D : AdaptedColumn d K) (hm : d.Maximal)
    (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (F : Frame K D.n l) (B : ScalarBasis K k)
    (p : Fin l) (hp : p.val = 0) (hf : ∀ t, F.matrix t p = if t = D.a then 1 else 0)
    (V : Entry l k → A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then (D.link : A) else D.raw re (sandwich F.withLast.matrix (B.entry u)))
    (hexact : ∀ a b, ExactSeed a b → pairError m V a b = 0)
    (a b : Entry l k) (hab : Seed a b)
    (haway : ¬ ((a.val.2.1.val < l ∧ a.val.1.val ≠ 0 ∧ b.val.1.val = 0 ∧ b.val.2.1.val = l) ∨
      (b.val.2.1.val < l ∧ b.val.1.val ≠ 0 ∧ a.val.1.val = 0 ∧ a.val.2.1.val = l))) :
    ‖pairError m V a b‖ ≤ 2 * relatorBound * grid h := by
  let E := B.extend V
  let P := diagonalEntry (K := K) p.castSucc
  let Q := diagonalEntry (K := K) (Fin.last l)
  let T := edgeEntry (K := K) p.castSucc (Fin.last l) 1
  let IsLink (u : Entry l k) := u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
  let IsOld (u : Entry l k) := u.val.2.1.val < l ∨ u.val.1.val = l
  let C := 2 * relatorBound * grid h
  have H := anchorBounds d
  have hs := H.nonneg
  have hC : 0 ≤ C := mul_nonneg (by norm_num [relatorBound]) hs
  obtain ⟨hP, hQ, hT⟩ := incident_values D re hr F B p hp hf V hv
  change E P = _ at hP
  change E Q = _ at hQ
  change E T = _ at hT
  have halved (z w : A) (hz : ‖z - (1 / 2 : ℝ) • w‖ ≤ relatorBound * grid h) :
      ‖(2 : ℝ) • z - w‖ ≤ C := by
    have he : (2 : ℝ) • z - w = (2 : ℝ) • (z - (1 / 2 : ℝ) • w) := by
      rw [smul_sub, smul_smul]
      norm_num
    rw [he, norm_smul]
    norm_num
    dsimp [C]
    linarith
  have swap (u v : Entry l k) : pairError m V u v = pairError m V v u := by
    rw [B.pair_eq, B.pair_eq, d.algebra.comm (V u), mul_comm (B.entry u)]
  have pair (u v : Entry l k) : pairError m V u v =
      (2 : ℝ) • m (E (B.entry u)) (E (B.entry v)) - E ((2 : ℝ) • (B.entry u * B.entry v)) := by
    simp [B.pair_eq, E, B.extend_entry]
  have same (u v : Entry l k) (hu : IsOld u) (hv' : IsOld v) : ‖pairError m V u v‖ ≤ C := by
    rcases hu with hu | hu <;> rcases hv' with hv' | hv'
    · exact old_pair D re hr F B V hv u v hu hv'
    · exact old_new_pair D re hr F B V hv u v hu hv'
    · rw [swap]
      exact old_new_pair D re hr F B V hv v u hv' hu
    · rw [pair, B.last_entry u hu, B.last_entry v hv', diagonalEntry_sq, map_smul]
      change ‖(2 : ℝ) • m (E Q) (E Q) - (2 : ℝ) • E Q‖ ≤ _
      rw [hQ, ← smul_sub, norm_smul]
      grw [d.residual_le, H.diagonal]
      norm_num [C, relatorBound]
      linarith
  have atLink (u v : Entry l k) (hu : IsLink u) (hv' : IsOld v ∨ IsLink v)
      (h0 : v.val.2.1.val < l → v.val.1.val = 0) : ‖pairError m V u v‖ ≤ C := by
    have eT : B.entry u = T := B.link_entry p hp u hu
    rcases hv' with (ho | hq) | ht
    · let i : Fin l := ⟨v.val.2.1.val, ho⟩
      have h₁ : v.val.1 = p.castSucc := Fin.ext ((h0 ho).trans hp.symm)
      have h₂ : v.val.2.1 = i.castSucc := Fin.ext rfl
      by_cases hip : i = p
      · have eP : B.entry v = P := by simp [ScalarBasis.entry, h₁, h₂, hip, P]
        rw [pair, eT, eP, (double_incident_diagonal (K := K) p.castSucc (Fin.last l)
          (Fin.castSucc_ne_last _)).1, hT, hP, d.algebra.comm]
        exact halved _ _ D.link_half.1
      · have hedge : B.entry v = edgeEntry p.castSucc i.castSucc (B.element v.val.2.2) := by
          simp [ScalarBasis.entry, h₁, h₂, Ne.symm hip]
        rw [incident_edge_pair D re F B p i hp hip hf V hv u v hu hedge ho, norm_zero]
        exact hC
    · rw [pair, eT, B.last_entry v hq, (double_incident_diagonal (K := K) p.castSucc (Fin.last l)
        (Fin.castSucc_ne_last _)).2, hT, hQ, d.algebra.comm]
      apply halved
      exact D.link_half.2.trans (by unfold relatorBound; linarith)
    · rw [pair, eT, B.link_entry p hp v ht, real_edge_sq _ _ (Fin.castSucc_ne_last _),
        map_smul, map_add, hP, hQ, hT, ← smul_sub, norm_smul]
      norm_num
      dsimp [C]
      rw [mul_assoc]
      exact mul_le_mul_of_nonneg_left (D.link_square hm) zero_le_two
  change (IsOld a ∧ IsOld b) ∨ (IsLink a ∧ (IsOld b ∨ IsLink b)) ∨
    (IsLink b ∧ IsOld a) ∨ ExactSeed a b at hab
  rcases hab with ⟨ha, hb⟩ | ⟨ha, hb⟩ | ⟨hb, ha⟩ | h
  · exact same a b ha hb
  · exact atLink a b ha hb (fun ho ↦ by
      by_contra hn
      exact haway (Or.inr ⟨ho, hn, ha.1, ha.2.1⟩))
  · rw [swap]
    exact atLink b a hb (Or.inl ha) (fun ho ↦ by
      by_contra hn
      exact haway (Or.inl ⟨ho, hn, hb.1, hb.2.1⟩))
  · rw [hexact _ _ h, norm_zero]
    exact hC

end AlmostIdempotent.N2.ColumnCompression
