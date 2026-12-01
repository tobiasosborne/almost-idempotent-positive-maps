Verdict: SOUND

Auditor: `fable` (Claude Fable 5.2). Date: 2026-12-01. Assigned part: the two error-reset lemmas
(`t2-reset-bijective`, `t2-reset-linf`) and the factorization chain (`t3-signed-legs`, `t3-no-albert`,
`t3-product-free`, `t3-repair-sums`, `t3-theorem`), including the interfaces of `t3-theorem` with
`t2-assembly` and `n1-jordan`.

I read every assigned proof in full and re-derived each estimate and each constant by hand. I found no
wrong step, no hidden dependence on rank, spin dimension or number of blocks, and no interface mismatch.
The findings below are one citation error (already corrected in the repository while the audit ran) and
documentation nits. There is no FATAL, GAP or MISMATCH finding, so there are no per-finding paragraphs of
those classes.

This verdict covers only the assigned part. N2 and N3 also rest on `t2-uniformity`, `t2-links`,
`t2-blocks` and the N1 proofs, which I read at statement level only.

## Findings

| ID | Class | Node and step | Finding | How checked |
|---|---|---|---|---|
| F1 | CITATION | `t2-reset-bijective` ⟨1⟩3⟨2⟩3, reused in ⟨1⟩5⟨2⟩2 | The node cited "Philippe, Theorem 2.2" for unitary diagonalisation of quaternionic matrices. That paper has no Theorem 2.2 (the fact is an unnumbered remark in its §2.1). Commit `a63a114`, made during this audit, replaces it by Loring, arXiv:1107.0500, Cor. 2.6. The replacement is correct: it states that normal matrices in M_N(ℍ) are unitarily equivalent to a diagonal matrix in M_N(ℂ), and Hermitian ones to a real diagonal matrix, which is exactly what both steps need. The proof does not depend on the citation: the inline argument (restrict scalars to ℂ, take an eigenvector, split off its quaternionic line) is complete. One stale mention remains in `reviews/t3-theorem.md` line 28. | Read `refs/philippe-quaternionic/`, `refs/loring-1107.0500/` (Cor. 2.6, text lines 391–393), `refs/README.md`; re-derived the inline argument. |
| F2 | NIT | `t2-reset-bijective`, `t3-repair-sums` (process) | The accepting reviews examined `explore/reset-bijective.md` and `explore/repair-matrix-2.md`, written before the `.tex` nodes existed. The node files are later transcriptions that no reviewer had read. I read the `.tex` files line by line and every step checks, so the transcriptions are sound; the review files should say which artifact they cover. | `reviews/t2-reset-bijective.md` line 4, `reviews/t3-repair-sums.md` line 4; full reading of both `.tex` files. |
| F3 | NIT | `t3-theorem` statement and closing remark; `t2-assembly` statement | Both are still worded conditionally ("Assume the inputs of the N2 structure theorem", "still in review", "the cited B-reset draft ... conditionally"), while `dag.md` marks N2 and N3 proved. The mathematics is unaffected. The wording should be brought in line with the dag once the other auditors confirm the remaining N2 nodes. | Compared node text with `dag.md`. |
| F4 | NIT | `t3-theorem` ⟨1⟩4 | It quotes `‖ΥΔ−I‖ ≤ 55000√s` and `‖ΔΥ−Φ‖_sa ≤ 55000√s+ρ` from `t3-repair-sums`. These numbers appear only inside that node's proof (⟨1⟩7⟨2⟩1), not in its statement. They follow in one line from the stated bounds `‖Δ−v‖ ≤ 14000√s`, `‖Υ−T‖ ≤ 40000√s` with `Tv=I`, `vT=P`. Either add them to the statement of `t3-repair-sums` or derive them in ⟨1⟩4. | Re-derived: `ΥΔ−I = Υ(Δ−v)+(Υ−T)v`, `ΔΥ−Φ = Δ(Υ−T)+(Δ−v)T+(P−Φ)`. |
| F5 | NIT | `t3-theorem` statement and QED | The statement says `ω(η)=C√η` on `[0,η_*]`; the QED defines `C=2/√η_*` and then notes a sharper coefficient `200000√K` on the same interval. Both are true, but the statement uses one letter for two constants. | Read. |
| F6 | NIT | N3 as a whole (for the summary) | The constants are universal but very large. With `R_B = 4096·10^300003`, the N3 coefficient `200000√(5+485R_B)` is about `9·10^150009`, so the bound `C√η` is below the trivial bound 2 only for `η` below roughly `5·10^-300020`, and `η_*` is in addition non-effective. This meets the north star ("universal") and is not an error; the summary should state it plainly. | Arithmetic from the node statements. |
| F7 | NIT | `t3-repair-sums` ⟨1⟩5⟨2⟩1 | "`Tr D_±(I∓B) ≤ δ+2s`" is right only because `Tr D_± = 1 = f_±T(I)` exactly, so the `2s` error enters through `B` alone (a naive bound with `‖I∓B‖ ≤ 2` gives `4s`). One clause would make this visible. | Re-derived. |
| F8 | NIT | `t2-reset-bijective` ⟨1⟩8 | The explicit value `k=H³` depends on integer-matrix bookkeeping, which I checked (below). The existence of some finite `k` for the fixed 27-dimensional algebra needs only ⟨2⟩1 and finite dimension. The central simplicity of `H_3(𝕆)` over every scalar extension is argued by an inline sketch; it is standard and could be cited. | Recomputed `27²·28/2 = 10206`, `log₁₀(q!·200^(q−1)) ≈ 65000 < 10⁵`, `27³·54 = 1062882`. |
| F9 | NIT | `t2-reset-linf` ⟨1⟩1⟨2⟩5 | "At most 31 division steps": the quotient has degree at most `30−2m ≤ 28`, so at most 29. The bound `10^115` holds either way. | Recomputed. |
| F10 | NIT | `t3-repair-sums` ⟨1⟩2, ⟨1⟩9⟨2⟩4, header | The text points to `explore/repair-matrix.md` step numbers although the node re-proves the sandwich transfer and states the real lift inline. Point to `nodes/t3-repair-matrix.tex` or drop the pointers. | Read. |

