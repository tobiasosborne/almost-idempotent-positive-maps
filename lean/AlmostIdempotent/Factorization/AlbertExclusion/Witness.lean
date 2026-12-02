/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.McCrimmon
public import AlmostIdempotent.Jordan.Models.Instances
public import Mathlib.Tactic.NormNum

/-!
# Rational coordinates for the Glennie witness

## Implementation notes

Carry out the Cayley–Dickson calculation over the rationals. Coercion of the two quaternion
components commutes with the symmetrized matrix product. The JB square law then computes the
norms from quartic identities, without diagonalizing any octonionic matrix.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.AlbertWitness

open scoped Quaternion

private abbrev O := ℍ[ℚ] × ℍ[ℚ]
private abbrev M := Fin 3 → Fin 3 → O

/-- Componentwise embedding of a rational quaternion. -/
private noncomputable def liftQ (a : ℍ[ℚ]) : ℍ[ℝ] := ⟨a.re, a.imI, a.imJ, a.imK⟩

/-- Embed a rational Cayley–Dickson pair into the project's octonions. -/
private noncomputable def liftO (a : O) : Octonion := ⟨liftQ a.1, liftQ a.2⟩

/-- Entrywise extension of scalars. -/
private noncomputable def liftM (a : M) : Matrix (Fin 3) (Fin 3) Octonion := fun i j ↦ liftO (a i j)

/-- Rational octonion multiplication in the fixed Cayley–Dickson convention. -/
private def octMul (a b : O) : O :=
  (a.1 * b.1 - star b.2 * a.2, b.2 * a.1 + a.2 * star b.1)

/-- Rational dot product of a row and a column. -/
private def dot (a b : M) (i j : Fin 3) : O :=
  octMul (a i 0) (b 0 j) + octMul (a i 1) (b 1 j) + octMul (a i 2) (b 2 j)

/-- Rational symmetrized matrix product. -/
private def circ (a b : M) : M := fun i j ↦ (1 / 2 : ℚ) • (dot a b i j + dot b a i j)

/-- Scalar extension respects addition. -/
private theorem lift_add (a b : O) : liftO (a + b) = liftO a + liftO b := by
  ext <;> simp [liftO, liftQ]

/-- Scalar extension respects subtraction. -/
private theorem lift_sub (a b : O) : liftO (a - b) = liftO a - liftO b := by
  change Octonion.mk (liftQ (a.1-b.1)) (liftQ (a.2-b.2)) =
    Octonion.mk (liftQ a.1 - liftQ b.1) (liftQ a.2 - liftQ b.2)
  ext <;> simp [liftQ]

/-- Scalar extension respects rational multiples. -/
private theorem lift_smul (t : ℚ) (a : O) : liftO (t • a) = (t : ℝ) • liftO a := by
  ext <;> simp [liftO, liftQ, smul_eq_mul]

/-- Scalar extension respects Cayley–Dickson multiplication. -/
private theorem lift_mul (a b : O) : liftO (octMul a b) = liftO a * liftO b := by
  ext <;> simp [liftO, liftQ, octMul, sub_eq_add_neg]

/-- The rational row-column calculation computes the real matrix product. -/
private theorem lift_dot (a b : M) (i j : Fin 3) :
    liftO (dot a b i j) = (liftM a * liftM b) i j := by
  simp [dot, lift_add, lift_mul, Matrix.mul_apply, Fin.sum_univ_three, liftM]

/-- Multiplication of Hermitian lifts is the lift of the rational symmetrization. -/
private theorem mul_eq_lift {A B : Albert} {a b : M}
    (ha : A.val = liftM a) (hb : B.val = liftM b) : (A * B).val = liftM (circ a b) := by
  funext i j
  simp [HermMat.mul_val, ha, hb, liftM, circ, lift_smul, lift_add, lift_dot]

/-- Subtraction of Hermitian lifts. -/
private theorem sub_eq_lift {A B : Albert} {a b : M}
    (ha : A.val = liftM a) (hb : B.val = liftM b) : (A - B).val = liftM (a - b) := by
  funext i j
  simp [ha, hb, liftM, lift_sub]

/-- Doubling a Hermitian lift. -/
private theorem twice_eq_lift {A : Albert} {a : M} (ha : A.val = liftM a) :
    ((2 : ℕ) • A).val = liftM (2 • a) := by
  funext i j
  simp only [two_nsmul, HermMat.add_val, ha, Pi.add_apply, Matrix.add_apply, liftM, lift_add]

/-- Addition of Hermitian lifts. -/
private theorem add_eq_lift {A B : Albert} {a b : M}
    (ha : A.val = liftM a) (hb : B.val = liftM b) : (A + B).val = liftM (a + b) := by
  funext i j
  simp [ha, hb, liftM, lift_add]

