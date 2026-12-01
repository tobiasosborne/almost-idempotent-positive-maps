# Closure review of the audit repairs (one-pass diff review)

Reviewer: Claude Opus 5.5. Date: 2026-12-01.
Diff: `git diff 62496ef 6364bd3 -- nodes/*.tex`, with `nodes/t2-reset-local-fails.tex` excluded as instructed.
HEAD moved to `f8022b0` during the review. That commit only adds `nodes/t2-albert-reset-structural.tex`,
one line in `nodes/main.tex` and one dag row. It touches none of the reviewed files, and that new node is
outside this review.
For items whose repair lies outside `nodes/` (review files, dag, summary), I also read the relevant
`reviews/`, `dag.md`, `dictionary.tex` and `summary/summary.tex`.
Line numbers below refer to HEAD.

## Item → status → hunk

### Audit A (`audit/fable.md`)

| Item | Status | Hunk |
|---|---|---|
| F1 Philippe citation | closed | The node fix was made before the base (`a63a114`). In this window the stale mention in `reviews/t3-theorem.md:28` was replaced by Loring Cor. 2.6. `grep Philippe nodes/` is empty. |
| F2 reviews name their artifact | closed | Outside `nodes/`: `reviews/t2-reset-bijective.md:7` and `reviews/t3-repair-sums.md:4–9` now say what was reviewed and point to the audit of the `.tex` transcription. |
| F3 conditional wording | closed | `t2-assembly` header L1–4 and statement L6–13; `t3-theorem` header L3, statement L6–21; the old "Status of the structure input" remark is replaced (L95–125). Grep for "conditional", "in review" and "draft" in both nodes is empty. |
| F4 55000√s not in the statement | closed | `t3-repair-sums` statement L20–24 now states both composition bounds (proved in ⟨1⟩7⟨2⟩1, L306–311, unchanged). `t3-theorem` ⟨1⟩4 L70–73 quotes them. |
| F5 one letter, two constants | closed | `t3-theorem` statement L9–20: ω = min{2√(η/η_*), 2} is explicit and the local coefficient is named C_loc. QED L89–92. |
| F6 size of the constants | closed, outside the window | Already stated in `summary/summary.tex:131–135` (commit `62675f5`, which precedes the base), and now also in the `t3-theorem` remark L96–99. |
| F7 Tr D_±(I∓B) | closed | `t3-repair-sums` ⟨1⟩5⟨2⟩1 L189–197. |
| F8 finite k; citation for simplicity | closed | `t2-reset-bijective` ⟨1⟩8 L283–287 (some finite k from substep 1 and finite dimension) and ⟨2⟩1 L306–307 (Garibaldi–Petersson–Racine Cor. 8.5). |
| F9 31 → 29 division steps | closed | `t2-reset-linf` ⟨2⟩5 L108–116. |
| F10 pointers into `explore/` | closed | `t3-repair-sums` header L1–2, ⟨1⟩2 L43–44, ⟨1⟩9⟨2⟩4 L444. `grep explore/` in the node is empty. |

### Audit B (`audit/muse.md`)

| Item | Status | Hunk |
|---|---|---|
| G-1 existence of a maximal diagonal | closed | `t2-uniformity` Stage 1 statement L59–63; new ⟨1⟩5 L180–187 (existence), ⟨1⟩6 L189ff (the old argument), QED L219–221. `t2-assembly` ⟨1⟩1 L25–29 now cites the existence clause. |
| X-1 reset constants | closed | `t2-assembly` header L1–4 (cites the accepted nodes, no draft), statement L6–13, ⟨1⟩1 L16–21 (R_C, t_C, K_max, R_B, t_B written once). |
| G-2 root constant with one component | closed | `t2-assembly` ⟨1⟩2⟨2⟩1 L63–67. |
| G-3 second-level Peirce projections | closed | `t2-blocks` ⟨2⟩2 L66–71. |
| G-4 bookkeeping of the failure type | closed | `t2-blocks` ⟨1⟩2 L108–123 (fixed failing data, two-cell partition, witnesses for each cell); ⟨2⟩1 L134–151 (rank one proved first, contradiction in the cut case, t used only in the map case); ⟨1⟩5 L266–267 and ⟨2⟩1 L273–274 (finite partitions by rank named). |
| C-1 Kadison and ‖Φ‖ = 1 | closed | `n1-spectral` ⟨1⟩1 L25–35 and ⟨1⟩2 L37–47 (new proofs, checked below). Header L1–2. `dictionary.tex:26,34` point to them. `n1-sharp` L126 cites ⟨1⟩2. |
| C-2 quaternionic spectral theorem | closed | `t2-blocks` header L5–6 and ⟨2⟩1 L141–142 cite Loring Cor. 2.6. This is the right source; the Philippe citation suggested by the audit does not exist (F1). |
| N-1 e ∈ V_+ | closed | `t2-class-unit` ⟨1⟩1 L22–24. |
| N-2 fundamental cycle; stale remark | closed | `t2-idempotent`: the "Proposed dictionary entry" remark is deleted (old L4–7); ⟨2⟩2 L54–57 now argues that the class is non-bounding. |
| N-3 factor ‖p²−p‖; forward reference | closed | `t2-uniformity` ⟨1⟩4 L155–162 (bound 3Rh_n). The forward reference is removed: (U2) statement L34–37 together with ⟨1⟩1⟨2⟩1 L84–86, and the (U4) lift moved from ⟨1⟩1⟨2⟩2 (now L90–92) to ⟨1⟩4⟨2⟩1 L173–178, after the range identification. |
| N-4 η range in n1-sharp; dag rows | closed | `n1-sharp` statement L9. The dag rows were fixed in the base commit `62496ef` itself; `grep "being restated" dag.md` is empty. |