## What I checked most carefully and found correct

**`t2-reset-bijective` (highest priority).**
- ⟨1⟩1–⟨1⟩2: the linearised identity `F_B`, `D ≤ 6b`, `F_{B+dT}=F_B`, the polarisation constant `13.5D`,
  and the derivation-defect identity `H_t(a,c,z;b₁)−H_t(b₁,c,z;a) = E_t(cz)−(E_tc)z−c(E_tz)`. Hand
  expansion, and numerically for a random commutative non-Jordan product (residual `1e-13`).
- ⟨1⟩3, bounded generation of the conjugation groups. `[L_a,L_b] = ¼ ad_[a,b]`. Real case: one commutator,
  cost `π/2`. Complex case: mean subtraction, greedy reordering, cyclic shift, weighted shift `V` with
  `[V,V*]=diag θ`, `i[V,V*]=2[A,C]`, cost `≤ 8π`. Quaternionic case: `[H(1),H(i)]=diag(−2i,2i)`,
  `[H(j),H(k)]=diag(−2i,−2i)`, two rounds, cost `≤ 2π`. All three costs are norms of block-diagonal or
  shift matrices and do not depend on `r`. Numerically the complex cost stayed below 9 for `r` up to 256.
- ⟨1⟩4, averaging. `Ve=0`, `‖V‖ ≤ 800b`, the `t`-coefficient of the derivation defect is `E·B+dV`,
  `gB−B = ∫g_s(E·B)ds`, and the Haar average lies in the closed convex set. Compactness is used only to
  close a set in a fixed space; no constant comes from it.
- ⟨1⟩5, invariant cochains. The coordinate identity `(F_C(s)y)_i = C_i(s,y)−C_i(q_i,sy)`, the centring
  that gives `‖C−dU‖ ≤ 4D` on the diagonal, the form `U=αI+β tr(·)e/r`, and the extension by invariance
  (`8D`). Independent hand check: among the normalised invariant symmetric bilinear maps built from the
  product and the trace, one direction is the coboundary `dŨ` and the other is `κ(x,y)e` with
  `κ(x,y)=tr(xy)−tr(x)tr(y)/r`. The latter has norm at most `r`, and for odd `r` the test vector of ⟨2⟩1
  (a balanced sign vector vanishing at `i`) gives `D ≥ (r−1)²/r`. So norm and `D` are comparable
  uniformly in `r`, as the step claims.
