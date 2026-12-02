/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Algebra.Bilinear
public import Mathlib.Algebra.Star.Free
public import Mathlib.Basic.Real.Basic

/-!
# Jordan monomials and their associative expansions

## Implementation notes

A monomial is a binary product tree with variable leaves. A polynomial is a list of weighted
trees so that the coefficient mass can be read before collecting coefficients. Evaluation takes
the product explicitly, which also allows evaluation on a carrier with a perturbed product.
Only the multiplication rule for polynomial evaluation requires bilinearity.
-/

@[expose] public section

namespace AlmostIdempotent

/-- A nonempty binary product tree on variables of type `ι`. -/
inductive JordanMonomial (ι : Type*)
  /-- A single variable. -/
  | var (i : ι)
  /-- The product of two monomials. -/
  | mul (left right : JordanMonomial ι)

namespace JordanMonomial

variable {ι A B : Type*}

/-- The degree of a monomial is its number of variable leaves. -/
def degree : JordanMonomial ι → ℕ
  | .var _ => 1
  | .mul l r => l.degree + r.degree

/-- Evaluate a monomial by substituting the tuple `v` and using the product `m`. -/
def eval (m : A → A → A) (v : ι → A) : JordanMonomial ι → A
  | .var i => v i
  | .mul l r => m (l.eval m v) (r.eval m v)

/-- A product-preserving function commutes with monomial evaluation. -/
theorem map_eval (m : A → A → A) (n : B → B → B) (v : ι → A) (f : A → B)
    (hf : ∀ a b, f (m a b) = n (f a) (f b)) (t : JordanMonomial ι) :
    f (t.eval m v) = t.eval n (f ∘ v) := by
  induction t with
  | var i => rfl
  | mul l r hl hr => rw [eval, eval, hf, hl, hr]

end JordanMonomial

/-- A finite real linear combination of nonempty product trees, with multiplicities retained. -/
@[ext]
structure JordanPolynomial (ι : Type*) where
  /-- The weighted trees, in order and with multiplicities retained. -/
  terms : List (ℝ × JordanMonomial ι)

namespace JordanPolynomial

variable {ι : Type*}

/-- The polynomial consisting of one variable with coefficient one. -/
def var (i : ι) : JordanPolynomial ι := ⟨[(1, .var i)]⟩

/-- Concatenation of term lists represents addition. -/
instance : Add (JordanPolynomial ι) where
  add p q := ⟨p.terms ++ q.terms⟩

/-- Scalar multiplication rescales each term in place. -/
instance : SMul ℝ (JordanPolynomial ι) where
  smul c p := ⟨p.terms.map fun (a, t) => (c * a, t)⟩

/-- Distribute the product across the two term lists and join each pair of trees. -/
instance : Mul (JordanPolynomial ι) where
  mul p q := ⟨p.terms.flatMap fun (a, t) => q.terms.map fun (b, u) => (a * b, .mul t u)⟩

/-- A polynomial is homogeneous of degree `k` if each of its trees has `k` leaves. -/
def IsHomogeneous (p : JordanPolynomial ι) (k : ℕ) : Prop :=
  ∀ c ∈ p.terms, c.2.degree = k

/-- Sum of absolute coefficients before collecting like terms. -/
def coeffMass (p : JordanPolynomial ι) : ℝ :=
  (p.terms.map fun c => |c.1|).sum

/-- A variable has degree one. -/
@[simp]
theorem isHomogeneous_var (i : ι) : (var i).IsHomogeneous 1 := by
  simp [IsHomogeneous, var, JordanMonomial.degree]

/-- Adding two homogeneous term lists of the same degree preserves that degree. -/
theorem IsHomogeneous.add {p q : JordanPolynomial ι} {k : ℕ}
    (hp : p.IsHomogeneous k) (hq : q.IsHomogeneous k) : (p + q).IsHomogeneous k := by
  intro t ht
  exact (List.mem_append.mp ht).elim (hp t) (hq t)

/-- Scaling the coefficients preserves homogeneity. -/
theorem IsHomogeneous.smul {p : JordanPolynomial ι} {k : ℕ} (hp : p.IsHomogeneous k) (c : ℝ) :
    (c • p).IsHomogeneous k := by
  intro t ht
  obtain ⟨u, hu, rfl⟩ := List.mem_map.mp ht
  exact hp u hu