## Changes that are not purely presentational, with verdicts

1. **`n1-spectral` ⟨1⟩1, Kadison's inequality (new proof).** A_i = Φ(p_i) ≥ 0 and ΣA_i = Φ(1) = 1, so V is an
   isometry. Then V\*DV = Σλ_iA_i = Φ(a) and V\*D²V = Φ(a²). The difference is
   ((1−VV\*)DV)\*((1−VV\*)DV) ≥ 0. **Correct.** Scope: positive unital maps B(H) → B(H) with H
   finite-dimensional. Every N1 use is of this kind (`n1-holes` ⟨2⟩1, `n1-weighted-kadison`, `n1-jordan` through
   `n1-spectral`; the remark in `n1-holes` uses a normalized map of the same kind). `t3-repair-sums` ⟨1⟩7⟨2⟩2
   proves its own version for JB-algebras. The proof works verbatim for B(H) → B(K).
2. **`n1-spectral` ⟨1⟩2, ‖Φ‖ = ‖Φ‖_sa = 1 (new proof).** Φ(u) = V\*diag(z_i)V is a compression of a unitary,
   and x = w s v\* is the average of the unitaries w(s ± i(1−s²)^{1/2})v\*. **Correct.** The proof is reused in
   ⟨1⟩4 (‖X‖_sa ≤ 3 with X = 2Φ−I), ⟨1⟩6, ⟨1⟩7 and in `n1-sharp` ⟨2⟩3. The renumbering
   ⟨1⟩1–⟨1⟩5 → ⟨1⟩3–⟨1⟩7 is consistent throughout the node. In ⟨1⟩7, b−a = (Φ−P)a because Pa = a. No other node
   cites `n1-spectral` by an old step number (grep).
3. **`t2-assembly` ⟨1⟩1, instantiation of the resets.** t_B = 10⁻⁴·(10^300003)⁻² = 10^−600010 ✓ and
   R_B = 4096·10^300003 ✓. The `t2-reset-bijective` statement (L13–15) allows K = 10^300003 for every
   finite-dimensional JB-algebra. A source from a lower tier is also covered, because δ ≤ t_B ≤ 10⁻⁴/K² and
   4096Kε ≤ R_Bε. R = max(R_C, R_B) = R_B and τ = t_B/2. **Correct.** The X-1 paragraph of `audit/muse.md` writes
   "R = max(R_C,R_B) = 10^311", which is an arithmetic slip in the audit. The node never evaluates R, so the slip
   is not inherited.
4. **`t2-assembly` ⟨2⟩1, one further B-reset with one component (new step).** The input is the Step 1
   bijection J_I → B_{[r]} = A. It is unital and onto the whole target, with error ≤ RDh < τ ≤ t_B/2; the bound
   RDh < τ is in the QED list. The target A has defect h. The output is 4096K_max·h = R_B h. **Correct.**
5. **`t2-uniformity` Stage 1: conditional existence becomes unconditional (statement strengthened).** The
   proof is the old two sentences, now citing the accepted C-reset. The input radius is τ ≤ t_C/2 < 10^−320,
   the output 10^311 h ≤ Rh, and unitality is preserved (`t2-reset-linf` statement L5–12, no ε-condition).
   **Correct.**
