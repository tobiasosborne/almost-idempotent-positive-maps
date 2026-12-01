# Review of n1-jordan — round 1
Verdict: ACCEPT

Scope: n1-jordan is reviewed *given* the interface from n1-holes (78η, 140η) and the statement of
n1-spectral, as briefed. Both are still `draft`. The bound 485η, and hence "N1 with linear rate", is
proved only once n1-spectral and n1-holes are themselves accepted with the constants used here. The
summary must not call N1 proved before then.

## Gaps
None.

## Nits
1. **Interface remark: domain of `h_{r,s}`.** The remark defines `h_{r,s}=(I−P)(r∘s)` "for
   contractions r,s", but step ⟨1⟩3 uses `h_{p,b}` with `‖p‖≤1+δ`. Define `h_{r,s}` for all
   `r,s∈R` (it is bilinear and symmetric) and state the scaled form of the two bounds
   (`‖P(b∘h_{r,s})‖≤C₁η‖b‖‖r‖‖s‖`, `‖P(u∘(b∘h_{r,s}))‖≤C₂η‖u‖‖b‖‖r‖‖s‖`). n1-holes already states
   this scaling ("multiply each bound by the product of the norms of its factors"). Step ⟨1⟩4's
   phrase "multilinearity of the first interface bound" then points at something explicit.
2. **⟨2⟩1 cites an internal step of n1-spectral.** `P(r²)≥r²−3δ1` is step ⟨1⟩5 of n1-spectral,
   not part of its Statement, which lists only `a•a≥−4η‖a‖²1`. The same holds for `‖P‖_sa≤1+δ`,
   used in ⟨1⟩2. Either promote both to n1-spectral's Statement or cite "n1-spectral, step ⟨1⟩5".
   The node's one-line justification (Kadison plus `‖Φr−r‖≤δ`) is correct in itself.
3. **⟨2⟩1, upper bound.** "The upper bound follows from 0≤Φ(r²)≤1 and ‖P(r²)−Φ(r²)‖≤δ" also uses
   `−r²≤0`, i.e. `q≤P(r²)`. Say so.
4. **Lamport structure of ⟨1⟩1.** The claim of ⟨2⟩2 is the trivial scalar inequality
   `(t+3δ)(1+δ−t)≥0`, while its real content (`ω(q²)≤5δ`) sits in the proof. Step ⟨1⟩1 has no
   closing line saying that `h_{r,r}²=q²`, so `ω(h_{r,r}²)=ω(q²)`. Restate ⟨2⟩2 as
   "`ω(q²)≤4δ(1+δ)≤5δ`" and add a one-line ⟨2⟩QED.
5. **⟨1⟩4 wording.** "The three terms with a single multiplication by a range element" is
   ambiguous, since every term multiplies range elements. Name them: `P(a∘h_{p,b})`,
   `P(p∘h_{a,b})`, `P(v∘h_{a,a})`. Each costs `C₁η` times the norm of the non-contraction factor
   (`p` or `v`, each `≤5/4`), giving `(2‖p‖+‖v‖)C₁η≤(15/4)C₁η`.
6. **Bookkeeping, not this node.** n1-holes proves a third bound, `‖P(h∘k)‖≤165η`, that n1-jordan
   does not use; it bounds that term itself by 52η (⟨1⟩2). This is harmless and makes the proof
   more robust: if ⟨1⟩2 failed, the 165η bound would still give
   `292.5+140+165=597.5η`. The plan's line for ⟨1⟩2⟨2⟩4 ("every residual is controlled by
   ⟨2⟩3") is slightly out of date in this respect. The orchestrator may want to note that the
   third n1-holes bound is redundant for N1.

## Checked
- **Interface against n1-holes.** The n1-holes Statement has the same hypotheses
  (`0≤η≤1/16`, `r,s,b,u∈R` contractions) and the same hole (`h=r∘s−P(r∘s)`), and states
  `‖P(b∘h)‖≤78η` and `‖P(u∘(b∘h))‖≤140η`. These are exactly the C₁ and C₂ consumed here, with the
  multilinear scaling clause. The third bound (165η) is not consumed, as the remark says.
- **Expansion of L.** `L=P(P(p∘b)∘a)`. Substituting `P(p∘b)=p∘b−h_{p,b}` and then
  `p=a²−h_{a,a}` gives
  `L=P((a²∘b)∘a)−P((h_{a,a}∘b)∘a)−P(h_{p,b}∘a)`. ✓
- **Expansion of D.** `D=P(p∘v)`. Since `a²=p+h_{a,a}` and `a∘b=v+h_{a,b}`,
  `a²∘(b∘a)=p∘v+p∘h_{a,b}+h_{a,a}∘v+h_{a,a}∘h_{a,b}`, which gives the stated four-term formula. ✓
- **Leading terms.** `(a²∘b)∘a=(a²ba+ba³+a³b+aba²)/4=a²∘(b∘a)`, checked by hand. ✓
  The five-term residual identity
  `L−D=−P(a∘(b∘h_{a,a}))−P(a∘h_{p,b})+P(p∘h_{a,b})+P(v∘h_{a,a})+P(h_{a,a}∘h_{a,b})`
  was also checked numerically: residual ≤ 5.4e-16 on all test maps.
