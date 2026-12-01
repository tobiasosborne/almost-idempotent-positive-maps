# Review of t2-reset-bijective — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (xhigh). Proof reviewed: `explore/reset-bijective.md` §§1–6 (the theorem);
§7 is commentary outside the node statement and was read but only lightly checked (see N7).

The subsequent [end-to-end audit](../audit/fable.md) checked the transcribed [TeX node](../nodes/t2-reset-bijective.tex) line by line.

## Gaps
None. Every step of §§1–6 checks: the claim is true, the justification is enough, and the constants
are explicit and dimension-free. The items below are nits or scope notes. None of them changes the
statement.

## Nits
N1. **Schafer is not in `refs/`.** ⟨1⟩8 cites a URL. I fetched the PDF (msp.org, PJM 29 (1969) 203–223) and
   checked it. Theorem 4 (Wedderburn principal theorem for standard algebras), eq. (52) on pp. 215–216,
   says what ⟨1⟩8 says: for a finite-dimensional standard algebra in characteristic ≠ 2 with separable
   quotient by the radical, A = S + R with S a subalgebra and S ≅ A/R. P. 203, eqs. (1)–(3) and the
   sentence after them, says that commutative Jordan algebras are standard. On p. 204 the radical is
   the maximal nilpotent (= solvable = nil) ideal, which matches ⟨2⟩1. In the commutative-Jordan
   case Schafer's own proof appeals to the classical Albert–Penico theorem as known, so the citation
   is valid. Fix: put a copy in `refs/schafer-1969/` with a README row, per CLAUDE.md.

N2. **JB facts used without citation.** §5 ⟨2⟩2 uses that ‖x‖²e − x² ≥ 0 and that positive elements are
   squares: HOS 3.2.4 (spectral theorem) and 3.3.3 (positive ⇔ square). ⟨1⟩3 ⟨2⟩3 and ⟨1⟩5 ⟨2⟩2 use
   that quaternionic Hermitian matrices are diagonalised by Sp(r) with real eigenvalues. ⟨1⟩7 uses that
   the JB norm of a direct sum is the max over the blocks. Cite these (HOS, or a standard linear
   algebra reference for the quaternionic spectral theorem).

N3. The header says "plan ⟨1⟩4 ⟨2⟩4". The dag row and the plan place this at ⟨1⟩4 ⟨2⟩3 (the
   bijective shortcut).

N4. ⟨1⟩2: the identity E_tP_t(c,z) − P_t(E_tc,z) − P_t(c,E_tz) = H_t(a,c,z;b₁) − H_t(b₁,c,z;a) is
   asserted in one sentence. It is correct, and it holds identically in any commutative algebra over
   the dual numbers (checked numerically, error ~1e-12 on values ~1e3; the opposite sign fails). The
   .tex node should write out the expansion.

N5. ⟨1⟩5 ⟨2⟩2: "norm at most 4D on squares of contractions" should read "the quadratic form
   x ↦ (C − dŨ)(x,x) is bounded by 4D on contractions". That is what invariance plus diagonalisation
   gives, and what the polarization (8D) then uses.

