# Review of t3-theorem-linear — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (effort xhigh). Node file: `nodes/t3-theorem-linear.tex` (draft, prover Astra,
commit 6668d4a). Read: NORTHSTAR.md, CLAUDE.md, the dictionary entries for δ-isomorphism and the
factorization errors, the dag rows, `nodes/t3-theorem.tex` and its review (nit 6),
`nodes/t3-repair-sums.tex` and its review, `nodes/t3-repair-comm.tex` and its review,
`nodes/t3-product-free.tex` (statement), the statement of `nodes/t2-assembly.tex`, and step ⟨1⟩5 of
`nodes/t3-repair-matrix.tex` (the real lift).

Scope. The node is a **partial result** in the sense of NORTHSTAR. The linear rate is proved only when
the model J has the stated shape. N2 does not control that shape. The node states this as a hypothesis
on J and does not claim it for every Φ.

## Gaps
None. Each step is true and follows from the cited inputs. The constants are explicit and universal.
The five points in the brief all hold (details under Checked).

## Nits
1. **State the hypothesis directly.** "Let J be a model given by N2" reads as if N2 returned a
   canonical J. N2 (`t2-assembly`) is an existence statement, and its model need not be unique. Write
   instead: "Suppose there is a unital dictionary δ-isomorphism v: J → (R,•), δ ≤ 485R_Bη, where J is
   a finite supremum direct sum of …; N2 provides such a v for some J whenever η ≤ η_*." Step ⟨1⟩2 then
   becomes the remark that N2 supplies such a pair. Logically nothing changes. Also add the sentence
   that nit 6 of the t3-theorem review asked for: N2 does not control which blocks occur, so this is a
   result conditional on the shape of J.
2. **"Up to Jordan isomorphism".** Say that J only needs to be *isomorphic* to such a sum. If
   ψ: J' → J is an isometric Jordan isomorphism, then v∘ψ is again a unital δ-isomorphism. ψ is also
   an order isomorphism, because its cone is the set of squares. So the legs transport back with the
   same three errors. This adds something for free: H₂(ℂ) ≅ V₃ and H₂(ℍ) ≅ V₅ are spin factors. Complex
   and quaternionic blocks of rank 2 are therefore covered, even when N2 presents them as matrix
   algebras.
3. **Cite the statement of t3-repair-sums, not step ⟨1⟩9.** Step ⟨1⟩3 cites a proof step. The last
   sentence of the statement of `t3-repair-sums` already says what is needed: "For a sum of real
   matrix, spin and scalar blocks, one can bound all five errors by 11000000s in the same regime". The
   five errors include all three factorization errors. This is the same point as nit 3 of the
   t3-theorem review.
4. **Threshold.** Step ⟨1⟩1 copies η_* from t3-theorem, including η₁ and δ₁ from `t3-no-albert`.
   Nothing here needs Albert exclusion, because the hypothesis already excludes H₃(𝕆). The linear claim
   holds for η ≤ min{1/16, ε_*/485, 10⁻¹²/K}. Keeping the smaller η_* is harmless, but then name
   `t3-no-albert` in the header: step ⟨1⟩1 uses its two numbers, and the header lists only "t3-theorem
   (threshold)".
5. **Lamport form of the QED.** The main claim is finished inside ⟨1⟩3, and the "QED" step proves only
   the ℓ_∞ⁿ case. Make the ℓ_∞ⁿ case step ⟨1⟩4. Then let the QED say: "the first claim by ⟨1⟩3, the
   second by ⟨1⟩4".
6. **The QED hypothesis.** "Since η < 1/4" is the only hypothesis that the *statement* of
   `t3-repair-comm` needs, so the citation is correct. You could add that η+δ ≤ Kη ≤ 10⁻¹² < 1/32. That
   puts us in the non-trivial branch of its ⟨1⟩1, although the bound 84(η+δ) holds in both branches.
7. **The product constant depends on 3t.** With the linear legs, the inverse error is about
   3.32·10⁶ s. The product error is 3t ≈ 9.97·10⁶ s ≤ 1.1·10⁷ s. With the weaker 4t ≈ 1.33·10⁷ s it
   would *not* fit under 1.1·10⁷ s. The node is correct, because `t3-repair-sums` ⟨1⟩7⟨2⟩2 and the
   statement of `t3-product-free` both prove 3t. But the statement column of the `t3-product-free` dag
   row still reads "≤ 4t". Change it to 3t, so that nobody later "simplifies" the citation and breaks
   this constant.
8. **Stale header elsewhere (not this node).** The header of `t3-repair-sums` still calls
   `t3-repair-matrix` "under review". The linear decoder (⟨1⟩9⟨2⟩4) uses its real lift, which is ⟨1⟩5 of
   the now-accepted `nodes/t3-repair-matrix.tex`. Update that header. The dag row of this node could
   also list the same inputs as its header (n1-spectral, n1-jordan, t2-class-unit, t2-assembly).

## Checked
- **(1) The hypothesis is on J, not on all Φ.** The statement says "Suppose J is a finite supremum
  direct sum of scalars, spin factors and real matrix algebras H_r(ℝ)". No step claims that N2 produces
  such a J. The dag row says the same. Nothing is weakened relative to the dag row.
  - The general N3 rate stays √η (t3-theorem). The linear rate for complex and quaternionic blocks
    of rank ≥ 3 is still open, as the remarks of `t3-repair-sums` say.
