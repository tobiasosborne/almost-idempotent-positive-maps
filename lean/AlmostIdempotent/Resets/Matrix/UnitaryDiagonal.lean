/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Coordinates
public import AlmostIdempotent.Resets.Matrix.Diagonal
public import AlmostIdempotent.Inputs.QuaternionSpectrum
public import Mathlib.Analysis.Matrix.Spectrum
public import Mathlib.LinearAlgebra.Matrix.Permutation

/-!
# The spectral diagonal for the full unitary conjugation group

## Implementation notes

Diagonal signs detect every off-diagonal entry individually. The trace argument uses
cyclicity only after taking real parts and thus applies to quaternionic coefficients.
-/

@[expose] public section

noncomputable section

open scoped Quaternion Matrix
open Matrix

namespace AlmostIdempotent.N2

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K] {n : ℕ}
  [HermMat.StandardCase K n]

/-- Every unitary gives a member of the conjugation group. -/
theorem action_mem (U : unitary (Matrix (Fin n) (Fin n) K)) :
    hermitianAction (Unitary.conjStarAlgAut ℝ _ U) ∈ matrixActionGroup K n :=
  ⟨U, Unitary.coe_mul_star_self U, Unitary.coe_star_mul_self U, fun _ ↦ rfl⟩

/-- All four invariances of the spectral diagonal hold for every matrix conjugation. -/
theorem action_properties (re : K →ₗ[ℝ] ℝ) (hc : ∀ a b, re (a * b) = re (b * a))
    {g : HermMat K n ≃ₗ[ℝ] HermMat K n} (hg : g ∈ matrixActionGroup K n) :
    g 1 = 1 ∧ (∀ x y, g (x * y) = g x * g y) ∧ (∀ x, ‖g x‖ = ‖x‖) ∧
      ∀ x, re (g x).val.trace = re x.val.trace := by
  obtain ⟨U, hU, hU', hg⟩ := hg
  let V : unitary (Matrix (Fin n) (Fin n) K) := ⟨U, hU', hU⟩
  let f := Unitary.conjStarAlgAut ℝ _ V
  have he : g = hermitianAction f := LinearEquiv.ext fun x ↦ HermMat.ext (hg x)
  refine ⟨he ▸ hermitianAction_one f, he ▸ hermitianAction_mul f,
    he ▸ hermitianAction_norm f, fun x ↦ ?_⟩
  rw [hg, realTrace_mul_comm re hc, ← Matrix.mul_assoc, hU', one_mul]

/-- A single negative sign at position i. -/
def signAt (i : Fin n) : Matrix (Fin n) (Fin n) K :=
  diagonal (fun k ↦ if k = i then -1 else 1)

omit [Algebra ℝ K] [StarModule ℝ K] [HermMat.StandardCase K n] in
/-- The single-sign matrix is unitary. -/
lemma signAt_mem (i : Fin n) : signAt (K := K) i ∈ unitary _ := by
  have hh : (signAt (K := K) i).conjTranspose = signAt i := by
    apply IsHermitian.ext
    intro k l
    by_cases h : k = l
    · subst l
      by_cases hki : k = i <;> simp [signAt, hki]
    · simp [signAt, diagonal, h, Ne.symm h]
  have hs : signAt (K := K) i * signAt i = 1 := by
    rw [signAt, diagonal_mul_diagonal, ← diagonal_one]
    congr 1
    funext j
    split <;> simp
  exact ⟨by simpa only [star_eq_conjTranspose, hh] using hs,
    by simpa only [star_eq_conjTranspose, hh] using hs⟩

/-- A diagonal is fixed by the sign changes, which negate each off-diagonal entry in turn. -/
theorem diagonal_fixed [Nontrivial K] (re : K →ₗ[ℝ] ℝ)
    (hreal : ∀ a : K, star a = a → algebraMap ℝ K (re a) = a)
    (x : HermMat K n) (hx : ∀ g ∈ matrixActionGroup K n,
      (∀ z, g (scalarDiagonal K n z) = scalarDiagonal K n z) → g x = x) :
    scalarDiagonal K n (readDiagonal re x) = x := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  by_cases h : i = j
  · subst j
    simpa [scalarDiagonal, readDiagonal] using hreal _ (x.isHermitian.apply i i)
  · let U : unitary (Matrix (Fin n) (Fin n) K) := ⟨signAt i, signAt_mem i⟩
    let g := hermitianAction (Unitary.conjStarAlgAut ℝ _ U)
    have hact (y : HermMat K n) (k l : Fin n) :
        (g y).val k l = (if k = i then -1 else 1) * y.val k l * (if l = i then -1 else 1) := by
      change (signAt (K := K) i * y.val * (signAt (K := K) i)ᴴ : Matrix (Fin n) (Fin n) K) k l = _
      unfold signAt
      rw [diagonal_conjTranspose, mul_diagonal, diagonal_mul]
      by_cases hl : l = i <;> simp [hl]
    have hfix (z : Diag n) : g (scalarDiagonal K n z) = scalarDiagonal K n z := by
      apply HermMat.ext
      apply Matrix.ext
      intro k l
      rw [hact]
      by_cases hkl : k = l
      · subst l
        by_cases hki : k = i <;> simp [hki]
      · simp [scalarDiagonal, diagonal, hkl]
    have he := congrArg (fun y : HermMat K n ↦ y.val i j) (hx g (action_mem U) hfix)
    change (g x).val i j = x.val i j at he
    rw [hact] at he
    have hneg : -(x.val i j) = x.val i j := by simpa [Ne.symm h] using he
    have hz : (2 : ℝ) • x.val i j = 0 := by rw [two_smul, ← neg_eq_iff_add_eq_zero]; exact hneg
    have heq := (smul_eq_zero.mp hz).resolve_left (by norm_num)
    simpa [scalarDiagonal, diagonal, h] using heq.symm

/-- Any permutation matrix implements the corresponding permutation of diagonal entries. -/
theorem diagonal_perm (π : Equiv.Perm (Fin n)) :
    ∃ g ∈ matrixActionGroup K n, ∀ z, g (scalarDiagonal K n z) = scalarDiagonal K n (z ∘ π) := by
  let U : unitary (Matrix (Fin n) (Fin n) K) := ⟨π.permMatrix K, by
    constructor <;> simp [star_eq_conjTranspose, ← permMatrix_mul]⟩
  refine ⟨_, action_mem U, fun z ↦ HermMat.ext ?_⟩
  change π.permMatrix K * diagonal _ * (π.permMatrix K)ᴴ = diagonal _
  rw [conjTranspose_permMatrix, PEquiv.toMatrix_toPEquiv_mul, PEquiv.mul_toMatrix_toPEquiv]
  apply Matrix.ext
  intro i j
  change (if π i = π j then _ else 0) = if i = j then _ else 0
  simp

/-- Assemble the spectral diagonal from a real-part functional and a Hermitian spectral theorem. -/
def unitaryDiagonal [Nontrivial K] (re : K →ₗ[ℝ] ℝ)
    (h1 : ∀ t, re (algebraMap ℝ K t) = t) (hreal : ∀ a : K, star a = a → algebraMap ℝ K (re a) = a)
    (hc : ∀ a b, re (a * b) = re (b * a))
    (hs : ∀ x : HermMat K n, ∃ U : unitary (Matrix (Fin n) (Fin n) K), ∃ z : Diag n,
      x.val = U.val * (scalarDiagonal K n z).val * U.val.conjTranspose) :
    SpectralDiagonal (matrixActionGroup K n).carrier n where
  incl := ⟨scalarDiagonal K n, scalarDiagonal_norm⟩
  one_eq := scalarDiagonal_one
  mul_eq := scalarDiagonal_mul
  read := readDiagonal re
  left_inv z := funext fun i ↦ by simp [readDiagonal, scalarDiagonal, h1]
  tr := (LinearMap.lsum ℝ (fun _ : Fin n ↦ ℝ) ℝ (fun _ ↦ LinearMap.id)).comp (readDiagonal re)
  tr_diag z := by simp [LinearMap.lsum_apply, readDiagonal, scalarDiagonal, h1]
  action g hg := by
    obtain ⟨h, hm, hn, htr⟩ := action_properties re hc hg
    refine ⟨h, hm, hn, fun x ↦ ?_⟩
    simpa [Matrix.trace, Matrix.diag, LinearMap.lsum_apply, readDiagonal] using htr x
  closed C _ _ hg := diagonalOutput_of_fixed _ _ (diagonal_fixed re hreal) C hg
  perm := diagonal_perm
  spectral x := by
    obtain ⟨U, z, hz⟩ := hs x
    exact ⟨_, action_mem U, z, HermMat.ext hz⟩

/-- Complex Hermitian matrices have a spectral diagonal for unitary conjugations. -/
def complexSpectralDiagonal (n : ℕ) : SpectralDiagonal (matrixActionGroup ℂ n).carrier n :=
  unitaryDiagonal Complex.reLm (by simp) (fun _ h ↦ Complex.conj_eq_iff_re.mp h)
    (fun a b ↦ by rw [mul_comm]) fun x ↦
    ⟨x.isHermitian.eigenvectorUnitary, x.isHermitian.eigenvalues, x.isHermitian.spectral_theorem⟩

/-- Quaternionic Hermitian matrices have a spectral diagonal for symplectic conjugations. -/
def quaternionSpectralDiagonal (n : ℕ) :
    SpectralDiagonal (matrixActionGroup ℍ[ℝ] n).carrier n := by
  refine unitaryDiagonal (QuaternionAlgebra.reₗ _ _ _) (fun _ ↦ rfl)
    (fun _ h ↦ (Quaternion.star_eq_self.mp h).symm) (fun a b ↦ ?_) (fun x ↦ ?_)
  · change (a * b).re = (b * a).re
    simp [mul_comm]
  · obtain ⟨Q, z, ⟨hQ, hQ'⟩, hz⟩ := Inputs.quat_hermitian_diagonalize x.val x.isHermitian
    refine ⟨⟨Q, hQ', hQ⟩, z, ?_⟩
    change x.val = Q * diagonal (fun i ↦ (z i : ℍ[ℝ])) * Qᴴ
    rw [← hz, ← Matrix.mul_assoc, ← Matrix.mul_assoc, hQ, one_mul, Matrix.mul_assoc, hQ, mul_one]

/-- For orthogonal conjugations, adjust the determinant by a diagonal sign. The corrected
action agrees on every diagonal simultaneously. -/
theorem correct_orientation (hn : 0 < n) {g : HermMat ℝ n ≃ₗ[ℝ] HermMat ℝ n}
    (hg : g ∈ matrixActionGroup ℝ n) :
    ∃ h ∈ specialOrthogonalActions n, ∀ z, h (scalarDiagonal ℝ n z) = g (scalarDiagonal ℝ n z) := by
  obtain ⟨U, hU, hU', hg⟩ := hg
  let i : Fin n := ⟨0, hn⟩
  let s := fun j : Fin n ↦ if j = i then U.det else 1
  let D := diagonal s
  have hd : U.det * U.det = 1 := by simpa using congrArg Matrix.det hU
  have hs (j : Fin n) : s j * s j = 1 := by by_cases h : j = i <;> simp [s, h, hd]
  have hD : D * D = 1 := by
    change diagonal s * diagonal s = 1
    simp [diagonal_mul_diagonal, hs, diagonal_one]
  have hDu : D ∈ unitary _ := ⟨by simpa [D, star_eq_conjTranspose] using hD,
    by simpa [D, star_eq_conjTranspose] using hD⟩
  let V : unitary (Matrix (Fin n) (Fin n) ℝ) := ⟨U, hU', hU⟩ * ⟨D, hDu⟩
  let f := hermitianAction (Unitary.conjStarAlgAut ℝ _ V)
  have hdet : D.det = U.det := by simp [D, Matrix.det_diagonal, s]
  refine ⟨f, ⟨U * D, by rw [Matrix.det_mul, hdet, hd], ?_, fun _ ↦ rfl⟩, fun z ↦ ?_⟩
  · exact V.prop.2
  · apply HermMat.ext
    rw [hg]
    change U * D * (scalarDiagonal ℝ n z).val * (U * D)ᴴ = _
    have hz : D * (scalarDiagonal ℝ n z).val * Dᴴ = (scalarDiagonal ℝ n z).val := by
      change diagonal s * diagonal _ * (diagonal s)ᴴ = diagonal _
      simp only [diagonal_conjTranspose, diagonal_mul_diagonal]
      congr 1
      funext j
      simp only [Pi.star_apply, star_trivial]
      rw [mul_right_comm, hs, one_mul]
    rw [Matrix.conjTranspose_mul, Matrix.mul_assoc U D, ← Matrix.mul_assoc _ Dᴴ,
      Matrix.mul_assoc U _ Dᴴ, hz]

/-- On the real two-by-two block the quarter-turn sends each diagonal to its trace
times the unit less the original diagonal. Normalization therefore makes the output
on two diagonals invariant under this quarter-turn, forcing its off-diagonal entry to vanish. -/
theorem two_by_two_closed (C : Product (HermMat ℝ 2))
    (hs : ∀ x y, C x y = C y x) (he : ∀ x, C 1 x = 0)
    (hg : ∀ g ∈ specialOrthogonalActions 2, ∀ x y, C (g x) (g y) = g (C x y))
    (x y : Diag 2) :
    let d := scalarDiagonal ℝ 2
    let r := readDiagonal (LinearMap.id : ℝ →ₗ[ℝ] ℝ)
    d (r (C (d x) (d y))) = C (d x) (d y) := by
  let Q : Matrix (Fin 2) (Fin 2) ℝ := !![0,-1;1,0]
  have hQ : Q ∈ unitary _ := by
    constructor <;> apply Matrix.ext <;> intro i j <;> fin_cases i <;> fin_cases j <;>
      norm_num [Q, Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, star_eq_conjTranspose]
  let V : unitary _ := ⟨Q, hQ⟩
  let g := hermitianAction (Unitary.conjStarAlgAut ℝ _ V)
  have hmem : g ∈ specialOrthogonalActions 2 :=
    ⟨Q, by norm_num [Q, Matrix.det_fin_two], by exact hQ.2, fun _ ↦ rfl⟩
  let d := scalarDiagonal ℝ 2
  have hdiag (z : Diag 2) : g (d z) = (z 0 + z 1) • 1 - d z := by
    apply HermMat.ext
    apply Matrix.ext
    intro i j
    change (Q * diagonal z * Qᴴ) i j = _
    fin_cases i <;> fin_cases j <;>
      simp [Q, Matrix.mul_apply, d, scalarDiagonal, diagonal, vecHead, vecTail]
  let w := C (d x) (d y)
  have hw : g w = w := by
    change g (C (d x) (d y)) = _
    rw [← hg g hmem, hdiag, hdiag]
    simp [hs _ 1, he, w]
  have hoff : w.val 0 1 = 0 := by
    have hh := congrArg (fun z : HermMat ℝ 2 ↦ z.val 0 1) hw
    change (Q * w.val * Qᴴ) 0 1 = _ at hh
    have hs' := w.isHermitian.apply 0 1
    simp [Q, Matrix.mul_apply, Matrix.vecMul, dotProduct, Fin.sum_univ_two] at hh
    simp at hs'
    linarith
  have hback : w.val 1 0 = 0 := by simpa [hoff] using w.isHermitian.apply 0 1
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  change diagonal (fun k ↦ w.val k k) i j = w.val i j
  fin_cases i <;> fin_cases j <;> simp [diagonal, hoff, hback]

/-- A real orthogonal conjugation can be implemented with determinant one on a diagonal.
The sign-test in the fixed subspace needs a third index. -/
def realSpectralDiagonal (hn : 2 ≤ n) : SpectralDiagonal (specialOrthogonalActions n) n := by
  let d : SpectralDiagonal (matrixActionGroup ℝ n).carrier n :=
    unitaryDiagonal (LinearMap.id : ℝ →ₗ[ℝ] ℝ)
    (fun _ ↦ rfl) (fun _ _ ↦ rfl) (fun a b ↦ mul_comm a b) fun x ↦
    ⟨x.isHermitian.eigenvectorUnitary, x.isHermitian.eigenvalues, x.isHermitian.spectral_theorem⟩
  refine { d with action := ?_, closed := ?_, perm := ?_, spectral := ?_ }
  · rintro g ⟨U, _, hU, hg⟩
    exact d.action g ⟨U, by simpa using hU, by simpa using mul_eq_one_comm.mp hU, by simpa using hg⟩
  · intro C hs he hg
    by_cases htwo : n = 2
    · subst n
      exact two_by_two_closed C hs he hg
    apply diagonalOutput_of_fixed d.incl d.read _ C hg
    intro x hx
    apply HermMat.ext
    apply Matrix.ext
    intro i j
    by_cases hij : i = j
    · subst j
      simp [d, unitaryDiagonal, scalarDiagonal, readDiagonal]
    · have hthird : ∃ k : Fin n, k ≠ i ∧ k ≠ j := by
        by_contra! h
        have hsub : (Finset.univ : Finset (Fin n)) ⊆ {i, j} := by
          intro k _
          by_cases hki : k = i
          · simp [hki]
          · simp [h k hki]
        have := Finset.card_le_card hsub
        simp [hij] at this
        omega
      obtain ⟨k, hki, hkj⟩ := hthird
      let S : Fin n → unitary (Matrix (Fin n) (Fin n) ℝ) := fun t ↦ ⟨signAt t, signAt_mem t⟩
      let V := S i * S k
      let g := hermitianAction (Unitary.conjStarAlgAut ℝ _ V)
      have hd (t : Fin n) : (signAt (K := ℝ) t).det = -1 := by
        simp [signAt, Matrix.det_diagonal]
      have hmem : g ∈ specialOrthogonalActions n :=
        ⟨V, by
          change (signAt (K := ℝ) i * signAt (K := ℝ) k : Matrix (Fin n) (Fin n) ℝ).det = _
          simp [hd],
          by exact V.prop.2, fun _ ↦ rfl⟩
      have hact (y : HermMat ℝ n) (u v : Fin n) : (g y).val u v =
          ((if u = i then -1 else 1) * (if u = k then -1 else 1)) * y.val u v *
          ((if v = k then -1 else 1) * (if v = i then -1 else 1)) := by
        change (signAt (K := ℝ) i * signAt (K := ℝ) k * y.val *
          (signAt (K := ℝ) i * signAt (K := ℝ) k)ᴴ : Matrix (Fin n) (Fin n) ℝ) u v = _
        simp only [signAt, diagonal_mul_diagonal, diagonal_conjTranspose, mul_diagonal,
          diagonal_mul, star_trivial]
        ac_rfl
      have hfix (z) : g (d.incl z) = d.incl z := by
        apply HermMat.ext
        apply Matrix.ext
        intro u v
        rw [hact]
        by_cases huv : u = v
        · subst v
          split_ifs <;> simp_all only [neg_mul, one_mul, mul_neg, mul_one, neg_neg]
        · simp [d, unitaryDiagonal, scalarDiagonal, diagonal, huv]
      have he := congrArg (fun y : HermMat ℝ n ↦ y.val i j) (hx g hmem hfix)
      change (g x).val i j = x.val i j at he
      simp [hact, Ne.symm hki, Ne.symm hkj, Ne.symm hij] at he
      simp [d, unitaryDiagonal, scalarDiagonal, diagonal, hij]
      linarith
  · intro π
    obtain ⟨g, hg, hπ⟩ := d.perm π
    obtain ⟨h, hh, he⟩ := correct_orientation (by omega) hg
    exact ⟨h, hh, fun z ↦ (he z).trans (hπ z)⟩
  · intro x
    obtain ⟨g, hg, z, rfl⟩ := d.spectral x
    obtain ⟨h, hh, he⟩ := correct_orientation (by omega) hg
    exact ⟨h, hh, z, (he z).symm⟩

end AlmostIdempotent.N2
