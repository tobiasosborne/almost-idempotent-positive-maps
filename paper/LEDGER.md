# Truth ledger for the paper's own prose

One row for every factual sentence and every number in the prose written for `paper/paper.tex`
(the lemmas themselves are `\input` from `nodes/` and are covered by their reviews, not by this
ledger). Status is one of `machine-checked`, `proved on paper only`, `from the literature`,
`our reading` (a deduction of ours from a source, said as such in the text), `project record`
(a fact about this project, from its files).

Sources: `dag.md` (status of each lemma); `Main.lean` names are the theorems of
`lean/AlmostIdempotent/Main.lean`; `STATEMENTS` and `STATUS` are `lean/STATEMENTS.md` and
`lean/STATUS.md`; `D§…` an entry of `dictionary.tex`; node ids name `nodes/<id>.tex`. Literature,
read in `refs/`: `K` Kitaev arXiv:2405.02434v2 (`refs/kitaev-2405.02434/`, PDF text);
`ES` Effros–Størmer 1979 (`refs/effros-stormer-1979/ocr-pages/`); `T` Tian, Zenodo 22906336
(`refs/tian-zenodo-22906336/tian-2026.txt`); `LLR` Li–Lin–Ragone arXiv:2609.40214
(`refs/li-lin-ragone-2609.40214/`, PDF text); `RWW` Ranard–Walter–Witteveen arXiv:2603.08702v1
(`refs/ranard-walter-witteveen-2603.08702/`); `Rus` Russo arXiv:1206.0694v2
(`refs/russo-1206.0694/`); `DL` Deregowska–Lewandowska arXiv:2610.06141v1
(`refs/deregowska-2610.06141/`); `Kob` Kobos arXiv:2611.19902v1 (`refs/kobos-2611.19902/`); `HOS`
Hanche-Olsen–Størmer (`refs/hos/joa-m.md`); `Coh` Cohn 1954 (`refs/cohn-1954/`). The search
scope is from `scratch/novelty-A.md`, `-B.md`, `-C.md`.

Brought in step with the text at the commit that adds this file (2 December 2026).

## Title page and abstract

| sentence | source | status |
|---|---|---|
| Title page: authorship paragraph | `site/content/08-how-sure.md` `## Authorship`, verbatim | project record |
| Abstract: P within 4η on hermitian operators, rules up to 485η, for η ≤ 1/16 | `n1` | machine-checked |
| Abstract: "the order η cannot be improved" | `n1-sharp` (accepted) | proved on paper only |
| Abstract: second theorem, ε ≤ 10⁻¹¹⁰⁵, C = 4096·10⁷ | `n2` | machine-checked |
| Abstract: third theorem, η ≤ 10⁻¹¹⁰⁸, no exceptional summand, C′ ≈ 6·10⁸² | `n3`; C′ = 3·10⁶⁹(5 + 485·4096·10⁷) = 3·10⁶⁹·(1.98656·10¹³ + 5) ≈ 5.96·10⁸² (recomputed) | machine-checked |
| Abstract: one error ≥ η/8 for every factorisation | `n3_lower_bound_abstract` | machine-checked |
| Abstract: two families, distances 1/3 and 1/64, defect → 0 | `side_spin`, `side_simplex` (defect ≤ 2/n) | machine-checked |
| Abstract: the second is the simplex channel of Tian and of Li, Lin and Ragone | `s-simplex` step ⟨1⟩1 compared with T eqs. (9)–(11) and LLR (C.16)–(C.17): identical maps (checked by hand: u_i = √(n/m) p e_i, A(t) = (m/n)Σ t_i q_i, B(X)_i = u_i*Xu_i) | from the literature |
| Abstract: all except the optimality of the first rate and entanglement breaking are checked in Lean | STATEMENTS (Difference 8; "Not formalised: the optimality"), STATUS | project record |

## Contents page key

| sentence | source | status |
|---|---|---|
| Ring / disc / square meanings | `paper/route.tex` (from `dag.md`, Lean module docstrings, `Main.lean`) | project record |

## Results lead

| sentence | source | status |
|---|---|---|
| "The written proofs of all of these lemmas have been reviewed and accepted." | `dag.md`: every lemma in `paper/route.tex` is `accepted` | project record |
| "Each statement was also checked by the Lean kernel, except two points…" | STATUS (`#print axioms` for the eight theorems); STATEMENTS (n1-sharp not formalised; Difference 8) | project record |
| "Every constant is an explicit number and none depends on the dimension" | statements in the Results division; `Constants.lean` | machine-checked |

## Introduction

