/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
public import AlmostIdempotent.Jordan.Polynomial.Words
public import Mathlib.Tactic.Module
public import Mathlib.Tactic.NoncommRing
public import Mathlib.Tactic.NormNum

/-!
# Glennie's degree-eight identity

## Implementation notes

The ordinary Jordan product is normalized by one half. The triple in McCrimmon's
definition is twice the polarization convention that gives `{x,y,x} = Uₓ y`.
We expand the definition as a list of weighted binary trees for the perturbation
estimate in `t3-albert-effective`.
-/

@[expose] public section

namespace AlmostIdempotent.JordanPolynomial

variable {ι : Type*}

/-- The polynomial operation `Uₚ q = 2 p (p q) − (p p) q`. -/
def quadratic (p q : JordanPolynomial ι) : JordanPolynomial ι :=
  (2 : ℝ) • (p * (p * q)) + (-1 : ℝ) • ((p * p) * q)

/-- The polynomial operation `{p,q,r} = 2(p(qr) + r(pq) − q(pr))`. -/
def triple (p q r : JordanPolynomial ι) : JordanPolynomial ι :=
  (2 : ℝ) • (p * (q * r) + r * (p * q) + (-1 : ℝ) • (q * (p * r)))

/-- The ordered polynomial whose antisymmetrization gives Glennie's identity. -/
def glennieH (x y z : JordanPolynomial ι) : JordanPolynomial ι :=
  triple (quadratic x (quadratic y z)) z ((2 : ℝ) • (x * y)) +
    (-1 : ℝ) • quadratic x (quadratic y (quadratic z ((2 : ℝ) • (x * y))))

/-- Glennie's `G₈`, with variables indexed by `0, 1, 2` in the order `x, y, z`. -/
def glennie : JordanPolynomial (Fin 3) :=
  glennieH (var 0) (var 1) (var 2) + (-1 : ℝ) • glennieH (var 1) (var 0) (var 2)

/-- The coefficient-mass bound used in the effective Albert exclusion. -/
def glennieMassBound : ℝ := 324

/-- Each tree in Glennie's expansion has eight leaves. -/
theorem glennie_isHomogeneous : glennie.IsHomogeneous 8 := by
  have hU {p q : JordanPolynomial (Fin 3)} {j k : ℕ}
      (hp : p.IsHomogeneous j) (hq : q.IsHomogeneous k) :
      (quadratic p q).IsHomogeneous (j + (j + k)) := by
    have right := ((hp.mul hp).mul hq).smul (-1)
    exact ((hp.mul (hp.mul hq)).smul 2).add (by simpa only [Nat.add_assoc] using right)
  have hT {p q r : JordanPolynomial (Fin 3)} {j k l : ℕ}
      (hp : p.IsHomogeneous j) (hq : q.IsHomogeneous k) (hr : r.IsHomogeneous l) :
      (triple p q r).IsHomogeneous (j + (k + l)) := by
    have middle := hr.mul (hp.mul hq)
    have right := (hq.mul (hp.mul hr)).smul (-1)
    have hdegree : l + (j + k) = j + (k + l) := by ac_rfl
    rw [hdegree] at middle
    rw [Nat.add_left_comm k j l] at right
    exact (((hp.mul (hq.mul hr)).add middle).add right).smul 2
  have hH (i j k : Fin 3) : (glennieH (var i) (var j) (var k)).IsHomogeneous 8 := by
    have hx := isHomogeneous_var i
    have hy := isHomogeneous_var j
    have hz := isHomogeneous_var k
    have hxy := (hx.mul hy).smul 2
    exact (hT (hU hx (hU hy hz)) hz hxy).add ((hU hx (hU hy (hU hz hxy))).smul (-1))
  exact (hH 0 1 2).add ((hH 1 0 2).smul (-1))

/-- Before collecting terms, Glennie's expansion has coefficient mass at most 324. -/
theorem glennie_coeffMass_le : glennie.coeffMass ≤ glennieMassBound := by
  norm_num [glennie, glennieH, quadratic, triple, glennieMassBound]

section Evaluation

variable {A : Type*} [AddCommGroup A] [Module ℝ A]