- **The nested term.** `(h_{a,a}∘b)∘a=a∘(b∘h_{a,a})` (commutativity), which is the second interface
  bound with `u=a`, `r=s=a`: cost C₂η. ✓
- **`p,v∈R` with `‖p‖,‖v‖≤1+δ≤5/4`.** This uses `‖P‖_sa≤1+δ`, `‖a²‖,‖a∘b‖≤1`, and `δ≤4η≤1/4`. ✓
- **⟨2⟩1.** `q=P(r²)−r²` has spectrum in `[−3δ,1+δ]`. The lower end is from Kadison:
  `Φ(r²)≥(Φr)²≥r²−2δ` and `P(r²)≥Φ(r²)−δ`. The upper end is from `q≤P(r²)≤Φ(r²)+δ≤1+δ`. Then
  `Pq=P²(r²)−P(r²)=0`, so `|ω(q)|=|ρ((Φ−P)q)|≤δ(1+δ)`. ✓
- **⟨2⟩2.** `(t+3δ)(1+δ−t)=−t²+(1−2δ)t+3δ(1+δ)`. Functional calculus and positivity of the state
  `ω=ρΦ` give
  `ω(q²)≤(1−2δ)δ(1+δ)+3δ(1+δ)=δ(1+δ)(4−2δ)≤4δ(1+δ)≤5δ`, using `δ≤1/4`. ✓
- **⟨1⟩2.** `(x,y)↦ω(x∘y)` is a positive semidefinite symmetric form on `B(H)_sa`. Polarization:
  `h_{r₊,r₊}−h_{r₋,r₋}=¼[h(a+b,a+b)−h(a−b,a−b)]=h_{a,b}`, with `r_±=(a±b)/2` range contractions.
  This gives `ω(h_{a,b}²)^{1/2}≤2√(5δ)` and `|ω(h_{a,a}∘h_{a,b})|≤√(5δ)·2√(5δ)=10δ`. Taking the
  supremum over states gives `‖Φ(·)‖≤10δ`. Replacing Φ by P costs
  `δ‖h_{a,a}‖‖h_{a,b}‖≤δ(1+δ)(2+δ)≤(45/16)δ≤3δ`. The total is `13δ≤52η`. ✓
- **The constant.** `(15/4)·78+140+52=292.5+140+52=484.5≤485`. ✓
- **Homogeneity.** `L−D` has degree 3 in `a` and degree 1 in `b`, so normalizing gives the factor
  `‖a‖³‖b‖`; the case `a=0` or `b=0` is trivial. ✓
- **QED against the dictionary.** The ordered ε-JB-algebra definition (unchanged in dictionary
  version 1) is checked axiom by axiom:
  - order-unit space with the operator norm, bilinear commutative product and exact unit: from
    the n1-spectral Statement;
  - product bound `1+4η`, square norm `1−12η` and square positivity `−4η` (in the inherited
    cone, since `P(a²)+4η‖a‖²1∈R`): also from n1-spectral;
  - Jordan identity: from ⟨1⟩4, with the dictionary's form `(x²y)x−x²(yx)` matching `L−D`.

  So `ε=max(4,12,4,485)η=485η`, independent of `H`, `Φ` and `R`. The statement matches the
  dag.md row (an O(η) Jordan defect; with n1-spectral, N1 with ε≤Cη, here C=485), with no
  weakening.
- **Square-root fallback remark.** The arithmetic is correct, and since the Jordan coefficient
  is ≥52η≥12η it also dominates the other three axioms.
- **Compilation.** The node compiles cleanly with `nodes/macros.tex`; this was tested in a scratch
  directory.
- **Numerics.** The test script spectral-projects Φ via the binomial series and takes a real
  basis of `R`. The defect η is a lower estimate of `‖Φ²−Φ‖` (Russo–Dye: sup over unitaries,
  random sampling plus Nelder–Mead), and δ is estimated the same way over symmetries. Using a
  lower estimate of η makes the ratio checks conservative. Test maps:
  1. the n1-sharp M₄ family at η=0.01 and 0.05;
  2. `(1−t)·sym + t·Ψ` on M₃ and M₄, where `sym(X)=(X+Xᵀ)/2` and Ψ is a random
     transpose-twisted Kraus map (positive, not CP);
  3. the trace expectation onto the spin factor V₅ ⊂ M₄, mixed with such a Ψ, at t=0.01, 0.03
     and 0.05.

  Largest observed ratios, with each claim in brackets:

  | Quantity | Random range elements | Adversarial optimization |
  |---|---|---|
  | Jordan defect / η [485] | 0.41 | 0.526 on the sharp family, which is n1-sharp's `L+L²` |
  | `‖P(h_{a,a}∘h_{a,b})‖ / η` [52] | 0.46 | 0.53 |
  | `sup_ρ ω(h_{r,r}²) / δ` [5] | 0.50 | — |
  | n1-holes bounds / η [78, 140, 165] | ≤ 0.51, 0.32, 0.24 | — |

  The spin examples gave ratios ≤ 0.06, so no bound is close to tight. The constant 485 is
  loose (the true value is plausibly ≈ 1/2) but is honest and dimension-free.