| sentence | source | status |
|---|---|---|
| Definitions of idempotent, positive, unital, defect, operator norm of maps | D§"Norms of maps", D§"Defect η" | from the literature (definitions) |
| "Conditional expectations onto subalgebras are the standard examples." | standard (a conditional expectation is a positive unital idempotent) | from the literature |
| Compactness in fixed dimension gives a nearby exact positive unital idempotent, with a dimension-dependent, non-explicit rate; argument in the parenthesis | the argument is given in the text (positive unital maps on a fixed B(H) form a compact set; limits of maps with defect → 0 are positive unital idempotents); also novelty-A §2.3 | proved on paper only (argument in the sentence; not a lemma) |
| …with ES this gives the first and third theorems in fixed dimension without rate | ES Thm 1.4(1) applied to the limit idempotent | our reading |
| Second theorem in fixed dimension without rate: compactness plus rigidity; "that version is Lemma t2-bounded-dim" | `t2-bounded-dim` (accepted, partial result) | proved on paper only |
| Kitaev: completely positive maps; cb norm; constants dimension-free, written with O(·) | K §12.2, Thm 12.3 hypothesis "UCP… ‖Φ²−Φ‖cb ≤ η" | from the literature |
| (K1): range of Φ̃ with X⋆Y = Φ̃(XY) is an (extended) O(η)-C*-algebra | K Thm 12.1, eqs. (12.2)–(12.5); Φ̃ = θ(2Φ−1), K Prop. 3.1 | from the literature |
| (K2): finite-dimensional ε-C*-algebra is O(ε)-isomorphic to a C*-algebra | K Thm 2.3 | from the literature |
| (K3): UCP Δ, Υ through a C*-algebra B, ‖ΔΥ−Φ‖cb ≤ O(η), product estimate | K Thm 12.3, (12.23)–(12.24) | from the literature |
| Kitaev's open question | K §1.2 (p. 4: "Is it possible to approximate all η-idempotent UCP maps by idempotent ones…") | from the literature |
| Kitaev's arguments use the Stinespring representation | K §11.1 "The Choi and Stinespring representations" | from the literature |
| Kadison's inequality Φ(a)² ≤ Φ(a²) for positive unital Φ; proof is n1-spectral ⟨1⟩1 | `n1-spectral` ⟨1⟩1; D§"Kadison's inequality" | machine-checked (as `Jordan/PositiveMap`, for JB-algebras; and inside `n1`) |
| a∘b = ½((a+b)² − a² − b²) | algebra | proved on paper only (identity) |
| Transpose is positive, unital, preserves ∘, reverses products | standard; (XY)ᵀ = YᵀXᵀ | from the literature |
| ES: range of a positive unital idempotent with E(a∘b) is a JC-algebra | ES Thm 1.4(1) (p. 131) | from the literature |
| JB-algebra axioms | HOS 3.1.4; D§"JB-algebra" | from the literature |
| Finite-dimensional JB-algebras: R, spin factors, H_n(R/C/H), H₃(O) | HOS 2.9.6, 2.9.7, §3.1 | from the literature |
| First theorem in words (4η, 485η, η ≤ 1/16) | `n1` | machine-checked |
| "explicit positive unital maps violate each rule by a constant multiple of their defect" | `n1-sharp` | proved on paper only |
| "The idempotent P itself need not be positive" | D§"Spectral idempotent P" ("P need not be positive") | from the literature (dictionary) |
| Second theorem in words | `n2`; definition = D§"norm-only ε-JB-algebra" | machine-checked |
| "this notion needs no order, and it contains the algebras of the first theorem" | `t2-class-unit` (ordered ⊂ norm-only, same ε, nonzero algebra); `N2.forgetOrder` | machine-checked (`N2.forgetOrder`, not a headline theorem) |
| Third theorem in words, C ≈ 6·10⁸² | `n3` | machine-checked |
| Lower bound η/8 "by an elementary converse" | `n3_lower_bound_abstract`; `t3-linear-general` ⟨1⟩1 | machine-checked |
| Side result in words (1/3 on hermitian operators; UCP entanglement-breaking; 1/64) | `side_spin`, `side_simplex`; entanglement breaking: `s-simplex` ⟨2⟩1 | machine-checked; entanglement breaking proved on paper only |
| First family on dimension 2ᵏ−1 keeps a spin factor that acts faithfully only on spaces of dimension ≥ 2ᵏ | `s-spin` statement (n = 2ᵏ−1) and ⟨1⟩6 ("The corner eH_m would have dimension at least 2^k") | proved on paper only |
| Second nearly keeps a commutative algebra with more minimal projections than dim H | `s-simplex` ⟨1⟩1 (ℓ∞ⁿ, H of dimension n−1) | proved on paper only |
| Range of a positive unital idempotent acts faithfully on a subspace of H | `s-corner` | proved on paper only (Lean: `SideResult/Corner`, used by `side_*`) |
| Second family due to Tian (Thm 1.1) and Li–Lin–Ragone (Prop. C.4), compared with completely positive idempotents | T Thm 1.1; LLR Prop. C.4 | from the literature |
| "The compactness argument… shows that such families must have growing dimension." | follows from the compactness argument above | proved on paper only (argument in the text) |
| Holes of order η rather than √η using Kadison only | `n1-holes`, `n1-jordan` | proved on paper only (inside `n1`: machine-checked) |
| Encoder averages over a cycle through three orthogonal subspaces; estimates rest on Cohn Thm 4.2 | `t3-linear-general` ⟨1⟩4 and construction; Coh Thm 4.2 (p. 259) | proved on paper only |
| Thresholds come from making explicit a proof first written with compactness | `t2-effective` ("replaces the uses of (U1)–(U5)"); `t2-uniformity` (U) | project record |
| Each lemma reviewed and accepted by a different model in at most two rounds | `CLAUDE.md` (review rule); `dag.md` statuses; reviewer column | project record |
| Lean 4 with Mathlib, same constants; three axioms | STATUS | project record |
| No human mathematician has checked either | `site/content/08-how-sure.md` Authorship | project record |