6. **`t2-uniformity` ⟨1⟩4, bound ‖l‖Rh_n replaced by 3Rh_n.** Since l(p) = 1, (T−L_p)x = −l(x)(p²−p). Then
   ‖l‖‖p²−p‖ ≤ 2d/(1−d) ≤ 8d/3 ≤ 3d for d ≤ 1/4. Only the limit → 0 is used. **Correct.**
7. **`t2-uniformity` (U2): the hypothesis now names the product** ("into the ultraproduct with the indicated
   products"), and ⟨1⟩1⟨2⟩1 gains one sentence. This restricts (U2) to the product that is actually tested.
   Each application (`t2-blocks`, `t2-assembly` ⟨1⟩2) proves a homomorphism into U_P A_𝒰, which (U3) identifies
   with ∏B_{S_n} under the componentwise corner product. So every application still meets the hypothesis.
   **Correct; no downstream break.**
8. **`t2-blocks` ⟨2⟩2, (U1)–(U3) re-applied to the corners (new argument).** The corners are norm-only, with
   defect Dh_n → 0 and exact units p_{S_n}. The proof of (U1) explicitly allows approximate units at the finite
   stages, so ‖p_S‖ ≠ 1 does no harm. The corner product is within Dh_n of the ambient product, so L^⋄_{u_n}
   induces L_{[u]} on U_{p+q}A_𝒰. **Correct.**
9. **`t2-blocks` G-4 restructuring.** The rank-one argument in ⟨2⟩1 never used t, which now enters only in
   the map case. **Correct; no estimate changed.**
10. **`t2-reset-bijective` ⟨1⟩8, existence of some finite k (new argument).** Split B = B₁ + B₂ with
    B₁ ∈ ker F and B₂ in a complement. Then ‖B₂‖ ≤ c₁D. By ⟨2⟩1, B₁ = dT₁ with T₁e = 0 and
    ‖T₁‖ ≤ c₂(1+6c₁)b. Put T = −T₁; then ‖B+dT‖ = ‖B₂‖ ≤ c₁D. Also dT is normalized when Te = 0.
    **Correct; not load-bearing** (the stated k = H³ still comes from substeps 2–4).
11. **`t2-reset-linf` ⟨2⟩5, 31 → 29 steps.** The quotient has degree ≤ 30−2m with m ≥ 1, and the number of
    steps is the degree plus one. The bound 10^115 is unchanged and gains slack. **Correct.**
12. **`t3-repair-sums` statement, composition bounds promoted (statement strengthened).** They are proved in
    ⟨1⟩7⟨2⟩1, and I recomputed them. The first is 14000√s + (1+δ)·40000√s ≤ 55000√s. The second is
    40000√s + 14000(1+2s)√s + ρ ≤ 55000√s + ρ, using ‖T‖ ≤ 1+2s from ⟨1⟩1. **Correct.** The header no longer
    lists `t3-repair-matrix`, which matches F10 and A's finding that the node re-proves what it needs.
13. **`t3-repair-sums` ⟨1⟩5⟨2⟩1 (F7).** No value changed. Check: B = v(y)/(1+δ), Tv = I and f_±(y) = ±1 give
    f_±T(I∓B) = 1−1/(1+δ). Since Tr D_± = f_±T(I) = 1, the comparison costs 2s‖B‖ ≤ 2s. **Correct.**
14. **`t3-theorem` statement.** ω = min{2√(η/η_*), 2} is the old modulus with C = 2/√η_*. The bound
    2/√η_* ≥ 2·10⁶√K ≥ C_loc follows from η_* ≤ 10⁻¹²/K. Dropping "Assume the inputs of N2" is justified,
    because every N2 input has dag status `accepted`. **Equivalent to the old statement.**
15. **`t3-theorem` remark: K = 10⁷ for the final reset (new reasoning, checked in full).**
    - (a) Step ⟨1⟩3 uses the general R_B and the test 485R_Bη ≤ δ₁. With these, `t3-no-albert` removes every
      H₃(𝕆) summand from the N2 source J. B-reset returns a map from the same source, so the input
      f: J → R of the final reset (`t2-assembly` ⟨1⟩3) has a source that is a finite sum of classical matrix,
      spin and scalar blocks. That is the K = 10⁷ tier of `t2-reset-bijective` (statement L14).
    - (b) Radius: f has error ≤ 2(R_B h + ε) < 10^−600010 ≤ 10⁻¹⁸ = 10⁻⁴/(10⁷)². It is unital and onto all
      of R. The target R is a norm-only 485η-algebra whose unit is exact and of norm one (`t3-theorem` ⟨1⟩2).
    - (c) Output: 4096·10⁷·485η = 485R_sp·η. The B-reset output depends only on the defect of the target.
    - (d) The remark rightly goes back to the input of the final reset. Resetting the general output v directly
      with K = 10⁷ would not be justified: its error 485R_Bη is only known to be ≤ 10⁻¹², which is outside
      the 10⁻¹⁸ radius.
    - (e) Steps ⟨1⟩4–⟨1⟩5 with the new map: s' ≤ (5+485R_sp)η ≤ Kη ≤ 10⁻¹², so the hypotheses of
      `t3-repair-sums` hold and the coefficient is 200000√(5+485R_sp).
    - (f) Arithmetic: C_loc ≈ 8.91·10^150009, 4/C_loc² ≈ 5.03·10^−300020, and the special coefficient is
      ≈ 8.91·10¹¹ ✓. η_* is still set by the general construction ✓.
    - (g) The "Indeed …" paragraph (L110–115) is redundant, because the statement of N2 already lists the
      summands and the decomposition into simple summands is unique. It is true as written: in `t2-blocks` ⟨1⟩2,
      `t2-links`(b) gives link dimension k ∈ {1, 2, 4} for components of size ≥ 4.
    - The remark depends only on `t2-reset-bijective` as currently stated, not on the new
      `t2-albert-reset-structural`. **Correct.** It is a remark and the statement does not use it.
16. **`t2-idempotent` ⟨2⟩2.** Ordering the vertices by coordinate index makes the cross-polytope boundary an
    ordered simplicial complex. Mod-two simplicial homology agrees with singular homology. Since there are no
    (n+1)-simplices, the nonzero cycle is not a boundary, and H_n(Sⁿ; ℤ/2) = ℤ/2 makes it the fundamental
    class. **Correct.**
17. **`t2-class-unit` ⟨1⟩1.** From e = e² ≥ −ε‖e‖²e we get (1+ε‖e‖²)e ∈ V_+, so e ∈ V_+. The exact unit is
    part of the ordered hypotheses (L30). **Correct.**
18. **`n1-sharp` statement.** The range 0 < η < 1/4 is now explicit for the spin family. It matches the proof's
    condition 2(1−c) = η < 1/4. **Correct.**

Citation spot-checks:
- Loring, `refs/loring-1107.0500/loring-1107.0500v2.txt:391–393`, Cor. 2.6: "Every Hermitian matrix in
  M_N(H) is unitarily equivalent to a diagonal matrix in M_N(R)." This matches both uses.
- Garibaldi–Petersson–Racine, `refs/garibaldi-petersson-racine/gpr-fms-2023-e18.txt:879`, Cor. 8.5: "If J is a
  Freudenthal R-algebra and R is a field, then J is simple." Albert algebras are Freudenthal algebras of rank 27
  (Def. 7.2, L725), and the class is stable under base change (Def. 7.1, L718). The citation therefore applies
  to H₃(𝕆)⊗F. The inline argument remains complete without it.

No estimate, constant or hypothesis moved beyond what its item required. The two statement strengthenings
(Stage 1 existence; the composition bounds in `t3-repair-sums`) promote material that was already proved. The
two hypothesis rewordings (`t2-uniformity` (U2); `t3-theorem`) are met by every use.

## Residual nits (not blocking, outside the items)

- `n1-sharp` L126–127: "step ⟨1⟩2 of `n1-spectral`" is immediately followed by "the graph/kernel decomposition
  of step ⟨1⟩2", which means the node's own step. Write "step ⟨1⟩2 above".
- `summary/summary.tex:135–136` still says "whether N3 can use it directly is being checked". The `t3-theorem`
  remark now answers this (coefficient ≈ 9·10¹¹ on [0, η_*]), so the summary should be updated.
- `dag.md:57` still lists `t3-repair-matrix` as a dependency of `t3-repair-sums`, while the node header no
  longer does.
- `t2-uniformity` ⟨1⟩4: the prose is followed by sub-step ⟨2⟩1 (the (U4) lift). Lamport form would put the
  range identification in its own ⟨2⟩ step. Cosmetic.
- GPR's "simple" refers to ideals of para-quadratic algebras. Over fields of characteristic 0 these coincide
  with the ordinary Jordan ideals. One clause in `t2-reset-bijective` ⟨2⟩1 would make that explicit.

ALL CLOSED