- ⟨1⟩6, spin: `B+dT=(0,V)`, `tr V(x,·)=0`, `dist(V(x,x),ℝx) ≤ D`, `(m+1)|c(x)| ≤ 4(m−1)D`, `‖V‖ ≤ 5D`.
- ⟨1⟩7, direct sums with any number of blocks. Every bound is per block and is combined through the
  maximum norm: `‖T₁‖ ≤ 4b`, the `9D` commutator estimate, `PB′(x,y) = U_i(xy)+PB(x,y)−(Px)(U_iy)`,
  `18D+27D=45D`, `D(β) ≤ 271D`. No sum over blocks is bounded by the triangle inequality. Numerically, on
  `ℓ_∞^n` for `n = 3, 5, 7, 9` with `B` near a random coboundary, the explicit `T₁` gave
  `‖B+dT₁‖/D ≤ 1.2` (claim: 45), with no visible growth in `n`. Here `D` was estimated from below by
  sampling, so the true ratio is no larger.
- ⟨1⟩8, Albert block. Schafer, *Standard algebras*, Theorem 4 with equation (52), is in `refs/` and says
  what is needed: finite-dimensional standard algebra, characteristic not 2, separable quotient by the
  radical gives a subalgebra complement. Commutative Jordan algebras are standard (his p. 203). The
  dual-number algebra `J+tJ` has radical `tJ`, and a section gives `Z=dT` with `Te=0`.
- ⟨1⟩9–⟨1⟩10, Newton iteration: `D(B) ≤ 32ε+8b²`, the normalisation `B₀`, the exact formula for the new
  error, `b′ ≤ 464Kε+112K²b²`, halving while `b_j > 1024Kε`, norms below `1.01`, final tolerance
  `4096Kε`, displacement `34Kδ`. Only axioms common to the ordered and norm-only classes are used, with an
  approximate unit allowed, which is what `t2-assembly` ⟨1⟩3 needs.

**`t2-reset-linf`.**
- ⟨1⟩1: the approximate operator identity (error `28η`), the recurrence for `T_j`, commutator bounds
  `100^(j+l)η`, the polynomial calculus (`10^67η`), the Hermite polynomials and the bound `|H_j|₁ ≤ 10^45`,
  the division bound `|G_ij|₁ ≤ 10^115`.
- ⟨1⟩2: the orbit decomposition with at most eight cells, `C_o(z) = 2Σz_ab_a−T(z)+O(r+2l²)`,
  `W_o ≈ (I+D)h` with `D` an approximate derivation, and the variance identity that turns "each `W_o` is
  multiplicative to `O(ρ)`, all within `22d` of the mean" into a defect `O(d²+η)` for the mean `f_+`. Every
  estimate involves at most eight cells; the number of coordinates never enters.
- ⟨1⟩3 and QED: exact-unit product with `η=100ε`, the adjoined coordinate in the non-unital case
  (defect `≤ 16δ`), norm distortion `2g+2ε`, and the halving iteration.
- Numerics: for `ℓ_∞^n → H_{2n}(ℝ)` with exact Jordan product and a random unital perturbation,
  `n = 2,…,7`, one step gave `d_+/d² ∈ [0.34, 0.76]` with no growth in `n`.

**`t3-signed-legs`, `t3-product-free`, `t3-no-albert`.**
- Signed legs: all identities and the remark's example.
- Product-free: `Σλ_i²F_i−b² = ΣU_{b−λ_i}F_i`, Kadison's inequality for positive unital maps between
  JB-algebras, `−2t ≤ Q ≤ t`, constant `3t`. HOS 3.2.4, 3.3.6, 3.3.10 say what is used.
- No Albert: the negation is taken correctly (`η_k→0` and error `1/k`). The only maps transferred from the
  ultraproduct are `Φ_k` (explicit, norm one) and `u_k` on the fixed 27-dimensional domain.
  Effros–Størmer Theorem 1.4(1) (OCR page 5) needs only a unital JC-algebra and a unital positive
  projection, with no normality, and applies to `B_sa`. HOS Cor. 2.8.5 is as cited. The reverse-direction
  constant `δ(1−δ)^-3` is right.

**`t3-repair-sums`.**
- ⟨1⟩2, sandwich transfer (1): `‖ΦG‖ ≤ 2s`, `N(h) ≤ 2(√(2s)+3ρ)`, `‖P(C∘h)‖ ≤ 13s`, total
  `8ρ+312s+15δ ≤ 340s`. The node proves this itself; it does not rely on `t3-repair-matrix`.
- ⟨1⟩3, encoders: `v_i(x) ≥ −(δ/2)‖x‖`, real-linearity through second moments of `z`, `AqA=zz*`,
  `E_O OqO* = α1`, `‖D_i−v_i‖ ≤ 684s/α+6α`.