- **(2) The linear step of t3-repair-sums bounds all three errors, not just the encoder.**
  - Statement, last sentence: "all five errors by 11000000s", i.e. ‖Δ−v‖, ‖Υ−T‖ and the three
    factorization errors.
  - Proof, ⟨1⟩9⟨2⟩4. The unnormalized encoder costs (4·206000+680)s = 824680 s: the ⟨1⟩6 sandwich gives
    the factor 4, and polarization adds 680 s. Spin and scalar encoder blocks cost δ ≤ s (⟨1⟩3⟨2⟩1).
    The unnormalized decoder costs max{6300 s for real blocks of every rank, 2000 s for spin,
    1000 s for scalar} = 6300 s.
  - Normalization, ⟨1⟩6⟨2⟩2: ‖L−L'‖ ≤ 3b with b ≤ ‖L−v‖, a factor 4 at most. This needs
    b ≤ 824680 s ≤ 1/2, which holds for s ≤ 10⁻¹². It gives ‖Δ−v‖ ≤ 3298720 s and ‖Υ−T‖ ≤ 25200 s.
  - ⟨1⟩7. Inverse error ≤ 3298720 s + (1+δ)·25200 s ≈ 3323920 s. Ambient error ≤ that + ρ ≤ 3323921 s,
    using ρ ≤ s and vT = P, ‖P−Φ‖_sa ≤ ρ. Product error ≤ 3·inverse ≈ 9971760 s. All three are
    ≤ 1.1·10⁷ s (recomputed in python). This matches the t3-repair-sums review (≈3.32e6·s and ≈1.0e7·s).
  - The constants do not depend on rank, block dimension, number of blocks or dim H. The statement of
    t3-repair-sums says so, and the arithmetic above confirms it.
  - Inputs of the linear step are all accepted: the encoder is ⟨1⟩9⟨2⟩1–3 of t3-repair-sums; the real
    lift is t3-repair-matrix ⟨1⟩5 (accepted, commit 9685f2c); the spin decoder is t3-repair-sums ⟨1⟩5.
- **(3) δ = 485R_Bη and the thresholds (the same as t3-theorem).**
  - For η ≤ 1/16, n1-jordan gives an ordered 485η-JB-algebra (R,•). t2-class-unit ⟨1⟩1 forgets the
    cone with the same ε. Because ‖1‖ = 1 and L₁ = I_R, the exact-unit normalization of t2-assembly is
    the identity. Since 485η ≤ ε_*, t2-assembly gives a unital dictionary R_B·485η-isomorphism onto
    (R,•) in the original product and norm. This is the same chain as in the accepted t3-theorem
    ⟨1⟩2–⟨1⟩3.
  - ρ ≤ 4η on (0,1/16]: max ρ/η = 3.7128 on a 2·10⁵-point grid (ρ/η is increasing).
  - s = η+ρ+δ ≤ (1+4+485R_B)η = Kη ≤ 10⁻¹², so δ ≤ s < 1 and η < 1/4. These are exactly the hypotheses
    of t3-repair-sums.
  - Checked at 60 digits at η = 10⁻¹²/K for R_B ∈ {1, 4096·10⁷, 4096·10^300003}:
    s ≤ 10⁻¹², s ≤ Kη, δ < 1 and η+δ < 1/32 all hold.
  - Hence 11000000·s ≤ 11000000·(5+485R_B)·η = C'η. C' is universal because R_B is. The threshold η_*
    is universal and non-effective, as the statement says.
- **(4) The product error and t3-product-free.**
  - General case: the node does not call `t3-product-free`. The product bound comes from the statement
    of t3-repair-sums. Its ⟨1⟩7⟨2⟩2 re-proves the 3t Kadison–polarization bound for these legs; the
    spin blocks are handled by the Clifford realization. This is the same 3t as in the statement of
    `t3-product-free`. See nit 7.
  - ℓ_∞ⁿ case: t3-repair-comm uses `t3-product-free` with the loose 4t on t = 21s, which gives 84s.
    The sharp 3t would give 63s.
- **(5) The commutative constant via t3-repair-comm.**
  - Hypotheses of its statement: 0 ≤ η < 1/4, Φ positive unital η-idempotent, v: ℓ_∞ⁿ → (R,•) a
    δ-isomorphism. The dictionary definition includes v(e) = e, and N2's v is unital.
  - Its s is η+δ. The internal reduction s < 1/32 in its ⟨1⟩1 holds here (η+δ ≤ Kη ≤ 10⁻¹²). In any
    case, 84s covers both branches.
  - With δ = 485R_Bη this gives 84(η+δ) = 84(1+485R_B)η, uniformly in n and dim H.
  - The internal constants check out: 15+6+4 = 25 and 15+6 = 21 for the first two errors, and 4·21 = 84
    for the product.
  - ℓ_∞ⁿ is also a sum of scalar blocks. The first claim covers it with the worse constant, so the two
    claims agree.
- **Statement against dag.md and NORTHSTAR.** It matches the dag row word for word: the constants
  1.1e7(5+485R_B) and 84(1+485R_B), the block hypothesis, and the inputs t3-theorem, t3-repair-sums
  and t3-repair-comm.
  - The legs are positive and unital, Δ: J → B(H)_sa and Υ: B(H)_sa → J, with all three dictionary
    factorization errors, as NORTHSTAR N3 asks.
  - The node does not call N3 linear in general.
- **Lamport form.** The steps are numbered and each has a justification naming its inputs. The
  constants are tracked and dimension-free. On the QED placement, see nit 5.
