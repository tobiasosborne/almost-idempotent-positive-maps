/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Data.List.Basic
public import Mathlib.Tactic.Convert

/-!
# Moving a repeated letter to the endpoints

## Implementation notes

A rotation or an exchange costs one move. Once a pivot letter is at the right endpoint,
an exchange followed by a rotation moves the leading letter past the pivot's next occurrence.
Only the prefix up to the fourth letter is needed to choose a pivot.
-/

@[expose] public section

namespace AlmostIdempotent.JordanPolynomial.Cohn

variable {ι : Type*}

/-- A sequence of rotations and endpoint exchanges ending at a word with equal endpoints. -/
inductive Route : List ι → ℕ → Prop where
  /-- The two endpoints already coincide. -/
  | stop (a : ι) (u : List ι) : Route (a :: (u ++ [a])) 0
  /-- Read a rotation backwards from its destination. -/
  | rotate (a : ι) (u : List ι) {n : ℕ} : Route (u ++ [a]) n → Route (a :: u) (n + 1)
  /-- Read an endpoint exchange backwards from its destination. -/
  | swap (a b : ι) (u : List ι) {n : ℕ} :
      Route (b :: (u ++ [a])) n → Route (a :: (u ++ [b])) (n + 1)

/-- Pass the letters in the gap between the chosen occurrences, keeping the pivot at the end. -/
private theorem seek (a : ι) (gap u : List ι) :
    Route ((gap ++ a :: u) ++ [a]) (2 * gap.length) := by
  induction gap generalizing u with
  | nil => exact Route.stop a u
  | cons b gap ih =>
    let middle := gap ++ a :: u
    have next : Route ((middle ++ [b]) ++ [a]) (2 * gap.length) := by
      simpa [middle, List.append_assoc] using ih (u ++ [b])
    convert Route.swap b a middle (Route.rotate a (middle ++ [b]) next) using 1
    simp [middle]

/-- Rotate to the first chosen occurrence and then pass the gap. -/
private theorem reach (a : ι) (pre gap u : List ι) :
    Route (pre ++ a :: (gap ++ a :: u)) (pre.length + 1 + 2 * gap.length) := by
  induction pre generalizing u with
  | nil =>
    simpa [Nat.add_comm] using Route.rotate a (gap ++ a :: u) (seek a gap u)
  | cons b pre ih =>
    have next := ih (u ++ [b])
    have rotated : Route ((pre ++ a :: (gap ++ a :: u)) ++ [b])
        (pre.length + 1 + 2 * gap.length) := by
      simpa [List.append_assoc] using next
    change Route (b :: (pre ++ a :: (gap ++ a :: u)))
      (pre.length + 1 + 1 + 2 * gap.length)
    convert Route.rotate b _ rotated using 1
    omega

/-- Among the first four letters there is a repeat reachable in at most five moves. -/
theorem short_route (a b c d : Fin 3) (u : List (Fin 3)) :
    ∃ n ≤ 5, Route (a :: b :: c :: d :: u) n := by
  have pigeonhole : ∀ i j k l : Fin 3, i = j ∨ i = k ∨ i = l ∨ j = k ∨ j = l ∨ k = l := by
    decide
  rcases pigeonhole a b c d with h | h | h | h | h | h <;> subst_vars
  · exact ⟨1, by decide, reach _ [] [] (c :: d :: u)⟩
  · exact ⟨3, by decide, reach _ [] [b] (d :: u)⟩
  · exact ⟨5, by decide, reach _ [] [b, c] u⟩
  · exact ⟨2, by decide, reach _ [a] [] (d :: u)⟩
  · exact ⟨4, by decide, reach _ [a] [c] u⟩
  · exact ⟨3, by decide, reach _ [a, b] [] u⟩

end AlmostIdempotent.JordanPolynomial.Cohn