## Related work

| sentence | source | status |
|---|---|---|
| Search scope (venues covered and not covered, December 2026) | novelty-A §3–4, novelty-B §3–4, novelty-C §4–5 | project record |
| Kitaev's theorems imply the first and third theorems for UCP maps with small cb defect, constants not explicit (symmetrisation argument) | K Thms 12.1, 12.3; our argument as written | our reading |
| "For maps that are only positive we are not aware of an earlier proof of any of the three theorems." | search scope above | project record |
| K Prop. 3.1: ‖P̃ − P‖ ≤ ‖2P − I‖ O(δ) for ‖P² − P‖ ≤ δ < 1/4 in a Banach algebra | K Prop. 3.1 | from the literature |
| LLR Prop. 2.1: ‖P_Φ − Φ‖cb = O(‖Φ² − Φ‖cb), UCP, defect < 1/4 | LLR Prop. 2.1 | from the literature |
| RWW Lemma 6.8: ‖F − F²‖ ≤ ε ≤ 1/8, submultiplicative norm, ‖F − Q‖ ≤ O(ε)(‖F‖+1), adjoints kept | RWW Lemma 6.8 (p. 14) | from the literature |
| ES Thm 1.4(1); ES attribute the CP case to Choi–Effros ([3], "Injectivity and operator spaces", J. Funct. Anal. 24) | ES Introduction (p. 127) and reference [3] (p. 138); year not printed because the OCR reads 1974 and was not checked against the PDF | from the literature |
| Tian: simplex channel on M_d, cb defect 2(d²−d−1)/d³, distances (d−1)/(d+1) (cb) and min{2/3,(d−1)/(d+1)} (induced), UCP competitors | T Thm 1.1 | from the literature |
| LLR: defect ≤ 2/m, distance ≥ 1 − 2(2m−3)/(m(m−1)) (cb), UCP competitors | LLR Prop. C.4 (C.18)–(C.19) | from the literature |
| Our second family = LLR's map with m = n = Tian's on M_{n−1} | see Abstract row | from the literature |
| "We are not aware of a published proof of [positive competitors], or of the first family" | search scope | project record |
| Special case Φ² − Φ = Δ(ΥΔ − I)Υ appears in LLR proof of Prop. C.4 and T Cor. 7.5 | LLR p. 51 ("Since Φ² − Φ = Δ(A − id_Cm)Υ"); T Cor. 7.5 proof ("(BA)² − BA = B(AB − id)A") | from the literature |
| Johnson / Raeburn–Taylor: H² = H³ = 0 ⇒ stable | Rus Thm 5.31 (not the originals) | from the literature (through Russo) |
| Dosi: Lie algebras (Rus Thm 5.33) and "an entirely similar result for Banach Jordan algebras" | Rus §5.4.2; Dosi not read | from the literature (through Russo) |
| Zippin: λ(V) ≤ 1+ε ⇒ d(V, ℓ∞^{dim V}) ≤ 1+φ(ε), φ → 0, dimension-free | DL Introduction (p. 2); Kob Introduction (real spaces); Zippin not read | from the literature (through DL, Kob) |
| "for instance, the range of a projection of norm at most 1+ε on some ℓ∞^N" | standard: ℓ∞^N is 1-injective, so λ(V) ≤ ‖projection‖ | our reading |
| Kobos ε^{1/3} in fixed dimension; Zippin's estimate of order ε^{1/8} | Kob Abstract | from the literature |