/-- Extension of scalars for the entire bracketed polynomial. -/
private theorem glennie_eq_lift {A B C : Albert} {a b c : M}
    (ha : A.val = liftM a) (hb : B.val = liftM b) (hc : C.val = liftM c) :
    (Inputs.glennie (· * ·) A B C).val = liftM (Inputs.glennie circ a b c) := by
  unfold Inputs.glennie
  dsimp only
  repeat' first | apply sub_eq_lift | apply add_eq_lift | apply twice_eq_lift |
    apply mul_eq_lift | assumption

/-- Rational conjugation. -/
private def conj (a : O) : O := (star a.1, -a.2)

/-- The lower triangle is reconstructed from the six upper triangle entries. -/
private def herm (a b c d e f : O) : M :=
  ![![a, b, c], ![conj b, d, e], ![conj c, conj e, f]]

/-- A multiple of a single octonion basis element. -/
private def basis (n : Fin 8) (q : ℚ) : O :=
  ![(⟨q,0,0,0⟩,0), (⟨0,q,0,0⟩,0), (⟨0,0,q,0⟩,0), (⟨0,0,0,q⟩,0),
    (0,⟨q,0,0,0⟩), (0,⟨0,q,0,0⟩), (0,⟨0,0,q,0⟩), (0,⟨0,0,0,q⟩)] n

/-- Diagonal difference, scaled imaginary edges, scaled real edges and unit output edge. -/
private def x : M := herm (basis 0 1) 0 0 0 0 (basis 0 (-1))
private def y : M := herm 0 (basis 1 (1/3)) (basis 2 (1/3)) 0 (basis 4 (1/3)) 0
private def z : M := herm 0 (basis 0 (1/2)) 0 0 (basis 0 (1/2)) 0
private def edge : M := herm 0 0 (basis 7 1) 0 0 0

/-- Decidable equality by the four rational coefficients. -/
private instance : DecidableEq ℍ[ℚ] := fun a b ↦
  decidable_of_iff (a.re = b.re ∧ a.imI = b.imI ∧ a.imJ = b.imJ ∧ a.imK = b.imK)
    ⟨fun ⟨h₁,h₂,h₃,h₄⟩ ↦ Quaternion.ext a b h₁ h₂ h₃ h₄, fun h ↦ by simp [h]⟩

/-- Lift a rational Hermitian matrix, checking its conjugate symmetry before coercion. -/
private noncomputable def liftHerm (a : M) (h : ∀ i j, conj (a j i) = a i j) : Albert :=
  ⟨liftM a, by
    funext i j
    change star (liftO (a j i)) = liftO (a i j)
    rw [← h i j]
    ext <;> simp [conj, liftO, liftQ]⟩

section Polynomial

variable {V : Type*} [AddCommGroup V] (m : V → V → V)

/-- Quadratic representation for the supplied product. -/
private def quad (a b : V) := 2 • m a (m a b) - m (m a a) b

/-- Symmetric triple product. -/
private def triple (a b c : V) := 2 • (m a (m b c) + m c (m a b) - m b (m a c))

/-- The non-antisymmetrized octad. -/
private def octad (a b c : V) :=
  triple m (quad m a (quad m b c)) c (2 • m a b) -
    quad m a (quad m b (quad m c (2 • m a b)))

/-- Unfold the two octads before specializing to rational matrices. -/
private theorem glennie_octads (a b c : V) :
    Inputs.glennie m a b c = octad m a b c - octad m b a c := rfl

end Polynomial

/-- The diagonal projection on coordinates one and three. -/
private def diag13 : M := herm (basis 0 (1)) 0 0 0 0 (basis 0 (1))

/-- The square of the imaginary-edge input. -/
private def ySquare : M := herm (basis 0 (2/9)) (basis 6 (-1/9)) (basis 5 (1/9))
    (basis 0 (2/9)) (basis 3 (-1/9)) (basis 0 (2/9))

/-- The square of the real-edge input. -/
private def zSquare : M := herm (basis 0 (1/4)) 0 (basis 0 (1/4)) (basis 0 (1/2)) 0 (basis 0 (1/4))

/-- The anticommutator of the two first inputs. -/
private def d : M := herm 0 (basis 1 (1/3)) 0 0 (basis 4 (-1/3)) 0

/-- The first quadratic representation U_y z. -/
private def uyz : M := herm 0 (basis 0 (-1/18) + basis 5 (-1/18))
    (basis 3 (1/18) + basis 6 (1/18)) 0 (basis 0 (-1/18) + basis 5 (-1/18)) 0

/-- The nested value U_x U_y z. -/
private def uxuyz : M := herm 0 0 (basis 3 (-1/18) + basis 6 (-1/18)) 0 0 0

/-- The intermediate value U_z [x,y]. -/
private def uzd : M := herm 0 (basis 1 (-1/12) + basis 4 (-1/12)) 0 0
    (basis 1 (1/12) + basis 4 (1/12)) 0

