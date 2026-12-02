/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products

/-!
# Comparing product words in a subspace and its ambient algebra

## Implementation notes

Simultaneous size and error estimates compose along a binary product tree. The Jordan
identity involves two trees with four leaves and three internal vertices each.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {B : Submodule ℝ A} {m : Product A} {n : Product B} {k : ℝ}

/-- The two evaluations of a word have size at most `w` and differ by at most `d`. -/
private structure Compared (x : B) (a : A) (w d : ℝ) : Prop where
  left : ‖x‖ ≤ w
  right : ‖a‖ ≤ w
  error : ‖(x : A) - a‖ ≤ d

/-- At a leaf the two evaluations agree. -/
private theorem comparedLeaf (x : B) : Compared x x ‖x‖ 0 :=
  ⟨le_rfl, le_rfl, by simp⟩

/-- Bilinear propagation of a word comparison. -/
private theorem Compared.mul {x y : B} {a b : A} {v w d f : ℝ}
    (hx : Compared x a v d) (hy : Compared y b w f)
    (hk : 0 ≤ k) (hm : ∀ a b, ‖m a b‖ ≤ 2 * ‖a‖ * ‖b‖)
    (hn : ∀ x y, ‖n x y‖ ≤ 2 * ‖x‖ * ‖y‖)
    (hclose : ∀ x y, ‖(n x y : A) - m x y‖ ≤ k * ‖x‖ * ‖y‖) :
    Compared (n x y) (m a b) (2 * v * w) (k * v * w + 2 * d * w + 2 * v * f) := by
  have hv := (norm_nonneg _).trans hx.left
  have hd := (norm_nonneg _).trans hx.error
  have hf := (norm_nonneg _).trans hy.error
  have hy' : ‖(y : A)‖ ≤ w := hy.left
  refine ⟨(hn x y).trans ?_, (hm a b).trans ?_, ?_⟩
  · gcongr <;> first | exact hx.left | exact hy.left
  · gcongr <;> first | exact hx.right | exact hy.right
  · have he : (n x y : A) - m a b = ((n x y : A) - m x y) +
        m ((x : A) - a) y + m a ((y : A) - b) := by
      simp only [map_sub, LinearMap.sub_apply]
      abel
    rw [he]
    calc
      _ ≤ ‖(n x y : A) - m x y‖ + ‖m ((x : A) - a) y‖ + ‖m a ((y : A) - b)‖ :=
        (norm_add_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)
      _ ≤ _ := by
        grw [hclose, hm, hm, hx.error, hy.error, hx.right, hx.left, hy.left, hy']

/-- Transferring the degree-four Jordan estimate costs at most twenty-four product errors. -/
theorem subspaceJordanBound {ε : ℝ} {e : A} (h : IsNormApproxJB ε m e)
    (hk : 0 ≤ k) (hm : ∀ a b, ‖m a b‖ ≤ 2 * ‖a‖ * ‖b‖)
    (hn : ∀ x y, ‖n x y‖ ≤ 2 * ‖x‖ * ‖y‖)
    (hclose : ∀ x y, ‖(n x y : A) - m x y‖ ≤ k * ‖x‖ * ‖y‖) (x y : B) :
    ‖n (n (n x x) y) x - n (n x x) (n y x)‖ ≤ (ε + 24 * k) * ‖x‖ ^ 3 * ‖y‖ := by
  have hx := comparedLeaf x
  have hy := comparedLeaf y
  have hxx := hx.mul hx hk hm hn hclose
  have hyx := hy.mul hx hk hm hn hclose
  have hl := ((hxx.mul hy hk hm hn hclose).mul hx hk hm hn hclose).error
  have hr := (hxx.mul hyx hk hm hn hclose).error
  have hj := h.jordan (x : A) y
  let L : B := n (n (n x x) y) x
  let R : B := n (n x x) (n y x)
  let a := m (m (m x x) y) x
  let b := m (m x x) (m y x)
  have he : (L : A) - R = ((L : A) - a) + (a - b) - ((R : A) - b) := by abel
  change ‖(L : A) - R‖ ≤ _
  rw [he]
  have ht := (norm_sub_le (((L : A) - a) + (a - b)) ((R : A) - b)).trans
    (add_le_add (norm_add_le _ _) le_rfl)
  apply ht.trans
  apply (add_le_add (add_le_add hl hj) hr).trans
  change _ ≤ (ε + 24 * k) * ‖(x : A)‖ ^ 3 * ‖(y : A)‖
  simp only [Submodule.norm_coe]
  exact le_of_eq (by ring)

end AlmostIdempotent.N2