## How the proof goes (overview and figure)

| sentence | source | status |
|---|---|---|
| Figure: every lemma on the route; arrows are edges of `site/data/proofmap.json` restricted to the route; not every edge drawn | `paper/route-figure.tex` comment; proofmap edges listed and checked by hand | project record |
| Marks in the figure | `paper/route.tex` | project record |
| Dotted lemma used only by a step later replaced | `t2-blocks` ⟨1⟩1⟨2⟩3; `t2-effective` ⟨1⟩5⟨2⟩2 ("This replaces the second, bounded-dimensional compactness argument") | project record |
| Lemma-by-lemma descriptions (first theorem) | statements of `n1-spectral`, `n1-weighted-kadison`, `n1-holes` (bounds 78η, 140η, 165η), `n1-jordan`, `n1-sharp` | proved on paper only (first theorem itself machine-checked) |
| "Kadison's inequality only bounds ‖h‖ by a multiple of √η" | `n1-holes` remark and `summary/summary.tex` N1 paragraph | proved on paper only |
| Side result descriptions | `s-corner`, `s-spin` (hyperplane of (C²)^⊗k, 2ᵏ dimensions), `s-simplex` | proved on paper only (statements machine-checked) |
| Second theorem: groups and descriptions; reset displacement remark | `t2-class-unit`, `t2-idempotent`, `t2-peirce`, `t2-rank2` (dim Q₀A = dim Q₁A = 1), `t2-reset-linf` (moves by ≤ 400δ to error 10³¹¹ε), `t2-reset-bijective`, `t2-albert-reset-structural`, `t2-uniformity`, `t2-links`, `t2-blocks`, `t2-assembly`, `t2-effective`, `t2-approx-hurwitz` | proved on paper only (second theorem itself machine-checked) |
| Third theorem: descriptions; four-term identity | `t3-signed-legs`, `t3-product-free` (3t), `t3-no-albert`, `t3-albert-effective`, `t3-repair-sums` (√s rate), `t3-theorem`, `t3-linear-general` ⟨1⟩1 (identity checked by expansion) | proved on paper only (third theorem machine-checked) |

## Part introductions and Preliminaries

| sentence | source | status |
|---|---|---|
| Preliminaries: conventions | `dictionary.tex` | project record |
| Preliminaries: presentation substitutions in the reader (N1/N2/N3, "nodes") | `paper/paper.tex` `\dictionarybody` | project record |
| First part: sharper constants in n1-spectral than 4η, 485η | `n1-spectral` statement; STATEMENTS ("4η, 12η, 4η… replaced by 4η and 485η") | proved on paper only |
| "Complete positivity is never used" in the first part | statements and proofs of the five lemmas assume positive unital only | proved on paper only |
| Side part: ES Lemma 1.2, Thm 1.4; Tian/LLR credit; "not aware of" | `s-corner` header and remark; T; LLR; search scope | from the literature; project record |
| Side part: entanglement breaking proved on paper, not in Lean | STATEMENTS Difference 8 | project record |
| Second part: norm-only class = Results definition; ordered ⊂ norm-only with same ε; unit exact at a constant-factor cost (20ε) | D§"norm-only ε-JB-algebra"; `t2-class-unit` statement (20ε) | proved on paper only (`N2.forgetOrder` machine-checked) |
| t2-bounded-dim used only at t2-blocks ⟨1⟩1⟨2⟩3, replaced at t2-effective ⟨1⟩5⟨2⟩2 | the two nodes (read in full at those steps) | project record |
| Lemmas t2-uniformity–t2-assembly use a norm ultraproduct (uniformity principle) | `t2-uniformity` (U); `t2-links` uses (U2), (U3) | project record |
| t2-effective replaces every use of the uniformity principle | `t2-effective` line 31 | project record |
| Certificate replayed in Lean | `t2-effective` remark; STATUS ("all 2,545 rows kernel-checked") | machine-checked |
| Adams remark marked not used; t2-approx-hurwitz gives the restriction elementarily | `t2-effective` line 193 ("Alternatively, Adams (1962), Thm. 1.1, gives the same dimension restriction"); `t2-approx-hurwitz` | project record |
| Mutual uses not circular: t2-reset-bijective ⟨1⟩8 uses t2-albert-reset-structural step 5, which uses t2-reset-bijective steps 1, 2, 4–7; t2-approx-hurwitz takes hypotheses from t2-effective ⟨1⟩2–⟨2⟩1 and is used later in ⟨1⟩2 | the node files (lines cited in the session) | project record |
| Third part: Lieb and Powers–Størmer in the Lean proof, not in the written proof | `t3-repair-sums` ⟨1⟩5⟨2⟩2 (read); `Factorization/TraceRepair/Mixture.lean` `commutator_le` | project record |