/-- The intermediate value U_y U_z [x,y]. -/
private def uyuzd : M := herm 0 (basis 4 (1/54)) (basis 7 (1/54)) 0 (basis 1 (-1/54)) 0

/-- The second term of the forward octad. -/
private def uxuyuzd : M := herm 0 0 (basis 7 (-1/54)) 0 0 0

/-- The first term of the forward octad. -/
private def leftTriple : M := herm 0 0 (basis 7 (1/54)) 0 0 0

/-- The anticommutator in the forward order. -/
private theorem hxy : 2 • circ x y = d := by decide +kernel

/-- The reversed anticommutator. -/
private theorem hyx : 2 • circ y x = d := by decide +kernel

/-- The inner quadratic representation of the forward octad. -/
private theorem hyz : quad circ y z = uyz := by
  have h1 : circ y z = herm 0 (basis 2 (1/12)) (basis 1 (1/12) + basis 4 (1/12)) 0 (basis 2 (1/12))
      0 := by decide +kernel
  have h2 : circ y y = ySquare := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The outer quadratic representation in the triple term. -/
private theorem hxyz : quad circ x uyz = uxuyz := by
  have h1 : circ x uyz = herm 0 (basis 0 (-1/36) + basis 5 (-1/36)) 0 0 (basis 0 (1/36) + basis 5
      (1/36)) 0 := by decide +kernel
  have h2 : circ x x = diag13 := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The common innermost quadratic representation of the anticommutator. -/
private theorem hz : quad circ z d = uzd := by
  have h1 : circ z d = herm 0 0 (basis 1 (1/12) + basis 4 (-1/12)) 0 0 0 := by decide +kernel
  have h2 : circ z z = zSquare := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The middle quadratic representation of the forward octad. -/
private theorem hy : quad circ y uzd = uyuzd := by
  have h1 : circ y uzd = herm (basis 0 (-1/36)) (basis 3 (1/72) + basis 6 (-1/72)) 0 0 (basis 3
      (1/72) + basis 6 (-1/72)) (basis 0 (1/36)) := by decide +kernel
  have h2 : circ y y = ySquare := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The last quadratic representation of the forward octad. -/
private theorem hx : quad circ x uyuzd = uxuyuzd := by
  have h1 : circ x uyuzd = herm 0 (basis 4 (1/108)) 0 0 (basis 1 (1/108)) 0 := by decide +kernel
  have h2 : circ x x = diag13 := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The forward triple product. -/
private theorem htr : triple circ uxuyz z d = leftTriple := by
  have h1 : circ z d = herm 0 0 (basis 1 (1/12) + basis 4 (-1/12)) 0 0 0 := by decide +kernel
  have h2 : circ uxuyz z = herm 0 (basis 3 (-1/72) + basis 6 (-1/72)) 0 0 (basis 3 (-1/72) + basis
      6 (-1/72)) 0 := by decide +kernel
  have h3 : circ uxuyz d = herm 0 (basis 2 (1/108) + basis 7 (-1/108)) 0 0 (basis 2 (-1/108) +
      basis 7 (-1/108)) 0 := by decide +kernel
  rw [triple, h1, h2, h3]
  decide +kernel

/-- The first quadratic representation of the reverse triple term vanishes. -/
private theorem hrev : quad circ x z = 0 := by
  have h1 : circ x z = herm 0 (basis 0 (1/4)) 0 0 (basis 0 (-1/4)) 0 := by decide +kernel
  have h2 : circ x x = diag13 := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The quadratic representation of the zero matrix vanishes. -/
private theorem hy₀ : quad circ y 0 = 0 := by
  have h1 : circ y 0 = 0 := by decide +kernel
  have h2 : circ y y = ySquare := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The middle quadratic representation of the reverse octad vanishes. -/
private theorem hx₀ : quad circ x uzd = 0 := by
  have h1 : circ x uzd = herm 0 (basis 1 (-1/24) + basis 4 (-1/24)) 0 0 (basis 1 (-1/24) + basis 4
      (-1/24)) 0 := by decide +kernel
  have h2 : circ x x = diag13 := by decide +kernel
  rw [quad, h1, h2]
  decide +kernel

/-- The reverse triple product vanishes. -/
private theorem ht₀ : triple circ 0 z d = 0 := by
  have h1 : circ z d = herm 0 0 (basis 1 (1/12) + basis 4 (-1/12)) 0 0 0 := by decide +kernel
  have h2 : circ 0 z = 0 := by decide +kernel
  have h3 : circ 0 d = 0 := by decide +kernel
  rw [triple, h1, h2, h3]
  decide +kernel