N6. **Scope, which matters for the dag.** The theorem covers maps bijective onto the whole of A. It
   does not by itself give the plan's B-reset or S-reset in their stated form ("bijective onto a corner"
   / frame-full). If p = v(1_J) is only a δ-idempotent, the corner Q₁(p)A is a norm-only
   C(ε+δ)-algebra (plan ⟨2⟩2), so applying this theorem to the corner returns C(ε+δ), not Cε.
   §7 ⟨1⟩12's phrase "reset of a bijective map onto an already modeled corner is covered" needs that
   qualification. It is true when the corner is cut by an exact idempotent of A's product (e.g. via
   t2-idempotent) and v has first been moved into that corner, which is a separate argument not given
   here. So `t2-reset-matrix`, `t2-reset-spin` and `t2-reset-sums` remain open as stated. This node
   closes the "reset for bijective inclusions" half of the coarse shortcut (plan ⟨1⟩4 ⟨2⟩3, "shortcut
   worth testing"). It removes the rate problem; the coarse problem (t2-coarse) is untouched.

N7. §7 carries [PROVED] tags on items outside the node statement. ⟨2⟩1 duplicates t2-bounded-dim
   (accepted). ⟨2⟩2 is a conditional lifting remark. ⟨2⟩3 is an example; I checked its arithmetic:
   W(s) = s + I, error I + 2s, norm 3. When the .tex node is written, move §7 to remarks or to the
   t2-coarse exploration so that accepting this node does not read as accepting §7.

N8. When transcribed to `nodes/t2-reset-bijective.tex`, each step should name what it uses (Rule 3).
   Two examples: in ⟨1⟩10, "16Kb₀ ≤ 0.0032" uses b₀ ≤ 2δ and K ≥ 1; in ⟨1⟩9, 6b²+2b³ ≤ 8b² uses b ≤ 1.

N9. Not an error: in ⟨1⟩6 the bound is actually ‖T‖ ≤ 1.5b (|f(x)| ≤ m b|x|/(m+1), |Sx| ≤ b|x|/2), so
   K = 5 has slack. In ⟨1⟩3 the complex-case cost is ≤ 4·8π ≈ 100 and the quaternionic ≤ 4·2π, both
   within 200.

## Checked

**(1) The linear estimate, and why the bijective case escapes `explore/reset-linearise.md`.**
- ⟨1⟩1: the push-forward by I+tT gives B + dT exactly. F_{dT} = 0 because the pushed-forward exact
  product is Jordan over the dual numbers. D ≤ 6b (three commutators, 2b each).
- ⟨1⟩2: H_t is symmetric in (a,b₁,c), its diagonal is 3·[L_x, L_{x²}]z, and polarization (1/48 over
  8 signs, inputs of norm ≤ 3) gives 13.5D. The derivation-defect identity was verified numerically
  (N4).
- ⟨1⟩3: [L_a,L_b] = ¼ ad_{[a,b]} (checked by hand).
  - Real case: rotation planes plus paired −1 lines, cost π/2.
  - Complex case: greedy reordering, cyclic shift, weighted shift V with [V,V*] = diag(θ). Tested
    numerically for r ≤ 60, including adversarial angle lists. The reconstructed conjugation matches
    to 1e-14, and the cost never exceeded 9 (bound 8π).
  - Quaternionic case: diagonals of [H(1),H(i)] and [H(j),H(k)] verified numerically as (−2i, 2i) and
    (−2i, −2i).
- ⟨1⟩4:
  - Ve = 0, ‖V‖ ≤ 800b, and E·B + dV is exactly the t-coefficient bounded via ⟨1⟩2 (5400D).
  - Integrating s ↦ g_s B gives gB − B = −d∫g_sV + ∫g_sR, with the Te = 0 normalisation preserved.
  - The convex-compact-set argument avoids any measurable choice of generators.
  - D(C) ≤ D by equivariance of F.
- ⟨1⟩5:
  - Invariance under the diagonal sign matrices in G makes C(D_r, D_r) ⊂ D_r. For SO(r) this needs
    r ≥ 3; H₂(ℝ) goes to §3, while U(2) and Sp(2) contain diag(1,−1).
  - The coordinate-i identity F_C(s)y|_i = C_i(s,y) − C_i(q_i, sy) holds for y_i = 0, s a sign vector
    vanishing at i. Verified numerically (exact, error 0).
  - ‖C − dU‖ ≤ 4D on D_r follows by centring the inputs. U = αI + β tr(·)e/r by permutation
    equivariance, and the invariant extension has the same norm.
  - Totals: ‖T‖ ≤ 802b, ‖B+dT‖ ≤ 5408D, so K = 10⁴.
- ⟨1⟩6 (spin):
  - B + dT = (0, V) with tr V(x,·) = 0.
  - For unit x, F(x)y = [L_x, L_w]y, which gives dist(w, ℝx) ≤ D.
  - The orthonormal-pair expansion gives |2⟨V(x,y),y⟩ − c(x)| ≤ (2√2+1)D. Summing gives
    (m+1)|c| ≤ 3.83(m−1)D, so |V(x,x)| ≤ √17·D ≤ 5D, and the parallelogram law gives ‖V‖ ≤ 5D. The
    case m = 1 gives V = 0.

**Why the bijective case escapes the Θ(m) obstruction.** The obstruction in reset-linearise ⟨1⟩6–⟨1⟩7
lives in the module B(H⊗H)_sa, a Clifford module over S_{2k}. Under the spin action it contains every
exterior power Λʲℝᵐ. The detecting functional, the derivative of word identity (1), pairs with the
top component (products of 2k generators), and the right inverse there grows like m. In the bijective
setting the entire target product is pulled back to J, so every cochain takes values in J itself.
For S_m that is only Λ⁰ ⊕ Λ¹, where ⟨1⟩6 gives an explicit inverse with constant 5. For H_r(𝔽), the
module J is the adjoint module, and the conjugation group consists of exponentials of bounded-cost
inner derivations (⟨1⟩3). So there is no contradiction: the two results concern different modules.
The nonlinear obstruction (reset-linearise ⟨1⟩5) is likewise for non-bijective inclusions. Making it
bijective onto its image would give a target whose ε is about δ, outside this theorem's regime.

**(2) Where r, m or the number of blocks could enter.**
- ⟨1⟩3: the costs are norms of block-diagonal direct sums, independent of r. In the complex case
  ‖V‖² ≤ 2M = 4π for every r.
- ⟨1⟩5: none; the convex hull of sign vectors is used only qualitatively.
- ⟨1⟩6: the trace bound m/(m+1) ≤ 1 balances the (m−1)-term sum.
- ⟨1⟩7: everything goes through the max norm. The bounds ‖T₁‖ ≤ 4b, the 9D estimate (from
  F_B(p ± z), with ‖p ± z‖ ≤ 2 and [P, L_w] = 0 for central p), 18D + 27D = 45D, and ‖β_i‖ ≤ 52b are
  all per block, and ℓ_i has norm one. D(β_i) ≤ D(β) holds because F_β restricted to block-i inputs
  is F_{β_i}.
- §5 enters only through the fixed 27-dimensional table. Checks:
  - columns: 27²·28/2 = 10206 < 11000;
  - entries ≤ 4·6·3·2 = 144 ≤ 200, and integers because each term has two structure constants in ½ℤ;
  - log₁₀(q!·200^{q−1}) ≈ 64990 < 10⁵ at q = 11000;
  - 27³·54 = 1,062,882 ≤ 2·10⁶;
  - k = H³ and K = 45 + 271k < 10^{300003}.
- The separability argument handles isotropy over extension fields correctly: it pairs with a basis
  element whose Gram matrix is the identity, not with the element itself.
- Te = 0 is automatic from dT(e,e) = −Te.

**(3) The nonlinear iteration (§6).**
- The pulled-back defect is ≤ 2·ε·2³·2 = 32ε. The degree-2 and degree-3 terms total 6b² + 2b³, from
  three plus one commutators.
- Normalisation: ‖B(e,·)‖ ≤ 4ε, ‖B − B₀‖ ≤ 12ε, D(B₀) ≤ 104ε + 8b².
- The exact formula for the new error, (B + dT) + TB − (Tx)(Ty), was rederived. With factor 4 for the
  input substitutions this gives b' ≤ 464Kε + 112K²b².
- Recurrence: if b_j > 1024Kε then b_{j+1}/b_j ≤ 464/1024 + 112·2·10⁻⁴ = 0.4755.
- Norms stay ≤ (1+δ)e^{0.0032} ≈ 1.0033. Unitality is kept since Te = 0.
- QED: (1−ε)M² ≤ M + g and m ≤ (1+ε)m² + g give δ' ≤ 1.01ε + 1.01·1.01·1024Kε ≈ 1046Kε ≤ 4096Kε.
  Product error g ≤ 1.01·b. The final map is unital and bijective, so it is a δ'-isomorphism in the
  dictionary sense.
- Displacement ≤ 1.01·8K·2b₀ ≤ 34Kδ.
- Only the axioms common to the ordered and norm-only classes are used (product bound, square lower
  bound, Jordan defect, unit), so both target classes are covered.
- The 2026-12-01 dictionary addition ("exact unit; nonscalar") does not affect the node.

**Numerics** (scratch scripts, not in the repo). I implemented J = a sum of spin factors S_m and scalar
blocks, the spin T of ⟨1⟩6, the direct-sum correction of ⟨1⟩7 (T₁ from p_t, then β, then a blockwise
spin T₂), and the iteration W' = W(I+T)⁻¹ of §6. Norms were computed by alternating
extreme-point/dual maximisation with restarts. Setup: v = I + δΔ with Δe = 0, ‖Δ‖ = 1, δ = 1e-2.
- **ε = 0 (exact target).** I ran S₂, S₁₀, S₄₀, S₇₀, 3×S₃ + 4×ℝ, 8×S₅ + 10×ℝ, and 30×ℝ. In every case
  convergence was quadratic: b went about 2e-2 → 3e-5 → 1e-10 → 1e-15, with b_{j+1}/b_j² between
  0.1 and 0.3 above the precision floor. Displacement/δ_v was between 0.46 and 0.55, with no trend in
  m or in the number of blocks.
- **ε > 0.** The target product was perturbed by a normalised random tensor of norm ε = 1e-6 and 1e-8,
  for S₅, S₃₀, 4×S₃ + 5×ℝ, and 10×S₄. The residual levelled off at b ≈ (0.74–0.96)ε, well within
  1024Kε.

This confirms that the spin and direct-sum corrections are right, and that the constants show no
growth in m or in the number of blocks.

**Not tested numerically:** the matrix-block Haar averaging (§2) end to end. It was checked by hand
only, step by step as above. The Albert block (§5) was checked by hand plus the arithmetic above.

## Note (orchestrator, after promotion)
This review was written against the explore/ draft. The promoted node file (nodes/t2-reset-bijective.tex) was read in full by the end-to-end audit (audit/fable.md, verdict SOUND); no second review round is needed.