/-- Evaluating the quadratic operation gives its ordinary product formula. -/
theorem eval_quadratic (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (v : ι → A) (p q : JordanPolynomial ι) :
    (quadratic p q).eval (fun a b => m a b) v =
      let a := p.eval (fun a b => m a b) v
      let b := q.eval (fun a b => m a b) v
      (2 : ℝ) • m a (m a b) - m (m a a) b := by
  simp [quadratic, sub_eq_add_neg]

/-- Evaluating the triple operation gives its ordinary product formula. -/
theorem eval_triple (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (v : ι → A) (p q r : JordanPolynomial ι) :
    (triple p q r).eval (fun a b => m a b) v =
      let a := p.eval (fun a b => m a b) v
      let b := q.eval (fun a b => m a b) v
      let c := r.eval (fun a b => m a b) v
      (2 : ℝ) • (m a (m b c) + m c (m a b) - m b (m a c)) := by
  simp [triple, sub_eq_add_neg]

end Evaluation

/-- On a real Jordan algebra, polynomial evaluation of `Uₚ q` agrees with its quadratic
representation. -/
theorem eval_quadratic_eq_quadraticRep {A : Type*} [RealJordanAlgebra A]
    (v : ι → A) (p q : JordanPolynomial ι) :
    (quadratic p q).eval (· * ·) v =
      RealJordanAlgebra.quadraticRep (p.eval (· * ·) v) (q.eval (· * ·) v) := by
  rw [show (· * ·) = (fun a b : A => LinearMap.mul ℝ A a b) from rfl, eval_quadratic]
  simp [RealJordanAlgebra.quadraticRep, two_smul]

section Special

variable {A : Type*} [NonUnitalRing A] [Module ℝ A] [IsScalarTower ℝ A A]
  [SMulCommClass ℝ A A]

/-- Under associative symmetrization the quadratic operation evaluates to a sandwich. -/
theorem eval_quadratic_symmMul (v : ι → A) (p q : JordanPolynomial ι) :
    (quadratic p q).eval (fun a b => symmMul a b) v =
      let a := p.eval (fun a b => symmMul a b) v
      let b := q.eval (fun a b => symmMul a b) v
      a * b * a := by
  rw [eval_quadratic]
  dsimp only
  simp only [symmMul_apply, smul_add, smul_mul_assoc, mul_smul_comm, mul_add, add_mul, mul_assoc]
  module

/-- Under associative symmetrization the triple evaluates to the two opposite words. -/
theorem eval_triple_symmMul (v : ι → A) (p q r : JordanPolynomial ι) :
    (triple p q r).eval (fun a b => symmMul a b) v =
      let a := p.eval (fun a b => symmMul a b) v
      let b := q.eval (fun a b => symmMul a b) v
      let c := r.eval (fun a b => symmMul a b) v
      a * b * c + c * b * a := by
  rw [eval_triple]
  dsimp only
  simp only [symmMul_apply, smul_add, smul_mul_assoc, mul_smul_comm, mul_add, add_mul, mul_assoc]
  module

/-- Glennie's polynomial vanishes in the symmetrization of every real associative algebra. -/
theorem eval_glennie_symmMul (v : Fin 3 → A) :
    glennie.eval (fun a b => symmMul a b) v = 0 := by
  have eval_pair (i j : Fin 3) :
      ((2 : ℝ) • (var i * var j)).eval (fun a b => symmMul a b) v =
        v i * v j + v j * v i := by
    rw [eval_smul, eval_mul, eval_var, eval_var, symmMul_apply, smul_smul]
    norm_num
  simp only [glennie, glennieH, eval_add, eval_pair, eval_smul, eval_quadratic_symmMul,
    eval_triple_symmMul, eval_var, neg_one_smul]
  noncomm_ring

/-- Glennie's polynomial vanishes in any real algebra embedded into an associative
symmetrization by an injective product-preserving linear map. -/
theorem eval_glennie_eq_zero_of_injective {J : Type*} [AddCommGroup J] [Module ℝ J] [Mul J]
    (f : J →ₗ[ℝ] A) (hf : Function.Injective f)
    (hmul : ∀ a b, f (a * b) = symmMul (f a) (f b)) (v : Fin 3 → J) :
    glennie.eval (· * ·) v = 0 := by
  apply hf
  rw [map_zero, map_eval (· * ·) (fun a b => symmMul a b) v f hmul, eval_glennie_symmMul]

end Special
end AlmostIdempotent.JordanPolynomial