/-- The degrees of homogeneous polynomials add under multiplication. -/
theorem IsHomogeneous.mul {p q : JordanPolynomial ι} {j k : ℕ}
    (hp : p.IsHomogeneous j) (hq : q.IsHomogeneous k) : (p * q).IsHomogeneous (j + k) := by
  intro t ht
  obtain ⟨a, ha, ht⟩ := List.mem_flatMap.mp ht
  obtain ⟨b, hb, rfl⟩ := List.mem_map.mp ht
  exact congrArg₂ (· + ·) (hp a ha) (hq b hb)

/-- A single variable has coefficient mass one. -/
@[simp]
theorem coeffMass_var (i : ι) : (var i).coeffMass = 1 := by
  simp [coeffMass, var]

/-- Without collecting terms, concatenation adds coefficient masses. -/
@[simp]
theorem coeffMass_add (p q : JordanPolynomial ι) :
    (p + q).coeffMass = p.coeffMass + q.coeffMass := by
  change ((p.terms ++ q.terms).map _).sum = _
  rw [List.map_append, List.sum_append]
  rfl

/-- The coefficient mass scales by the absolute value of the scalar. -/
@[simp]
theorem coeffMass_smul (c : ℝ) (p : JordanPolynomial ι) :
    (c • p).coeffMass = |c| * p.coeffMass := by
  obtain ⟨p⟩ := p
  induction p with
  | nil => exact (mul_zero |c|).symm
  | cons t p ih =>
    change |c * t.1| + (c • (⟨p⟩ : JordanPolynomial ι)).coeffMass =
      |c| * (|t.1| + coeffMass ⟨p⟩)
    rw [abs_mul, ih, mul_add]

/-- The raw coefficient mass of a distributed product is the product of the masses. -/
@[simp]
theorem coeffMass_mul (p q : JordanPolynomial ι) :
    (p * q).coeffMass = p.coeffMass * q.coeffMass := by
  obtain ⟨p⟩ := p
  induction p with
  | nil => exact (zero_mul q.coeffMass).symm
  | cons t p ih =>
    let terms := q.terms.map fun (b, u) => (t.1 * b, JordanMonomial.mul t.2 u)
    change (⟨terms⟩ + (⟨p⟩ : JordanPolynomial ι) * q).coeffMass =
      (|t.1| + coeffMass ⟨p⟩) * q.coeffMass
    rw [coeffMass_add, ih, add_mul]
    congr 1
    rw [← coeffMass_smul]
    change (terms.map fun c => |c.1|).sum =
      ((q.terms.map fun c => (t.1 * c.1, c.2)).map fun c => |c.1|).sum
    simp only [terms, List.map_map, Function.comp_def]

section Evaluation

variable {A B : Type*} [AddCommGroup A] [Module ℝ A] [AddCommGroup B] [Module ℝ B]

/-- Evaluate the term list by summing the weighted evaluations of its trees. -/
def eval (m : A → A → A) (v : ι → A) (p : JordanPolynomial ι) : A :=
  (p.terms.map fun (c, t) => c • t.eval m v).sum

/-- A variable evaluates to the corresponding entry of the tuple. -/
@[simp]
theorem eval_var (m : A → A → A) (v : ι → A) (i : ι) : (var i).eval m v = v i := by
  simp [eval, var, JordanMonomial.eval]

/-- Evaluation is additive in the polynomial. -/
@[simp]
theorem eval_add (m : A → A → A) (v : ι → A) (p q : JordanPolynomial ι) :
    (p + q).eval m v = p.eval m v + q.eval m v := by
  change ((p.terms ++ q.terms).map _).sum = _
  rw [List.map_append, List.sum_append]
  rfl

/-- Evaluation is homogeneous in the coefficients. -/
@[simp]
theorem eval_smul (m : A → A → A) (v : ι → A) (c : ℝ) (p : JordanPolynomial ι) :
    (c • p).eval m v = c • p.eval m v := by
  obtain ⟨p⟩ := p
  induction p with
  | nil => exact (smul_zero c).symm
  | cons t p ih =>
    change (c * t.1) • t.2.eval m v + (c • (⟨p⟩ : JordanPolynomial ι)).eval m v =
      c • (t.1 • t.2.eval m v + eval m v ⟨p⟩)
    rw [mul_smul, ih, smul_add]

