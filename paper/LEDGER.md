# Truth ledger for the paper's own prose

One row for every factual sentence and every number in the prose written for `paper/paper.tex`
(the lemmas themselves are `\input` from `nodes/` and are covered by their reviews, not by this
ledger). Status is one of `machine-checked`, `proved on paper only`, `from the literature`,
`our reading` (a deduction of ours from a source, said as such in the text or given in the
source column), `project record` (a fact about this project, from its files).

Sources: `dag.md` (status of each lemma); `Main.lean` names are the theorems of
`lean/AlmostIdempotent/Main.lean`; `STATEMENTS` and `STATUS` are `lean/STATEMENTS.md` and
`lean/STATUS.md`; Lean paths below are under `lean/AlmostIdempotent/`; `D§…` an entry of
`dictionary.tex`; node ids name `nodes/<id>.tex`. Literature, read in `refs/`: `K` Kitaev
arXiv:2405.02434v2 (`refs/kitaev-2405.02434/approximate_algebras.tex`); `ES` Effros–Størmer 1979
(`refs/effros-stormer-1979/ocr-pages/`); `T` Tian, Zenodo 22906336
(`refs/tian-zenodo-22906336/tian-2026.txt`); `LLR` Li–Lin–Ragone arXiv:2609.40214v3
(`refs/li-lin-ragone-2609.40214/`, PDF text); `RWW` Ranard–Walter–Witteveen arXiv:2603.08702v1
(`refs/ranard-walter-witteveen-2603.08702/`); `Rus` Russo arXiv:1206.0694v2
(`refs/russo-1206.0694/`); `DL` Deręgowska–Lewandowska arXiv:2610.06141v1
(`refs/deregowska-2610.06141/2610.06141.txt`); `Kob` Kobos arXiv:2611.19902v1
(`refs/kobos-2611.19902/`); `HOS` Hanche-Olsen–Størmer (`refs/hos/joa-m.md`); `Coh` Cohn 1954
(`refs/cohn-1954/`); `SBD` Salzmann–Bergh–Datta arXiv:2405.01532
(`refs/salzmann-bergh-datta-2405.01532/`); `AISM` the companion paper on stochastic matrices
(`refs/aism-paper/main.tex`). The search scope is from `scratch/novelty-A.md`, `-B.md`, `-C.md`;
the corrections of 2 December 2026 follow `scratch/paper-check-A.md`, `-B.md`, `-C.md` (cited as
`check-A` etc.; git-ignored).

Brought in step with the text at commit `af2c616` (2 December 2026), after the corrections of
commits a9abb06 and 6bc6910.

## Title page and abstract

| sentence | source | status |
|---|---|---|
| Title page: "This volume proves, in full, analogues of the theorems on almost-idempotent quantum channels for maps that are positive but need not be completely positive: the product that survives is a Jordan product, and every constant is independent of the dimension." | the Results division and its rows below; wording after check-A O10 | project record |
| Title page: authorship paragraph | `site/content/08-how-sure.md` `## Authorship`, verbatim | project record |
| Abstract: P within 4η on hermitian operators, rules up to 485η, for η ≤ 1/16 | `n1` | machine-checked |
| Abstract: "the order η cannot be improved" | `n1-sharp` (accepted) | proved on paper only |
| Abstract: second theorem: finite-dimensional real normed space, commutative product, approximate unit, norm rules and Jordan identity up to ε ≤ 10⁻¹¹⁰⁵, Cε-isomorphic, C = 4096·10⁷ | `n2` with `IsNormApproxJB` (fields `comm`, `unit`, `norm_unit`); check-A O1 | machine-checked |
| Abstract: third theorem, η ≤ 10⁻¹¹⁰⁸, no exceptional summand, C′ ≈ 6·10⁸² | `n3`; C′ = 3·10⁶⁹(5 + 485·4096·10⁷) = 3·10⁶⁹·(1.98656·10¹³ + 5) ≈ 5.96·10⁸² (recomputed) | machine-checked |
| Abstract: "one of the first two errors is at least η/8" for every factorisation | `n3_lower_bound_abstract` (max of ‖ΔΥ−Φ‖_sa and ‖ΥΔ−I‖) | machine-checked |
| Abstract: Φ need not be close, uniformly in the dimension, to an exact positive unital idempotent; two families, distances 1/3 and 1/64, defect → 0 | `side_spin`, `side_simplex` (defect ≤ 2/n); "uniformly in the dimension" because in fixed dimension compactness gives closeness (Introduction row) | machine-checked |
| Abstract: the second is the simplex channel of Tian and of Li, Lin and Ragone | `s-simplex` step ⟨1⟩1 compared with T eqs. (9)–(11) and LLR (C.16)–(C.17): identical maps (checked by hand: u_i = √(n/m) p e_i, A(t) = (m/n)Σ t_i q_i, B(X)_i = u_i*Xu_i) | from the literature |
| Abstract: all except the optimality of the first rate and entanglement breaking are checked in Lean | STATEMENTS (Difference 8; "Not formalised: the optimality"), STATUS | project record |

## Contents page key

| sentence | source | status |
|---|---|---|
| Ring / disc meanings; a disc does not by itself mean every step is formalised | `paper/route.tex` (from `dag.md`, Lean module docstrings); `t3-theorem` now carries the disc: `Factorization/Defs.lean:49` and `Factorization/Requirements.lean` cite its steps ⟨1⟩2–3 (check-C W5) | project record |
| Square: "the lemma's main statement is one of the eight theorems… where part of the lemma is not in that theorem the margin says so" | `paper/route.tex` (squares on `s-simplex`: `side_simplex` without entanglement breaking; on `t3-linear-general`: `n3` without the decoder form and the supplied-isomorphism clause, said in its route entry); check-C U2 | project record |

## Results lead