## The formalisation

| sentence | source | status |
|---|---|---|
| Eight theorems; three axioms; no sorry, new axiom or native_decide; last full check 2 December 2026 at 52dcdcc | STATUS | project record |
| Each theorem's content | STATEMENTS; `Constants.lean` | machine-checked |
| Independent statement audit found no discrepancy | STATEMENTS "Independent audit (2026-12-02)"; `summary/summary.tex` §Machine-checked proofs | project record |
| Differences 1–8 | STATEMENTS | project record |
| Classical theorems proved inside the formalisation (list) | STATUS "Classical inputs" | project record |
| Lieb Adv. Math. 11 (1973) Thm 1; Powers–Størmer CMP 16 (1970) Lemma 4.1; originals not read | STATUS table ("source not in refs/") | project record |
| Classification not assumed (ε = 0 case) | STATUS "Literature inputs no longer needed" | project record |
| What the formalisation found (four items) | STATUS "Findings on the informal side" | project record |
| Adams side library unfinished | STATUS "The Adams side library" | project record |
| Not formalised: n1-sharp; entanglement breaking | STATEMENTS | project record |
| verify.sh behaviour, about 15–20 minutes on 12 cores, what is trusted | `site/content/09-colophon.md` | project record |
| Repository URL; nodes/ and reviews/ layout; t2-effective-part1/-part2 reviews | `site/content/09-colophon.md`; `ls reviews/` | project record |
| Source table | generated from `paper/route.tex` | project record |

## Open problems and what failed

| sentence | source | status |
|---|---|---|
| Constants and thresholds not claimed optimal | `summary/summary.tex` ("honest bounds and far from optimal") | project record |
| 1/64 not claimed sharp; no larger bound reviewed | editor's instruction; novelty-A §2.1 sketch is unreviewed and not stated | project record |
| Distance to exact idempotents vs dimension open | no lemma addresses it (`dag.md`) | project record |
| Second version of the plan for the second theorem | `dag.md` ("off path (v2…)") | project record |
| Local resets impossible: δ_k = π/k², distance ≥ 1/(2k), S_{2k} into complex hermitian matrices | `dag.md` row t2-reset-local-fails (accepted) | proved on paper only |
| Per-block resets planned, spin reset drafted, dropped | `dag.md` rows t2-reset-spin/-matrix/-albert/-sums; `nodes/t2-reset-spin.tex` exists, the others do not | project record |
| Reset into an exact operator algebra: obstruction (defect 4(m−1)/m², distance 1) | `dag.md` row t2-reset-BK (draft) | project record (draft, not reviewed) |
| First-plan drafts (Peirce joint, frame merge, link dichotomy, coordinate rigidity, block merge), link space can be 3-dimensional | `dag.md` rows | project record |
| Coarse route: uniform finite cotype; ultraproduct can forget summand dimensions; open | `dag.md` row t2-coarse; `explore/coarse.md` | project record |
| Two backup proofs of the coordinate reset, not reviewed | `dag.md` rows t2-reset-linf-alt, -alt2 | project record |
| Off-route accepted repairs: commutative (linear), spin encoder and decoder, real symmetric (√ rate), Petz decoder (single spin factor) | `dag.md` rows t3-repair-comm, -spin-enc, -spin-dec, -matrix, -petz | proved on paper only |
| Restricted linear rate, 1.1·10⁷(5+485R_B)η | `dag.md` row t3-theorem-linear | proved on paper only |
| Bounded dimension of J, state nets | `dag.md` row t3-bounded-dim | proved on paper only |
| Second write-up: same prover, same construction and Cohn, constant 2000·2^(10^8), one round | `dag.md` row t3-linear-general-alt | proved on paper only |
| Four adversarial searches, none found; partial results (associator → ℓ∞ⁿ; R ≥ 1/2; rank ~1/√η) | `dag.md` rows t2-adversary, t2-creset-adversary, t3-adversary, t3-sqrt-adversary; `explore/adversary-*.md` | project record (research notes, not reviewed) |
| Adams replaced | STATUS | project record |