- ⟨1⟩4, large-rank decoder: right `𝔽`-linearity from invariance under the unit group (including `Q₈`),
  `‖W_ev(y)−p_ey_ip_e‖ ≤ 344s‖y‖` for `y` in all of `J`, anchor average within `3/r`.
- ⟨1⟩5, small-rank and spin decoder: the commutator bound (4) via the block row, the absolute-value
  Lipschitz bound and Powers–Størmer; estimate (5); positivity and `‖Wv−π_i‖ ≤ 302ks`.
- ⟨1⟩6, assembly over blocks: `ΣΦ(E_i²) ≤ 4` by random signs and the polarised transfer; the decoder is
  combined by the maximum norm. No dependence on the number of blocks. Normalisation costs `3b`.
- ⟨1⟩7: `55000√s`, product error `3t`.
- ⟨1⟩8, lower bound for the two recipes (not used by the theorem): the entry formula and
  `1/(r−1)−5h ≥ 1/(2r)` for `r ≥ 12`.
- ⟨1⟩9, linear rate over ℝ: `‖A_q‖ ≤ 2` for every `q`, degree at most 5 in `t`, derivative coefficients
  `5·C(5,j)/j` summing to `73.9 < 75`, and `F′(0)` equal to the sum of singleton brackets. Independent
  hand check on the family of ⟨1⟩8 over ℝ: the singleton sum equals
  `(1+δ/2)·[(1/r)Σ_j d_ij d_lj]∘x` plus a diagonal term of size `δ/2`, at distance `O(h)=O(s)` from `v`,
  while the rectangular recipe is at distance `≥ 1/(2r) ≈ √s/6`.

**`t3-theorem` and its interfaces.**
- N1: `n1-jordan` gives an ordered `485η`-JB-algebra for `η ≤ 1/16`; `t2-class-unit` ⟨1⟩1 puts it in the
  norm-only class with the same `ε`. The unit is exact and of norm one, so the working normalisation in
  `t2-assembly` changes nothing.
- N2: `t2-assembly` returns a dictionary `R_Bε`-isomorphism (unital, bijective, in the original product and
  norm) from a supremum direct sum of scalar, spin, matrix and Albert blocks. That is the hypothesis of
  `t3-repair-sums` once `t3-no-albert` removes Albert blocks; `η_*` enforces `η ≤ η₁`, `δ ≤ δ₁`,
  `ε ≤ ε_*` and `s ≤ Kη ≤ 10⁻¹²`.
- Resets as inputs of `t2-assembly`: the proved forms match what it assumes. C-reset has radius `10^-320`
  and coefficient `10^311`, covers non-unital maps and keeps unitality. B-reset has radius `10⁻⁴/K²` and
  coefficient `4096K`, takes a unital bijection onto the whole target (a norm-only algebra, approximate
  unit allowed) from any direct sum. Its output depends only on the target's defect, which is why the
  corner defect `Dh` and not the merge error `τ` appears after each reset.
- No circularity: the resets depend on no other node; the `t3` nodes depend only on N1, N2 and each other
  in the order listed.

## What I did not check

- The proofs of `t2-uniformity`, `t2-links`, `t2-blocks`, `t2-class-unit`, `t2-idempotent`, `t2-peirce`,
  `t2-rank2`, `t2-bounded-dim`, and of the `n1-*` nodes. In particular, that every corner `B_S` is a
  norm-only algebra of defect at most `Dh` with exact unit, and that the merged maps in `t2-assembly` ⟨1⟩2
  are unital bijections within radius `τ`, are taken from those nodes' statements.
- The matrix-block step of B-reset (⟨1⟩4–⟨1⟩5) end to end numerically with operator norms. It was checked
  by hand, plus the invariant-family computation above.
- The off-path nodes `t3-repair-comm`, `t3-repair-spin-enc`, `t3-repair-matrix`, `t3-bounded-dim`,
  `t3-theorem-linear`.

## What I ran

Scripts are in `audit/scratch-fable/`.
- `breset_identities.py`: (a) the ⟨1⟩2 identity for a random commutative product; (b) the complex
  weighted-shift construction for `r = 4, 16, 64, 256` and the two quaternionic commutators; (c) the
  explicit direct-sum correction `T₁` on `ℓ_∞^n`, `n = 3, 5, 7, 9`, with bilinear norms computed exactly
  over sign vectors and `D` estimated from below by sampling.
- `creset_onestep.py`: one averaging step of C-reset for `ℓ_∞^n → H_{2n}(ℝ)`, `n = 2,…,7`, with the
  product defect computed exactly over all pairs of sign vectors.
