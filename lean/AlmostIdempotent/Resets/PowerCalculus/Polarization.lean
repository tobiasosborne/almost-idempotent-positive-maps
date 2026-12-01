/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Tactic.Abel
public import Mathlib.Tactic.Linarith

/-!
# Four-variable polarization of the Jordan defect

## Implementation notes

Taking two signed differences of the cubic isolates the three mixed commutators.
The three products of pairs are invariant under exchanging the outer argument
with the test vector.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The outer three terms in the polarized Jordan word. -/
private def triple (m : Product A) (b c g k : A) :=
  m b (m (m c g) k) + m c (m (m g b) k) + m g (m (m b c) k)

/-- The three pairings of four elements. -/
private def pairs (m : Product A) (b c g k : A) :=
  m (m c g) (m b k) + m (m g b) (m c k) + m (m b c) (m g k)

/-- Signed polarization on four contractions. -/
private theorem polarized {m : Product A} {η : ℝ} (hη : 0 ≤ η)
    (hc : ∀ b c, m b c = m c b)
    (hJ : ∀ b k, ‖m b (m (m b b) k) - m (m b b) (m b k)‖ ≤ η * ‖b‖ ^ 3 * ‖k‖)
    {b c g k : A} (hb : ‖b‖ ≤ 1) (hc' : ‖c‖ ≤ 1) (hg : ‖g‖ ≤ 1) (hk : ‖k‖ ≤ 1) :
    ‖triple m b c g k - pairs m b c g k‖ ≤ 14 * η := by
  let F := fun a : A ↦ m a (m (m a a) k) - m (m a a) (m a k)
  have he : (8 : ℕ) • (triple m b c g k - pairs m b c g k) =
      F (b + c + g) - F (b + c - g) - F (b - c + g) + F (b - c - g) := by
    dsimp only [F, triple, pairs]
    simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply]
    simp only [hc]
    abel
  have boundF (a : A) (ha : ‖a‖ ≤ 3) : ‖F a‖ ≤ 27 * η := by
    apply (hJ a k).trans
    calc
      _ ≤ η * (3 : ℝ) ^ 3 * 1 := by gcongr
      _ = _ := by ring
  have h₁ := boundF (b + c + g) (by linarith [norm_add_le b c, norm_add_le (b + c) g])
  have h₂ := boundF (b + c - g) (by linarith [norm_add_le b c, norm_sub_le (b + c) g])
  have h₃ := boundF (b - c + g) (by linarith [norm_sub_le b c, norm_add_le (b - c) g])
  have h₄ := boundF (b - c - g) (by linarith [norm_sub_le b c, norm_sub_le (b - c) g])
  have hn := congrArg norm he
  rw [← Nat.cast_smul_eq_nsmul ℝ, norm_smul] at hn
  norm_num at hn
  linarith [norm_sub_le (F (b + c + g)) (F (b + c - g)),
    norm_sub_le (F (b + c + g) - F (b + c - g)) (F (b - c + g)),
    norm_add_le (F (b + c + g) - F (b + c - g) - F (b - c + g)) (F (b - c - g))]

/-- Exchanging the test argument with an outer multiplier gives the
approximate recurrence for powers (t2-reset-linf 1.2). -/
theorem jordanPowerRelation {m : Product A} {η : ℝ} (hη : 0 ≤ η)
    (hc : ∀ b c, m b c = m c b)
    (hJ : ∀ b k, ‖m b (m (m b b) k) - m (m b b) (m b k)‖ ≤ η * ‖b‖ ^ 3 * ‖k‖)
    {u a k : A} (hu : ‖u‖ ≤ 1) (ha : ‖a‖ ≤ 1) (hk : ‖k‖ ≤ 1) :
    ‖m (m u (m u a)) k - (m u (m (m u a) k) + m u (m (m u a) k) +
      m a (m (m u u) k) - m a (m u (m u k)) - m u (m u (m a k)))‖ ≤ 28 * η := by
  have h₁ := polarized hη hc hJ hk ha hu hu
  have h₂ := polarized hη hc hJ hu ha hu hk
  have he : pairs m k a u u = pairs m u a u k := by simp only [pairs, hc]; abel
  rw [he] at h₁
  have hh := norm_sub_le (triple m k a u u - pairs m u a u k)
    (triple m u a u k - pairs m u a u k)
  rw [sub_sub_sub_cancel_right] at hh
  have he' : triple m k a u u - triple m u a u k =
      m (m u (m u a)) k - (m u (m (m u a) k) + m u (m (m u a) k) +
      m a (m (m u u) k) - m a (m u (m u k)) - m u (m u (m a k))) := by
    simp only [triple, hc]
    abel
  rw [← he']
  linarith

/-- The commutator of two multipliers satisfies the Leibniz identity up to the
polarized Jordan defect. All four entries are contractions. -/
theorem jordanDerivationRelation {m : Product A} {η : ℝ} (hη : 0 ≤ η)
    (hc : ∀ b c, m b c = m c b)
    (hJ : ∀ b k, ‖m b (m (m b b) k) - m (m b b) (m b k)‖ ≤ η * ‖b‖ ^ 3 * ‖k‖)
    {b c x y : A} (hb : ‖b‖ ≤ 1) (hc' : ‖c‖ ≤ 1) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) :
    let D := fun z ↦ m b (m c z) - m c (m b z)
    ‖D (m x y) - m (D x) y - m x (D y)‖ ≤ 28 * η := by
  have h₁ := polarized hη hc hJ hb hx hy hc'
  have h₂ := polarized hη hc hJ hc' hx hy hb
  have he : pairs m b x y c = pairs m c x y b := by simp only [pairs, hc]; abel
  rw [he] at h₁
  have hh := norm_sub_le (triple m b x y c - pairs m c x y b)
    (triple m c x y b - pairs m c x y b)
  rw [sub_sub_sub_cancel_right] at hh
  dsimp only
  have he' : triple m b x y c - triple m c x y b =
      (m b (m c (m x y)) - m c (m b (m x y))) - m (m b (m c x) - m c (m b x)) y -
      m x (m b (m c y) - m c (m b y)) := by
    simp only [triple, map_sub, LinearMap.sub_apply, hc]
    abel
  rw [← he']
  linarith

end AlmostIdempotent.N2