| sentence | source | status |
|---|---|---|
| "The written proofs of all of these lemmas have been reviewed and accepted." | `dag.md`: every lemma in `paper/route.tex` is `accepted` | project record |
| "Each statement was also checked by the Lean kernel, except two points…" | STATUS (`#print axioms` for the eight theorems); STATEMENTS (n1-sharp not formalised; Difference 8) | project record |
| "Every constant is an explicit number and none depends on the dimension" | statements in the Results division; `Constants.lean` | machine-checked |
| "The thresholds of the second and third theorems are absurdly small and their constants absurdly large" | 10⁻¹¹⁰⁵, 10⁻¹¹⁰⁸, 4096·10⁷, ≈6·10⁸² (the first theorem's 1/16, 4, 485 excluded, check-A N3) | project record |
| Margin of the first theorem: proved in `n1-spectral` to `n1-jordan` | `n1-jordan` uses `n1-holes`, which uses `n1-weighted-kadison` (node heads); check-A W6 | project record |
| Margin of the second theorem: proved in `t2-class-unit` to `t2-approx-hurwitz`; `t2-bounded-dim` not needed | `t2-effective` L4, L190 use `t2-approx-hurwitz`; `t2-effective` ⟨1⟩5⟨2⟩2 replaces the one use of `t2-bounded-dim`; check-A W5 | project record |
| Second theorem box: "(The Preliminaries call this class norm-only, and keep the unqualified name for a class with an order.)" | D§"norm-only ε-JB-algebra" and D§"ordered ε-JB-algebra" (`dictionary.tex` L63–90); check-A U1 | project record |
| Third theorem box: J finite-dimensional | `n3` (`JBModel s`, a finite model) | machine-checked |

## Introduction

| sentence | source | status |
|---|---|---|
| Definitions of idempotent, positive, unital, defect, operator norm of maps | D§"Norms of maps", D§"Defect η" | from the literature (definitions) |
| "Conditional expectations onto subalgebras are the standard examples." | standard (a conditional expectation is a positive unital idempotent) | from the literature |
| Compactness in fixed dimension gives a nearby exact positive unital idempotent, with a dimension-dependent, non-explicit rate; argument in the parenthesis | the argument is given in the text (positive unital maps on a fixed B(H) form a compact set; limits of maps with defect → 0 are positive unital idempotents); also novelty-A §2.3 | proved on paper only (argument in the sentence; not a lemma) |
| …with ES this gives the bounds of the first and third theorems in fixed dimension without rate; for the first because the spectral idempotent depends continuously on Φ and has the same limit | ES Thm 1.4(1) applied to the limit idempotent E; P is a convergent series in Φ and equals E at an exact idempotent; for the third take J = Ran E, Δ the inclusion, Υ = E (check-B §2) | our reading |
| Second theorem in fixed dimension without rate: compactness applied to norms and products; the limit of a convergent subsequence is a JB-algebra and serves as the model; "That version is Lemma t2-bounded-dim" | `t2-bounded-dim` ⟨1⟩1–⟨1⟩4 (no rigidity used; check-A W4, check-B W2) | proved on paper only |
| Kitaev: completely positive; "the unital ones are the Heisenberg-picture forms of quantum channels"; cb norm; η sufficiently small; constants dimension-free, written with O(·) | K §12.2, Thm 12.3 hypothesis "UCP… ‖Φ²−Φ‖cb ≤ η"; Thms 12.1, 12.3 for η small (check-B O9) | from the literature |
| (K1): range of Φ̃ with X⋆Y = Φ̃(XY) is an (extended) O(η)-C*-algebra | K Thm 12.1, eqs. (12.2)–(12.5); Φ̃ = θ(2Φ−1), K Prop. 3.1 | from the literature |
| (K2): finite-dimensional ε-C*-algebra is O(ε)-isomorphic to a C*-algebra | K Thm 2.3 (`approximate_algebras.tex` L460–462) | from the literature |
| (K3): UCP Δ, Υ through a C*-algebra B, ‖ΔΥ−Φ‖cb ≤ O(η), product estimate | K Thm 12.3, (12.23)–(12.24) | from the literature |
| Kitaev's open question | K §1.2 (p. 4: "Is it possible to approximate all η-idempotent UCP maps by idempotent ones…") | from the literature |
| "That question has since been answered in the negative by Tian [Thm 1.1] and by Li, Lin and Ragone [Prop. C.4]" | T Thm 1.1 (`tian-2026.txt` L32–44: inf over UCP idempotents ≥ (n−1)/(n+1) in cb norm); LLR Prop. C.4 (PDF text: "there is no dimension-independent function f(η) → 0…") | from the literature |
| "…the latter also prove that the answer is positive, at the rate η^{1/3}, when the rank of the spectral idempotent is bounded" | LLR Thm 3.3 (PDF p. 9: UCP Φ, ‖Φ²−Φ‖cb ≤ η < η_r, rank P_Φ ≤ r ⇒ UCP idempotent E_g with ‖E_g−Φ‖cb ≲_r η^{1/3}); Remark 3.4 (constant independent of d) | from the literature |
| Kitaev's arguments about Φ itself use complete positivity, through the Choi and Stinespring representations [§11.1, §12] | K §11 "Details on unital completely positive maps", §11.1 "The Choi and Stinespring representations" (L1566 ff.); §12 uses the Choi representation (L2240 ff.); Thm 2.3 (§§3–10) uses no map (check-B W3) | from the literature |
| Kadison's inequality Φ(a)² ≤ Φ(a²) for positive unital Φ ("only positive and unital"); proof is n1-spectral ⟨1⟩1 | `n1-spectral` ⟨1⟩1; D§"Kadison's inequality" | machine-checked (as `Jordan/PositiveMap` `kadison_square`, for JB-algebras; and inside `n1`) |
| a∘b = ½((a+b)² − a² − b²) | algebra | proved on paper only (identity) |
| X ↦ ½(X+Xᵀ) is positive, unital and exactly idempotent; its range, the symmetric matrices, is closed under ∘ but not under the ordinary product | elementary, checked here: Xᵀ = X̄ has the spectrum of X, so X ≥ 0 ⇒ Xᵀ ≥ 0; 1ᵀ = 1; applying the map twice gives the same; (a∘b)ᵀ = ½(bᵀaᵀ + aᵀbᵀ) = a∘b for symmetric a, b, while (ab)ᵀ = ba ≠ ab in general | proved on paper only (elementary; in the sentence) |
| ES: range of a positive unital idempotent with E(a∘b) is a JC-algebra: isometrically Jordan-isomorphic to a norm-closed real space of hermitian operators closed under ∘ | ES Thm 1.4(1) (p. 131); definition of JC-algebra and of the "abuse of notation" ES p. 128 (`ocr-pages/page-02.txt` L3–7) | from the literature |
| Jordan algebras are commutative but need not be associative; identity (x²y)x = x²(yx) | D§"JB-algebra" (`dictionary.tex` L48: commutative, (x²y)x = x²(yx)); ℓ∞ⁿ is an associative example | from the literature |
| JB-algebra axioms | HOS 3.1.4; D§"JB-algebra" | from the literature |
| Finite-dimensional JB-algebras: R, spin factors, H_n(R/C/H), H₃(O) | HOS 2.9.6, 2.9.7, §3.1 | from the literature |
| First theorem in words (4η, 485η, η ≤ 1/16) | `n1` | machine-checked |
| "explicit positive unital maps violate each rule by a constant multiple of their defect" | `n1-sharp` | proved on paper only |
| "The idempotent P itself need not be positive" | D§"Spectral idempotent P" ("P need not be positive") | from the literature (dictionary) |
| "for the maps of the side result below, in large dimension, P lies within 4η of Φ and so cannot be positive" | first theorem + side result. P is unital, idempotent, preserves hermiticity and ‖P−Φ‖_sa ≤ 4η once η ≤ 1/16 (`n1`); if P were positive it would be a positive unital idempotent E with ‖Φ−E‖_sa ≤ 4η. For family (a) η ≤ 2/n, so 4η < 1/3 once n > 24 (k ≥ 5) and η ≤ 1/16 once n ≥ 32 (k ≥ 6); for family (b) the induced defect is ≤ the cb defect ≤ 2/n and 4η < 1/64 once n > 512. Both contradict the side result's distances 1/3, 1/64 in ‖·‖_sa | our reading |
| Second theorem in words: commutative product; norm rules and Jordan identity up to ε; an element of norm within ε of one that is a unit up to ε | `n2`; D§"norm-only ε-JB-algebra" | machine-checked |
| "this notion needs no order, and it contains the nonzero algebras of the first theorem" | `t2-class-unit` ("Every nonzero ordered ε-JB-algebra is a norm-only…", same ε); `N2.forgetOrder` (`Approx/ClassUnit.lean:33`, `[Nontrivial A]`) | machine-checked (`N2.forgetOrder`, not a headline theorem) |
| Third theorem in words, C ≈ 6·10⁸² | `n3` | machine-checked |
| Lower bound η/8 "by an elementary converse"; "one of the first two errors" | `n3_lower_bound_abstract`; `t3-linear-general` ⟨1⟩1 | machine-checked |
| Side result in words (1/3 on hermitian operators; UCP entanglement-breaking; 1/64) | `side_spin`, `side_simplex`; entanglement breaking: `s-simplex` ⟨2⟩1 | machine-checked; entanglement breaking proved on paper only |
| Range of a positive unital idempotent acts faithfully on a subspace of H | `s-corner` | proved on paper only (Lean: `SideResult/Corner`, used by `side_*`) |
| First family on dimension 2ᵏ−1 keeps a spin factor that acts faithfully only on spaces of dimension ≥ 2ᵏ | `s-spin` statement (n = 2ᵏ−1) and ⟨1⟩6 ("The corner eH_m would have dimension at least 2^k") | proved on paper only |
| Second nearly keeps a commutative algebra with more minimal projections than dim H | `s-simplex` ⟨1⟩1 (ℓ∞ⁿ, H of dimension n−1) | proved on paper only |
| Second family due to Tian (Thm 1.1) and Li–Lin–Ragone (Prop. C.4), who proved it stays far from every unital completely positive idempotent | T Thm 1.1 (infimum over I_n, UCP idempotents); LLR Prop. C.4 (C.19) (infimum over UCP E with E² = E); check-B O1 | from the literature |
| "The compactness argument… shows that such families must have growing dimension." | follows from the compactness argument above | proved on paper only (argument in the text) |
| "The three theorems are Jordan analogues of Kitaev's"; "the range algebra has no associative product of its own to fall back on" | (K1)–(K3) above; R has only the product P(a∘b) | our reading |
| First theorem: the Jordan identity must hold up to order η rather than √η, using Kadison only | `n1-holes`, `n1-jordan` (the naive bound is (15/4·C₁+C₂)√η, `n1-jordan` L106–108) | proved on paper only (inside `n1`: machine-checked) |
| Encoder for complex and quaternionic blocks of rank at least three averages over a cycle through three orthogonal subspaces; estimates rest on Cohn Thm 4.2 | `t3-linear-general` L246, ⟨1⟩7 (L265), L339 ("complex and quaternionic blocks of rank at least three"); Coh Thm 4.2 (p. 259) | proved on paper only |
| Constants and thresholds not claimed close to optimal; thresholds come from making explicit a proof first written with compactness | `t2-effective` ("replaces the uses of (U1)–(U5)"); `t2-uniformity` (U) | project record |
| Each lemma reviewed and accepted by a different model in at most two rounds | `CLAUDE.md` (review rule); `dag.md` statuses; reviewer column | project record |
| "For some of the longer lemmas the accepting review read the draft from which the printed file was made; the printed files were then read in end-to-end audits by further models." | `reviews/t2-reset-bijective.md` L4, `reviews/t3-repair-sums.md` L4, `reviews/t2-effective-part1.md`, `-part2.md` (reviewed `explore/` drafts); `audit/fable.md` F2, `audit/fable2.md`, `audit/muse2.md` (verdict SOUND); check-A N13 | project record |
| Lean 4 with Mathlib, same constants; three axioms; what the formalisation covers | STATUS | project record |
| Two points proved on paper only | STATEMENTS ("Not formalised"; Difference 8) | project record |
| No human mathematician has checked either | `site/content/08-how-sure.md` Authorship | project record |
| Organisation: the Preliminaries define the notation shared between the lemmas, each once | `dictionary.tex`; lemmas add local notation (check-A O8) | project record |

## Related work

| sentence | source | status |
|---|---|---|
| Search scope, December 2026, run by AI models: arXiv listings, Zenodo, zbMATH Open, Semantic Scholar / INSPIRE / OpenAlex citers of Kitaev, a keyword screening of Semantic Scholar's citers of ES, Consensus, MathOverflow / Stack Exchange, web; not MathSciNet, Google Scholar, arXiv full text, non-English; several older sources not obtained | novelty-A §2.4 ("screened titles from 2020 on by keyword only"), §2.7, §3–4; novelty-B §3–4; novelty-C §3–5; check-B O2 and §5 | project record |
| Kitaev's theorems imply the bounds of the first and third theorems for UCP maps with small cb defect, constants not explicit; symmetrising X⋆Y gives Φ̃(X∘Y) | K Thms 12.1, 12.3; our argument as written | our reading |
| For the hermitian part of his approximate C*-algebra, the product bound, the lower bound on ‖x²‖ and the Jordan identity follow from his rules; positivity of squares follows from positivity of Φ and ‖Φ̃−Φ‖ = O(η) | K Thm 12.1 axioms (no order axiom); P(x²) ≥ Φ(x²) − O(η)‖x‖²·1 ≥ −O(η)‖x‖²·1 (check-B §1) | our reading |
| (K3) maps restricted to hermitian operators are positive unital; product estimate implies the symmetrised one; hermitian part of a C*-algebra is JB without exceptional summand; reading not stated in K | K Thm 12.3; K contains no "Jordan" or "JB" (check-B §1) | our reading |
| "A companion project on the commutative case… records that one step of the printed proof of his Theorem 12.3 needs a repair (a diagonal element that is used as central is not), and gives one" | AISM L151–170 ("The proposed direct-sum diagonal is not central, already for C⊕C… This phase balancing and the resulting CP-ization are the repair contributed here"); `NORTHSTAR.md` L58–60; check-B §1 confirms against K | from the literature (AISM, project's companion) |
| "we use that theorem only for this comparison" | no printed node cites K Thm 12.3 (grep of `nodes/` and `dictionary.tex`; only the off-route `t3-repair-comm` cites AISM) | project record |
| "We are not aware of an earlier proof of the first or third theorem for maps that are only positive, or of the second theorem." | search scope above; no report contradicts it (check-B §5) | project record |
| K Prop. 3.1: ‖P̃ − P‖ ≤ ‖2P − I‖ O(δ) for ‖P² − P‖ ≤ δ < 1/4 in a Banach algebra | K Prop. 3.1 | from the literature |
| "of positivity it uses only that a positive unital map has norm one" | K Prop. 3.1 bound involves ‖2P−I‖ ≤ 1 + 2‖Φ‖; D§"Norms of maps" (‖Φ‖ = 1 for positive unital Φ, H ≠ {0}); check-B O4 | our reading |
| LLR Prop. 2.1: ‖P_Φ − Φ‖cb = O(‖Φ² − Φ‖cb), UCP, defect < 1/4 | LLR Prop. 2.1 (PDF p. 6) | from the literature |
| RWW Lemma 6.8: ‖F − F²‖ ≤ ε ≤ 1/8, submultiplicative norm, ‖F − Q‖ ≤ O(ε)(‖F‖+1); Q preserves adjoints if F does | RWW Lemma 6.8 (p. 14) | from the literature |
| "What the first theorem adds is the Jordan structure of the range; its explicit bound 4η comes from the same series" | `n1-spectral` statement: ‖P−Φ‖_sa ≤ (3/2)((1−4η)^{-1/2}−1) ≤ 4η, from K Prop. 3.1's series (node head cites it); check-B O5 | our reading |
| ES Thm 1.4(1); ES attribute the CP case to Choi–Effros, "a paper we have not read" | ES Introduction (p. 127: "it was shown in [3] that if P is completely positive…") and reference [3] (p. 138); Choi–Effros not in `refs/` | from the literature |
| Lemma s-corner recasts ES for the side result | `s-corner` header | project record |
| Tian: simplex channel on M_d, d ≥ 2, cb defect 2(d²−d−1)/d³, distances (d−1)/(d+1) (cb) and min{2/3,(d−1)/(d+1)} (induced), UCP competitors | T Thm 1.1 ("For every integer n ≥ 2…", `tian-2026.txt` L32–44) | from the literature |
| LLR: same maps on M_{m−1}, m ≥ 9, defect ≤ 2/m, distance ≥ 1 − 2(2m−3)/(m(m−1)) (cb), UCP competitors | LLR §C.3 ("Fix m ≥ 9, set d = m − 1"), Prop. C.4 (C.18)–(C.19) | from the literature |
| LLR in the other direction: UCP, small cb defect η, spectral idempotent of rank ≤ r ⇒ within C_r η^{1/3} of a UCP idempotent, C_r dimension-free | LLR Thm 3.3 and Remark 3.4 (PDF p. 9) | from the literature |
| Our second family = LLR's map with m = n = Tian's on M_{n−1} | see Abstract row | from the literature |
| "What the side result adds is the comparison with every positive unital idempotent, at 1/64 on hermitian operators"; "not aware of a published proof of that, or of the first family" | `side_simplex`; search scope | project record |
| Commutative companion: a stochastic matrix with defect η is within a constant times √η of an exactly idempotent stochastic matrix, constant dimension-free, √η optimal; proofs written and checked by AI models, not formalised; repository URL | AISM Theorem "Stochastic stability" (L52–69: η ≤ η₀, ‖Q−E‖∞→∞ ≤ C√η, constants independent of n, no η^β with β > 1/2) and its footnote (L70–76: "machine-adversarially validated… not a proof-assistant formalization: no Lean/mathlib proof exists"); `NORTHSTAR.md` L61–62; repository public (check-B §5). For η > η₀ the bound holds with a larger constant, since all stochastic matrices lie within distance 2 of one another | from the literature (AISM, project's companion) |
| Special case Φ² − Φ = Δ(ΥΔ − I)Υ appears in LLR proof of Prop. C.4 and T Cor. 7.5 | LLR p. 51 ("Since Φ² − Φ = Δ(A − id_Cm)Υ"); T Cor. 7.5 proof ("(BA)² − BA = B(AB − id)A") | from the literature |
| Fixed dimension: for the second theorem one passes to a limit of the algebras themselves | `t2-bounded-dim` ⟨1⟩1–⟨1⟩4 | proved on paper only |
| SBD use compactness in finite dimension to show approximate fixed points of quantum channels are close to exact ones | SBD `Introduction.tex` L50 (Proposition AbstractFixingApproxFix, "based on a compactness argument"); `FixedPoints.tex` L4, L212–219 | from the literature |
| Perturbation theory gives related stability statements, one algebra at a time and for exact perturbations | Rus Thms 5.31, 5.33 as described there | our reading |
| According to Russo: Johnson / Raeburn–Taylor: H² = H³ = 0 ⇒ stable for every other Banach algebra product close enough | Rus Thm 5.31 (not the originals) | from the literature (through Russo) |
| According to Russo: Dosi: Lie algebras (Thm 5.33) and "an entirely similar result for Banach Jordan algebras" | Rus §5.4.2 (quotation exact, check-B NIT 6) | from the literature (through Russo) |
| "We have not read the papers of Johnson, of Raeburn and Taylor, or of Dosi" | none is in `refs/` | project record |
| Such results fix the algebra and assume exact products; the second theorem assumes approximate rules, uniform; (K2) is the uniform associative analogue | Rus Thms 5.31, 5.33; `n2`; K Thm 2.3 | our reading |
| Zippin: there are ε₀ > 0 and φ with φ(ε) → 0, dimension-free, such that λ(V) ≤ 1+ε, ε < ε₀ ⇒ d(V, ℓ∞^{dim V}) ≤ 1+φ(ε) | DL Introduction (`2610.06141.txt` L98–106: "there exist ε₀ > 0 and a function φ : (0, ε₀) → [0, ∞)… for every 0 < ε < ε₀"); Kob Introduction (real spaces); Zippin not read | from the literature (through DL, Kob) |
| "for instance, the range of a projection of norm at most 1+ε on some ℓ∞^N" | standard: ℓ∞^N is 1-injective, so λ(V) ≤ ‖projection‖ | our reading |
| Kobos ε^{1/3} in fixed dimension; Zippin's estimate of order ε^{1/8} | Kob Abstract | from the literature |
| Zippin's theorem gives no linear rate; DL prove a linear one in codimension at most two and conjecture it in general | DL Abstract and Introduction (`2610.06141.txt` L19–27, L113–125: d(V, ℓ∞^{dim V}) ≤ λ/(4−3λ) = (1+ε)/(1−3ε) = 1 + 4ε + O(ε²) for codimension one or two; Conjecture 1.1, L141) | from the literature |
| "None of these results concerns a product or noncommutative ranges." | Zippin, Kob, DL as stated in DL and Kob | our reading |

## How the proof goes (overview and figure)

| sentence | source | status |
|---|---|---|
| Figure: every lemma on the route; arrows to lemmas of the same part; only the main uses drawn | `paper/route-figure.tex` comment; `site/data/proofmap.json` edges restricted to the route, checked by hand | project record |
| "The margin beside each lemma lists the lemmas named at the head of its file; references forward to the lemmas that later make a threshold explicit are not listed there" | `proofsheet.cls` `\nodehead`; forward references: `t2-assembly` L12–13, `t3-theorem` L21–22, `t3-linear-general` L21–22, `t3-no-albert` L11–13 (check-A O4) | project record |
| Pink arrows mark the main places where the first and second theorems enter the third | `paper/route-figure.tex` | project record |
| Lemmas proved but not used by the route are not printed, with the one exception drawn dotted | `paper/route.tex`; `t2-bounded-dim` printed and dotted | project record |
| Caption: marks; square = main statement is a Lean theorem (for s-simplex without entanglement breaking) | `paper/route.tex`; STATEMENTS Difference 8 | project record |
| Dotted lemma used only by a step later replaced | `t2-blocks` ⟨1⟩1⟨2⟩3; `t2-effective` ⟨1⟩5⟨2⟩2 ("This replaces the second, bounded-dimensional compactness argument") | project record |
| Kadison's inequality for every positive unital map; P within 4η | `n1-spectral` statement and ⟨1⟩1 | proved on paper only (first theorem itself machine-checked) |
| "The product bound then follows from the bound on P−Φ, and Kadison's inequality for Φ gives the norm of a square and the positivity of squares" | `n1-spectral` ⟨1⟩6 (‖P‖_sa ≤ 1 + r), ⟨1⟩7 (first bound from positivity of Φ, second from Kadison), QED | proved on paper only (see the list of problems: positivity of squares uses positivity of Φ, not Kadison) |
| "A hole need not be small in norm, even when η = 0." | example of check-A W1, verified here: E(X) = diag(X₁₁, X₂₂, (X₁₁+X₂₂)/2) on M₃ is positive, unital and idempotent; r = diag(1,−1,0) ∈ Ran E; h = r² − E(r²) = diag(0,0,−1), ‖h‖ = 1 | our reading |
| Kadison controls holes in the seminorms ω(h²)^{1/2}, ω = ρ∘Φ, only by a multiple of √η | `n1-holes` L18–19 (s_ω, ω = ρΦ), L94 (s_ω(h) ≤ 12√η); in operator norm only ‖h‖ ≤ 9/4 (L95) | proved on paper only |
| n1-weighted-kadison weights Kadison by a state, giving an estimate fed back into itself; n1-holes: P(b∘h) of order η for contractions b, and P(h∘k) too | `n1-weighted-kadison` statement; `n1-holes` statement (78η, 140η, 165η) | proved on paper only (first theorem machine-checked) |
| n1-jordan expands so that holes appear only under P, multiplied by range elements or by one another; constant 485 | `n1-jordan` L12, L54 (P(h_{a,a}∘h_{a,b}) ≤ 52η), L76–85 | proved on paper only |
| n1-sharp: rate η cannot be improved | `n1-sharp` | proved on paper only |
| Side result descriptions; "an exactly idempotent positive unital map can only keep a Jordan algebra that acts faithfully on a subspace of H" | `s-corner`, `s-spin` (hyperplane of (C²)^⊗k, 2ᵏ dimensions), `s-simplex` | proved on paper only (statements machine-checked) |
| Second theorem: does not use the order; applies to the norm-only class, which contains the nonzero algebras of the first theorem | `t2-class-unit`; D§"norm-only ε-JB-algebra"; check-A O2 | proved on paper only (`N2.forgetOrder` machine-checked) |
| Second theorem: groups and descriptions | `t2-class-unit`, `t2-idempotent`, `t2-peirce`, `t2-rank2` (dim Q₀A = dim Q₁A = 1), `t2-reset-linf`, `t2-reset-bijective`, `t2-albert-reset-structural`, `t2-uniformity`, `t2-links`, `t2-blocks`, `t2-assembly`, `t2-effective`, `t2-approx-hurwitz` | proved on paper only (second theorem itself machine-checked) |
| "A reset moves the map by at most a constant times its old error, which may be much larger than the new error, a multiple of ε" | `t2-reset-linf` statement (v′ within 400δ, a 10³¹¹ε-inclusion); `t2-reset-bijective` statement (‖W−v‖ ≤ 34Kδ, a 4096Kε-isomorphism) | proved on paper only |
| "the construction never uses that the corrected map is close to the old one" | `plan/plan.tex` Rule R (3) (L92–94: "closeness is never used") | project record |
| Third theorem: descriptions; encoder for blocks of rank at least three; four-term identity | `t3-signed-legs`, `t3-product-free` (3t), `t3-no-albert`, `t3-albert-effective`, `t3-repair-sums` (√s rate), `t3-theorem`, `t3-linear-general` ⟨1⟩1 (identity checked by expansion), ⟨1⟩7 (rank ≥ 3) | proved on paper only (third theorem machine-checked) |

## Part introductions and Preliminaries

| sentence | source | status |
|---|---|---|
| Preliminaries: fixes the notation shared by the lemmas; lemmas add local notation; conventions | `dictionary.tex`; check-A O8 | project record |
| Preliminaries: presentation substitutions in the reader (N1/N2/N3, "nodes") | `paper/paper.tex` `\dictionarybody` | project record |
| First part: n1-spectral proves the product bound, the bound on the norm of a square and the positivity of squares | `n1-spectral` statement | proved on paper only |
| First part: sharper constants in n1-spectral than 4η, 485η | `n1-spectral` statement; STATEMENTS ("4η, 12η, 4η… replaced by 4η and 485η") | proved on paper only |
| "Apart from the bound on its defect, the only properties of Φ used in this part are that it is positive and unital"; complete positivity never used | statements and proofs of the five lemmas assume positive unital and ‖Φ²−Φ‖ ≤ η only | proved on paper only |
| Side part: ES Lemma 1.2, Thm 1.4; Tian/LLR compared with unital completely positive idempotents; "not aware" | `s-corner` header and remark; T Thm 1.1; LLR Prop. C.4; search scope | from the literature; project record |
| Side part: entanglement breaking proved on paper, not in Lean | STATEMENTS Difference 8 | project record |
| "The families show that the first and third theorems cannot be strengthened to… close to an exactly idempotent positive unital map, uniformly in the dimension" | `side_spin`, `side_simplex` (competitors positive unital) | machine-checked |
| Second part: objects (commutative product, norm rules and Jordan identity up to a defect, approximate unit) = Results definition = norm-only class; ordered ⊂ norm-only with same ε; unit exact at a constant-factor cost (20ε) | D§"norm-only ε-JB-algebra"; `t2-class-unit` statement (nonzero ordered algebras, same ε; 20ε) | proved on paper only (`N2.forgetOrder` machine-checked) |
| t2-bounded-dim used only at t2-blocks ⟨1⟩1⟨2⟩3, replaced at t2-effective ⟨1⟩5⟨2⟩2; printed because the qualitative proof uses it | the two nodes (read in full at those steps) | project record |
| Lemmas t2-uniformity–t2-assembly use a norm ultraproduct (uniformity principle) | `t2-uniformity` (U); `t2-links` uses (U2), (U3) | project record |
| t2-effective replaces every use of the uniformity principle | `t2-effective` line 31 | project record |
| Certificate replayed in Lean | `t2-effective` remark; STATUS ("all 2,545 rows kernel-checked") | machine-checked |
| Adams remark marked not used; t2-approx-hurwitz gives the restriction elementarily | `t2-effective` line 193 ("Alternatively, Adams (1962), Thm. 1.1, gives the same dimension restriction"); `t2-approx-hurwitz` | project record |
| Two pairs use each other's steps, not circularly: t2-reset-bijective ⟨1⟩8 uses t2-albert-reset-structural step 5, which uses t2-reset-bijective steps 1, 2, 4–7; t2-approx-hurwitz takes hypotheses from t2-effective ⟨1⟩2–⟨2⟩1 and is used later in ⟨1⟩2 | the node files; `dag.md` rows t2-effective, t2-approx-hurwitz ("step-level acyclic") | project record |
| The statements of t2-assembly, t3-theorem and t3-linear-general quote the explicit thresholds that t2-effective and t3-albert-effective prove later | `t2-assembly` L12–14, `t3-theorem` L21–23, `t3-linear-general` L21–23; check-A W9 | project record |
| Third part: Lieb and Powers–Størmer in the Lean proof, not in the written proof | `t3-repair-sums` ⟨1⟩5⟨2⟩2 (read); `Factorization/TraceRepair/Mixture.lean` `commutator_le` (check-C) | project record |

## The formalisation

| sentence | source | status |
|---|---|---|
| Opening: only for the eight theorems do we claim that a formal statement says what a statement of this volume says | STATEMENTS (sign-off of the eight); check-C N2 | project record |
| Eight theorems; three axioms | STATUS (`check.sh` output) | project record |
| "At the commit this volume is built from, no file contains sorry, a new axiom, or native_decide" | grep of `lean/` (excluding `.lake`) at `af2c616`: no `sorry`, `axiom` declaration or `native_decide` outside two comment/log strings in `lean/scripts/SorryLeaves.lean`, `lean/scratch/SorryDeps.lean`; `SORRY_ALLOWLIST` empty since `f44e62a` | project record |
| Last full check 2 December 2026 at 52dcdcc; checking script re-run, without emptying the build directory, on every later commit | STATUS L4–6 ("clean build… CHECK PASSED (2026-12-02, 52dcdcc); `scripts/check.sh` re-run on every later commit") | project record |
| Each theorem's content | STATEMENTS; `Constants.lean` | machine-checked |
| Independent audit: compared with the project's informal statements and definitions; no discrepancy that affected a formal statement; each is the informal theorem or slightly stronger except item 8; documentation gaps fixed | STATEMENTS "Independent audit (2026-12-02)" (L112–118) | project record |
| "none weakens a theorem of the Results division except the last"; "Two lemmas say more than the formal theorems…; items 4 and 6" | STATEMENTS Differences 4, 6 ("weaker than the node"), 8 | project record |
| Differences 1–5, 8 | STATEMENTS | project record |
| Difference 6: n3 states neither the decoder form nor the supplied-isomorphism clause; the second checked separately | STATEMENTS Difference 6 (L93–94); `Factorization/LinearGeneral.lean:248` `suppliedModel` (η < 1/4) | project record |
| Difference 7: "a second Lean theorem, n3_lower_bound_abstract", no classification | STATEMENTS Difference 7 (L101–104) | project record |
| The nonzero-algebra sentence of the second theorem is a separate Lean lemma, not part of n2 | STATEMENTS L67; `Approx/ClassUnit.lean:33` `N2.forgetOrder` | project record |
| No published theorem is assumed by the formal proofs; proved inside or in Mathlib, in the generality needed | `#print axioms` (STATUS: three standard axioms); STATUS "Classical inputs" | project record |
| "The written proofs cite some results that the formal proofs avoid by another route" | STATUS "Literature inputs no longer needed" (ES Lemma 1.2, Thm 1.4(1) inputs deleted; classification) | project record |
| Cohn, the case needed, for real algebras | `Inputs/Cohn.lean:49` `cohn_reversal` (nonempty words in three letters, any real algebra); STATUS table | project record |
| Wigner–Yanase case of Lieb; Powers–Størmer ‖√A−√B‖₂² ≤ ‖A−B‖₁; both finite-dimensional; originals not read; checked against standard form | `Inputs/Lieb.lean:80` `lieb_skewInformation_add`; `Inputs/PowersStormer.lean:41` `powersStormer_sqrt_sub`; STATUS table ("source not in refs/", "yes against the standard statement") | project record |
| HOS rank-two facts, for the finite-dimensional algebras that occur | `Inputs/HancheOlsenStormer.lean` `twoMinimalOfNoThree` (L222), `spinOfTwoMinimal` (L256), `concreteRankTwo` (L272), for unital Jordan subspaces of B(H)_sa; `Jordan/Models/RankTwo.lean:123` `spinOfPrimitivePair` | project record |
| Jordan identity of the Albert algebra | `Jordan/Models/Albert.lean:156` `jordan_identity` | project record |
| Hurwitz's theorem on finite-dimensional normed composition algebras | `Structure/JordanRequirements.lean:59` `hurwitz` (`[FiniteDimensional ℝ V]`, ‖m x y‖ = ‖x‖‖y‖); `JordanRequirements/Recognition.lean:28` `finrank_le_eight` | project record |
| Glennie's identity in special Jordan algebras and its failure in the Albert algebra | `Inputs/McCrimmon.lean:38` `glennie_special`; `Inputs/AlbertWitness.lean:283` `exists_ne_zero`; McC §B.5 | project record |
| Kadison's inequality for positive unital maps between JB-algebras | `Jordan/PositiveMap.lean:94` `kadison_square` | project record |
| Normal form of a rotation (real orthogonal, determinant one) | `ForMathlib/Analysis/Matrix/OrthogonalRotations.lean:29` `exists_rotation_planes` (hypotheses U Uᵀ = 1, det U = 1) | project record |
| Spectral theorem for quaternionic hermitian matrices | `Inputs/QuaternionSpectrum.lean:42` `quat_hermitian_diagonalize` | project record |
| An even continuous tangent field on a sphere has a zero | `Inputs/EvenTangentField.lean:36` `exists_eq_zero_of_even_tangent` (finite dimension ≥ 1, F continuous on the unit sphere, F(−v) = F(v), tangent ⇒ ∃ v, F v = 0) | project record |
| ES facts on positive projections, for full matrix algebras | `SideResult/Corner.lean`, `SideResult/Corner/`; `Inputs/EffrosStormer.lean` (definitions only, "for a full finite matrix algebra") | project record |
| Classification not assumed: for unital nonzero ones it is the case ε = 0 of the formal second theorem | `Structure/Theorem.lean:42` `N2.exactClassification` (from `n2_main` with ε = 0; `IsNormApproxJB 0` forces ‖e‖ = 1); STATUS "Literature inputs no longer needed" | project record |
| Certificate 2,545 rows replayed by the kernel; Lieb and Powers–Størmer in the formal proof of t3-repair-sums ⟨1⟩5⟨2⟩2 only | STATUS; check-C ("Certificate", `commutator_le`) | project record |
| What the formalisation found: three written-side changes (Adams replaced; H ≠ {0} in the norm-one entry; ordered-in-norm-only entry changed from 2ε to "a nonzero one, same ε") and two interfaces inside the formalisation (certificate interface; definition edge cases); none changed a theorem or threshold | STATUS "Findings on the informal side"; commits `2c85893` (Adams → t2-approx-hurwitz), `47041f9` (dictionary, H ≠ 0), `785846f` (dictionary: "it lies in the norm-only class with 2ε" → "a nonzero one… with the same ε"); check-C W3 | project record |
| Adams side library started and left unfinished | STATUS "The Adams side library"; `f44e62a` (removed from main, kept on `archive/adams-*`) | project record |
| Not formalised: of the Results statements, n1-sharp and entanglement breaking; among lemmas, t2-bounded-dim, and the square-root bounds of t3-repair-sums and t3-theorem; other lemmas as far as needed | STATEMENTS; `t2-bounded-dim` named in no `.lean` file (grep); check-C W4 (no √-rate constants in `Factorization/`) | project record |
| verify.sh behaviour, about 15–20 minutes on 12 cores, what is trusted; the reader must check that the formal statements say what the volume says | `site/content/09-colophon.md`; `README.md`; `lean/scripts/verify.sh`, `checks-lib.sh` (check-C) | project record |
| Repository URL; nodes/ and reviews/ layout; t2-effective and t3-albert-effective reviewed in draft under t2-effective-part1/-part2 | `site/content/09-colophon.md`; `ls reviews/`; `reviews/t2-effective-part1.md` L1 (`explore/effective-A.md`), `-part2.md` L1 (`explore/effective-A2.md`); `dag.md` row t3-albert-effective ("reviewed with t2-effective, part 2") | project record |
| Source table: each lemma's file and the main Lean modules naming it as blueprint | generated from `paper/route.tex` (a selection; check-C O8) | project record |

## Open problems and what failed

| sentence | source | status |
|---|---|---|
| Constants and thresholds not claimed optimal | `summary/summary.tex` ("honest bounds and far from optimal") | project record |
| 1/64 not claimed sharp; no larger bound reviewed | editor's instruction; novelty-A §2.1 sketch is unreviewed and not stated | project record |
| Distance to exact idempotents vs dimension "not known to us" | no lemma addresses it (`dag.md`) | project record |
| A direct proof of the linear rate not known to us | no lemma addresses it (`dag.md`) | project record |
| Second version of the plan for the second theorem | `dag.md` ("off path (v2…)") | project record |
| No displacement linear in the error: unital δ_k-inclusions S_{2k} → H_{4^k}(C), δ_k = π/k², distance D_k to exact unital inclusions with 1/(2k) ≤ D_k ≤ π/k, so of order √δ_k | `t2-reset-local-fails` statement (L10–17); `dag.md` row t2-reset-local-fails (accepted) | proved on paper only (see the list of problems: "at most π/k from every" should be "from the nearest") |
| "This is why the second theorem resets only inclusions of ℓ∞ⁿ and bijections, and never uses that a corrected map is close to the old one" | `plan/plan.tex` Rule R (2)–(3) (L88–94) | project record |
| Per-block resets planned, the spin one explored in a research note, all dropped | `dag.md` rows t2-reset-spin/-matrix/-albert/-sums; `explore/reset-averaging.md` §3 (bijective spin reset, 41000ε; "Research draft, pending review") | project record |
| Reset into an exact operator algebra: obstruction (defect 4(m−1)/m², distance 1) | `dag.md` row t2-reset-BK (draft) | project record (draft, not reviewed) |
| First-plan drafts (Peirce joint, frame merge, link dichotomy, coordinate rigidity, block merge) | `dag.md` rows | project record |
| A research note of that plan records that the literal link space can have dimension three | `explore/link-coord.md` L13 ("The first raw space has real dimension three") | project record |
| Coarse route: the research note argues a coarse statement for uniform finite cotype and that an ultraproduct can forget summand dimensions; not reviewed; open | `dag.md` row t2-coarse; `explore/coarse.md` (unreviewed) | project record |
| Two backup proofs of the coordinate reset, not reviewed | `dag.md` rows t2-reset-linf-alt, -alt2 | project record |
| Off-route accepted repairs: commutative (linear), spin encoder and decoder, real symmetric (√ rate), Petz decoder (single spin factor) | `dag.md` rows t3-repair-comm, -spin-enc, -spin-dec, -matrix, -petz | proved on paper only |
| Restricted linear rate, 1.1·10⁷(5+485R_B)η | `dag.md` row t3-theorem-linear | proved on paper only |
| Bounded dimension of J, state nets | `dag.md` row t3-bounded-dim | proved on paper only |
| Second write-up: same prover, same construction and Cohn, constant 2000·2^(10^8), one round | `dag.md` row t3-linear-general-alt | proved on paper only |
| Four adversarial searches, none found; partial results (associator → ℓ∞ⁿ; R ≥ 1/2; rank ~1/√η) | `dag.md` rows t2-adversary, t2-creset-adversary, t3-adversary, t3-sqrt-adversary; `explore/adversary-*.md` | project record (research notes, not reviewed) |
| Adams replaced | STATUS | project record |

## References (header and entries)

| sentence | source | status |
|---|---|---|
| Header: "Unless an entry says that we have not read it, each source was read in the local copy named under the entry" (`proofsheet.cls`) | entries not read: [CE77], [Dos09], [Lie73], [PS70], [Zip81]; every other entry names a directory present in `refs/` | project record |
| [CE77] Choi–Effros, *Injectivity and operator spaces*, J. Funct. Anal. 24 (1977) 156–209; not read, cited through ES | K bibliography `ChEf77` (`approximate_algebras.tex` L2911); web search in check-B NIT 7 (ES's list prints 1974, which is wrong) | from the literature (bibliographic data only) |
| [DL26] authors Deręgowska, Lewandowska; cited for Zippin and the codimension-two linear bound | DL title page | from the literature |
| [ES79] cited for the Introduction as well | ES p. 127 | from the literature |
| [Lie73] Lieb, *Convex trace functions and the Wigner–Yanase–Dyson conjecture*, Adv. Math. 11 (1973) 267–288; not read | web search in check-B S1 | from the literature (bibliographic data only) |
| [LLR26] arXiv:2609.40214v3; Prop. 2.1, Thm 3.3, Prop. C.4 | local copy (check-B NIT 10: numbering is that of v3) | from the literature |
| [PS70] Powers–Størmer, *Free states of the canonical anticommutation relations*, Comm. Math. Phys. 16 (1970) 1–33; not read | web search in check-B S1 | from the literature (bibliographic data only) |
| [SBD24] Salzmann–Bergh–Datta, *Robustness of fixed points of quantum channels and application to approximate quantum Markov chains*, arXiv:2405.01532 | SBD `main.tex` L231–234 (title, authors) | from the literature |