/-- The two octads evaluated one quadratic representation at a time. -/
private theorem rational_witness : Inputs.glennie circ x y z = (1/27 : ℚ) • edge := by
  simp only [glennie_octads, octad, hxy, hyx, hyz, hxyz, hz, hy, hx, htr, hrev, hy₀,
    hx₀, ht₀, sub_zero]
  decide +kernel

/-- If the square is a scalar multiple of an idempotent, its nonzero norm is the scalar. -/
private theorem quartic_norm {A : Albert} {a s : M} {t : ℚ} (ha : A.val = liftM a)
    (hs : circ a a = s) (hss : circ s s = t • s) (ht : 0 ≤ t) :
    ‖A‖ = 0 ∨ ‖A‖ ^ 2 = (t : ℝ) := by
  have hb : (A * A).val = liftM s := hs ▸ mul_eq_lift ha ha
  have he : (A * A) * (A * A) = (t : ℝ) • (A * A) := by
    apply HermMat.ext
    rw [mul_eq_lift hb hb, hss, HermMat.smul_val, hb]
    funext i j
    exact lift_smul _ _
  have hn : ‖(A*A)*(A*A)‖ = ‖(t : ℝ) • (A*A)‖ := congrArg norm he
  let _ : NormSMulClass ℝ Albert := @NormedSpace.toNormSMulClass ℝ Albert _ _ _
  have ht' : 0 ≤ (t : ℝ) := by exact_mod_cast ht
  have hsq (T : Albert) : ‖T*T‖ = ‖T‖^2 := HermMat.unitalJBLaws.norm_sq T
  simp only [hsq, norm_smul, Real.norm_eq_abs,
    abs_of_nonneg ht'] at hn
  have hf : ‖A‖ ^ 2 * (‖A‖ ^ 2 - (t : ℝ)) = 0 := by nlinarith only [hn]
  rcases mul_eq_zero.mp hf with h | h
  · exact Or.inl ((pow_eq_zero_iff (by decide : 2 ≠ 0)).mp h)
  · exact Or.inr (sub_eq_zero.mp h)

/-- The three rational inputs are contractions and their Glennie value has norm exactly 1/27. -/
theorem exists_witness : ∃ A B C : Albert, ‖A‖ ≤ 1 ∧ ‖B‖ ≤ 1 ∧ ‖C‖ ≤ 1 ∧
    ‖Inputs.glennie (· * ·) A B C‖ = 1 / 27 := by
  let A := liftHerm x (by decide +kernel)
  let B := liftHerm y (by decide +kernel)
  let C := liftHerm z (by decide +kernel)
  let D := liftHerm edge (by decide +kernel)
  have hnA := quartic_norm (A := A) (a := x) rfl (s := diag13) (by decide +kernel)
    (t := 1) (by decide +kernel) (by decide +kernel)
  have hnB := quartic_norm (A := B) (a := y) rfl (s := ySquare) (by decide +kernel)
    (t := 1/3) (by decide +kernel) (by decide +kernel)
  have hnC := quartic_norm (A := C) (a := z) rfl (s := zSquare) (by decide +kernel)
    (t := 1/2) (by decide +kernel) (by decide +kernel)
  have hnD := quartic_norm (A := D) (a := edge) rfl (s := diag13) (by decide +kernel) (t := 1)
    (by decide +kernel) (by decide +kernel)
  have hg : Inputs.glennie (· * ·) A B C = (1/27 : ℝ) • D := by
    apply HermMat.ext
    rw [glennie_eq_lift (a := x) (b := y) (c := z) rfl rfl rfl, rational_witness]
    funext i j
    change liftO ((1/27 : ℚ) • edge i j) = (1/27 : ℝ) • liftO (edge i j)
    simpa using lift_smul (1/27) (edge i j)
  have hD : D ≠ 0 := by
    intro h
    have := congrArg (fun T : Albert ↦ (T.val 0 2).snd.imK) h
    norm_num [D, liftHerm, liftM, liftO, liftQ, edge, herm, basis] at this
  refine ⟨A, B, C, ?_, ?_, ?_, ?_⟩
  · rcases hnA with h | h <;> norm_num only [Rat.cast_one] at h <;> nlinarith
  · rcases hnB with h | h <;> norm_num at h <;> nlinarith
  · rcases hnC with h | h <;> norm_num at h <;> nlinarith
  · have hd := hnD.resolve_left (norm_ne_zero_iff.mpr hD)
    norm_num only [Rat.cast_one] at hd
    let _ : NormSMulClass ℝ Albert := @NormedSpace.toNormSMulClass ℝ Albert _ _ _
    rw [hg, norm_smul, show ‖D‖ = 1 by
      exact (sq_eq_one_iff.mp hd).resolve_right (by
        have hn : 0 ≤ ‖D‖ := norm_nonneg D
        linarith)]
    norm_num

end AlmostIdempotent.Factorization.AlbertWitness