/-- Evaluation commutes with a real linear map that intertwines the two products. -/
theorem map_eval (m : A → A → A) (n : B → B → B) (v : ι → A) (f : A →ₗ[ℝ] B)
    (hf : ∀ a b, f (m a b) = n (f a) (f b)) (p : JordanPolynomial ι) :
    f (p.eval m v) = p.eval n (f ∘ v) := by
  obtain ⟨p⟩ := p
  induction p with
  | nil => exact map_zero f
  | cons t p ih =>
    change f (t.1 • t.2.eval m v + eval m v ⟨p⟩) =
      t.1 • t.2.eval n (f ∘ v) + eval n (f ∘ v) ⟨p⟩
    rw [map_add, map_smul, JordanMonomial.map_eval _ _ _ f hf, ih]

/-- Evaluation carries products of polynomials to the specified bilinear product. -/
@[simp]
theorem eval_mul (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (v : ι → A) (p q : JordanPolynomial ι) :
    (p * q).eval (fun a b => m a b) v = m (p.eval (fun a b => m a b) v)
      (q.eval (fun a b => m a b) v) := by
  let op : A → A → A := fun a b => m a b
  change (p * q).eval op v = op (p.eval op v) (q.eval op v)
  have term_mul (t : ℝ × JordanMonomial ι) (q : List (ℝ × JordanMonomial ι)) :
      eval op v ⟨q.map fun (b, u) => (t.1 * b, .mul t.2 u)⟩ =
        op (t.1 • t.2.eval op v) (eval op v ⟨q⟩) := by
    induction q with
    | nil => exact (map_zero (m (t.1 • t.2.eval op v))).symm
    | cons u q ih =>
      change (t.1 * u.1) • op (t.2.eval op v) (u.2.eval op v) +
          eval op v ⟨q.map fun (b, u) => (t.1 * b, .mul t.2 u)⟩ =
        op (t.1 • t.2.eval op v) (u.1 • u.2.eval op v + eval op v ⟨q⟩)
      rw [ih]
      simp only [op, map_add, map_smul, LinearMap.smul_apply, mul_smul,
        smul_comm t.1 u.1]
  obtain ⟨p⟩ := p
  induction p with
  | nil =>
    change (0 : A) = m 0 (q.eval op v)
    simp
  | cons t p ih =>
    let terms := q.terms.map fun (b, u) => (t.1 * b, JordanMonomial.mul t.2 u)
    change (⟨terms⟩ + (⟨p⟩ : JordanPolynomial ι) * q).eval op v =
      m (t.1 • t.2.eval op v + eval op v ⟨p⟩) (q.eval op v)
    rw [eval_add, term_mul, ih, map_add, LinearMap.add_apply]

end Evaluation

section Associative

variable {A B ι : Type*}

/-- Symmetrization of the product of a real algebra, given as an explicit bilinear map. -/
noncomputable def symmMul [NonUnitalNonAssocRing A] [Module ℝ A] [IsScalarTower ℝ A A]
    [SMulCommClass ℝ A A] : A →ₗ[ℝ] A →ₗ[ℝ] A :=
  (2⁻¹ : ℝ) • (LinearMap.mul ℝ A + (LinearMap.mul ℝ A).flip)

/-- The formula for symmetrized multiplication in the original carrier. -/
theorem symmMul_apply [NonUnitalNonAssocRing A] [Module ℝ A] [IsScalarTower ℝ A A]
    [SMulCommClass ℝ A A] (a b : A) : symmMul a b = (2⁻¹ : ℝ) • (a * b + b * a) := rfl

/-- Expand a Jordan polynomial in the free associative real algebra. -/
noncomputable def expand (p : JordanPolynomial ι) : FreeAlgebra ℝ ι :=
  p.eval (fun a b => symmMul a b) (FreeAlgebra.ι ℝ)

/-- Substitution in the free associative expansion is evaluation by the symmetrized product. -/
theorem lift_expand [Ring B] [Algebra ℝ B] (v : ι → B) (p : JordanPolynomial ι) :
    FreeAlgebra.lift ℝ v p.expand = p.eval (fun a b => symmMul a b) v := by
  let f := FreeAlgebra.lift ℝ v
  change f.toLinearMap (p.eval (fun a b => symmMul a b) (FreeAlgebra.ι ℝ)) = _
  rw [map_eval _ _ _ f.toLinearMap]
  · congr 1
    funext i
    exact FreeAlgebra.lift_ι_apply _ _
  · intro a b
    change f (symmMul a b) = symmMul (f a) (f b)
    simp [symmMul_apply]

end Associative
end JordanPolynomial
end AlmostIdempotent
