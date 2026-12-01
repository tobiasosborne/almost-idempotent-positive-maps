# Lemma graph

Status: `open` → `draft` → `accepted` / `rejected`; `input` = literature. Plan step in brackets.
Nothing is proved unless its row says `accepted`.

| id | statement (one line) | depends on | status | prover |
|---|---|---|---|---|
| **N1 — PROVED (ε ≤ 485η, optimal rate)** | | | | |
| n1-spectral | [⟨1⟩2⟨2⟩1] P²=P, P1=1, ‖P−Φ‖_sa ≤ (3/2)((1−4η)^{-1/2}−1); (R,•) satisfies the product-bound, square-norm, square-positivity axioms at O(η) | Kitaev Prop. 3.1 (input) | accepted (reviewer Opus) | Astra |
| n1-weighted-kadison | [⟨1⟩2⟨2⟩2] for states ω=ρΦ, range contraction b, hermitian z: \|ω(b∘z)\| ≲ ‖Pz‖ + √η ω(z²)^{1/2} + η‖z‖ | n1-spectral | accepted (reviewer Opus) | Astra |
| n1-holes | [⟨1⟩2⟨2⟩3] holes h=r∘s−P(r∘s) are doubly small: ‖P(b∘h)‖, ‖P(u∘(b∘h))‖ = O(η) (disputed: three drafts vs one √η draft) | n1-weighted-kadison | accepted (reviewer Opus) | Astra |
| n1-jordan | [⟨1⟩2⟨2⟩4] Jordan-identity defect of (R,•) is O(η); with n1-spectral: N1 with ε ≤ Cη | n1-spectral, n1-holes | accepted (reviewer Opus) | Astra |
| n1-sharp | [⟨1⟩2⟨2⟩5] the linear rate is optimal (Jordan defect ≥ cη on an M₄ family; square-norm defect ≥ η/2 on spin family) | n1-spectral | accepted (reviewer Opus) | Astra |
| **Side result S** | | | | |
| s-corner | [⟨1⟩3⟨2⟩1] positive unital idempotent E on B(H), e = support of invariant state: r↦ere is an isometric unital Jordan embedding of (E(B(H)_sa), E(·∘·)) into (eB(H)e)_sa | Effros–Størmer Lemma 1.2, Thm 1.4 (input) | accepted (reviewer Neon) | Astra |
| s-spin | [⟨1⟩3⟨2⟩2–3] spin-factor family: positive unital Φ, ‖Φ²−Φ‖→0, distance ≥ 1/3 to every positive unital idempotent | s-corner, HOS 2.9.6/2.9.8 | accepted (reviewer Opus) | Astra |
| s-simplex | [⟨1⟩3⟨2⟩2–3] simplex family: UCP entanglement-breaking Φ, small cb defect, distance ≥ 1/64 to every positive unital idempotent | s-corner | accepted (reviewer Opus) | Astra |
| **N2** (norm-only class, dictionary v1) | | | | |
| t2-class-unit | [⟨1⟩4] ordered ε-JB ⊂ norm-only ε-JB (same ε); unit made exact via x⋆y = L_e⁻¹(xy), defect ≤ 20ε, identity a 2ε-isomorphism (ε ≤ 1/8) | dictionary | accepted (reviewer Opus) | Astra |
| t2-idempotent | [v2 ⟨1⟩4⟨2⟩2] norm-only ε-algebra with EXACT unit, dim > 1 ⇒ exact nontrivial idempotent (false with approximate unit: council/r2-astra.md A8) | t2-class-unit | accepted (reviewer Opus, round 2; plus corollary: approximate unit ⇒ p,q with pq = 0, p+q = e, ‖r²−r‖ ≤ ε‖r‖) | Astra |
| t2-peirce | [⟨1⟩4⟨2⟩2] for a δ-idempotent p in a norm-only ε-algebra: ‖2L_p³−3L_p²+L_p‖ ≤ C(ε+δ); exact Peirce projections with errors C(ε+δ). Earlier draft (exact p, ordered) superseded; being restated | t2-class-unit | accepted (reviewer Opus; single idempotent only) | Astra |
| t2-peirce-joint | [⟨1⟩4⟨2⟩2, second half] Peirce multiplication rules for a δ-idempotent (incl. A_{1/2}·A_{1/2} ⊂ A_0+A_1) and the joint decomposition A = ⊕_{i≤j} A_ij for the image of an ℓ_∞^n-inclusion, projections bounded uniformly in n (Jordan analogue of Kitaev Lemma 9.1) | t2-peirce | off path (v2: no simultaneous decomposition used) | Astra |
| t2-rank2 | [⟨1⟩4⟨2⟩3] rank-two recognition, norm-only class, uniform in dim Q_{1/2}. Being restated | t2-peirce | accepted (reviewer Opus) | Astra |
| t2-bounded-dim | [F2a] dim ≤ d ⇒ ω_d(ε)-isomorphic to a JB-algebra (compactness), norm-only class; partial result. Being restated | t2-class-unit | accepted (reviewer Opus; partial result; marked-element version needed by t2-coord-rigidity) | Astra |
| t2-uniformity | [v2 ⟨1⟩4⟨2⟩6–7] uniformity principle (ultraproduct, transfers only explicit bounded formulas / fixed finite-dim domains); corners B_S in A with exact unit and defect ≤ Dε for every S; Stage 1 maximal diagonal | t2-reset-linf, t2-peirce, t2-idempotent, t2-class-unit | draft (review r1) | Astra |
| t2-links | [v2 ⟨1⟩4⟨2⟩8] Stage 2: rounded mixed operators, exact dimension additivity, linking an equivalence relation, link dimension k ∈ {1,2,4,8}, k = 8 only for size 3 (HOS 2.7.8, 2.8.9, 2.8.20 in the exact limit) | t2-uniformity | draft (review r1) | Astra |
| t2-blocks | [v2 ⟨1⟩4⟨2⟩9] Stage 3: blocks of size 1, 2, 3, and larger by whole-column extension uniformly in m, then B-reset | t2-links, t2-rank2, t2-bounded-dim, t2-reset-bijective | draft (review r1) | Astra |
| t2-assembly | [v2 ⟨1⟩4⟨2⟩10] Stage 4: binary merging with B-reset, no depth dependence; N2 with a universal but non-explicit threshold | t2-blocks, t2-reset-bijective, t2-reset-linf | draft (review r1) | Astra |
| t2-reset-local-fails | [⟨1⟩4⟨2⟩4] obstruction: δ_k-inclusions S_{2k} → H_{4^k}(ℂ), δ_k = π/k², at distance ≥ 1/k from every exact inclusion; no reset with displacement O(δ) for spin domains; linearised right inverse Θ(m) | — | draft (review r1); explore/reset-linearise.md | Astra |
| t2-reset-linf | [v2 ⟨1⟩4⟨2⟩5, C-reset — the open lemma on the critical path] possibly non-unital δ-inclusion ℓ_∞^n → A, any n, δ ≤ 1e-320 ⇒ 1e311 ε-inclusion within 400δ (one-step form) | t2-class-unit | draft (review r1) | Astra |
| t2-reset-bijective | [v2 ⟨1⟩4⟨2⟩5, B-reset] a bijective δ-isomorphism J → A (J any finite-dim JB-algebra) resets to a 4096Kε-isomorphism from the same J if δ ≤ 1e-4/K²; K = 1e4 one matrix block, 1e7 sums of matrix/spin/scalar blocks, 10^300003 with Albert blocks | — | draft (review r1); explore/reset-bijective.md | Astra |
| t2-coarse | alternative route: coarse dimension-free structure theorem + B-reset ⇒ N2 (being explored, explore/coarse.md) | t2-reset-bijective | open | Astra |
| t2-reset-spin | [⟨1⟩4⟨2⟩3, B-reset, spin] S_m bijective onto a corner, any m; existence form, ‖v′−v‖ ≤ κ(δ). Bijective-onto-A case explored (explore/reset-averaging.md §3, 41000ε); local form false (t2-reset-local-fails) | t2-peirce | off path (v2: subsumed by B-reset) | Astra |
| t2-reset-matrix | [⟨1⟩4⟨2⟩3, B-reset, matrices] H_r(ℝ/ℂ/ℍ) bijective onto a corner, uniformly in r; existence form. Being explored (explore/reset-bijective.md) | t2-peirce | off path (v2: subsumed by B-reset) | Astra |
| t2-reset-albert | [⟨1⟩4⟨2⟩3, B-reset, Albert] H₃(𝕆) bijective onto a corner (fixed dimension; rigidity) | t2-peirce | off path (v2: subsumed by B-reset) | — |
| t2-reset-sums | [⟨1⟩4⟨2⟩3, S-reset] frame-full inclusions of direct sums, any number of blocks | B-reset nodes | off path (v2: subsumed by B-reset) | — |
| t2-reset-BK | [⟨1⟩4⟨2⟩6(iii)] sub-problem: reset for maps into an exact B(K)_sa (Peirce specialisation) | — | off path (v2); draft node records the obstruction: positive unital isometries S_m → matrices, defect 4(m−1)/m², distance 1 from every exact homomorphism | Astra |
| t2-from-reset | N2 conditional: norm-only ε-algebra is Rε-isomorphic to a JB-algebra GIVEN the existence-form reset lemma (no displacement clause), first idempotent, Peirce splitting, rank-two recognition; column extension uniform in rank; binary assembly with corners taken in A (no depth dependence); threshold universal but non-effective | t2-reset-*, t2-peirce, t2-rank2, t2-idempotent | superseded by t2-uniformity, t2-links, t2-blocks, t2-assembly | Astra |
| t2-frame-merge | [⟨1⟩4⟨2⟩4, Stage 1] maximal commutative frame: extend an ℓ_∞^n-inclusion by an exact idempotent of a corner A_ii, then C-reset; no dependence on number of rounds | t2-idempotent, t2-peirce, t2-reset-linf | off path (v2); draft, not reviewed | Astra |
| t2-link-dichotomy | [⟨1⟩4⟨2⟩5, Stage 2] each A_ij is 0 or contains a near-symmetry exchanging p_i, p_j; linking transitive with uniform constants; components | t2-peirce | off path (v2: replaced by t2-links); draft, not reviewed; records that the literal link Q½(i)Q½(j)A can be 3-dimensional | Astra |
| t2-coord-rigidity | [⟨1⟩4⟨2⟩6, Stage 3] blocks: rank-three corners have dim A_ij ∈ {1,2,4,8} (nonsingular multiplication), identified via bounded-dim with H₃(𝕂); extend index by index via Peirce specialisation + B-reset | t2-link-dichotomy, t2-bounded-dim, t2-reset-BK, B-reset | off path (v2: 1,2,4,8 via HOS in the exact limit); draft, not reviewed | Astra |
| t2-block-merge | [⟨1⟩4⟨2⟩7, Stage 4] ‖Σ x_I‖ = (1+O(ε)) max ‖x_I‖ uniformly in number of blocks (analogue of Kitaev Lemma 9.1, Cor. 9.2), then S-reset | t2-link-dichotomy, t2-reset-sums | off path (v2); draft, not reviewed | Astra |
| t2-adversary | [⟨1⟩4⟨2⟩8] adversary: norm-only ε-JB-algebras far from every JB-algebra in growing dimension? | — | explored, no counterexample (explore/adversary-n2.md; side results: small associator ⇒ 2500ε-iso to ℓ_∞^n; exact product ⇒ 6ε-iso; candidate twisted-Clifford families fail) | Astra |
| **N3** | | | | |
| t3-signed-legs | [⟨1⟩5⟨2⟩1] from a δ-isomorphism v:J→R: D₀=v, U₀=v⁻¹P give U₀D₀=I, D₀U₀=P, product error O(δ) | n1-jordan, N2 | draft (fixing after r1: FIX NEEDED) | Astra |
| t3-product-free | [⟨1⟩5⟨2⟩3] J JC, Δ,Υ positive unital, ‖ΥΔ−I‖ ≤ t ⇒ ‖Υ(Δx∘Δy)−x∘y‖ ≤ 4t | — | accepted (reviewer Opus; any unital JB-algebra J, constant 3t) | Astra |
| t3-no-albert | [⟨1⟩5⟨2⟩2] for small η, the range algebra has no almost-isometric almost-multiplicative copy of H₃(𝕆) (non-explicit threshold) | Effros–Størmer Thm 1.4, HOS 2.8.5 | accepted (reviewer Opus; non-explicit threshold) | Astra |
| t3-repair-comm | [⟨1⟩5⟨2⟩4] positive repair of both legs for commutative J, linear cost | t3-signed-legs | accepted (reviewer Opus; ℓ_∞^n models) | Astra |
| t3-repair-spin-enc | [⟨1⟩5⟨2⟩4] positive repair of the encoder for a spin-factor J | t3-signed-legs | accepted (reviewer Opus; single spin factor J) | Astra |
| t3-repair-spin-dec | [⟨1⟩5⟨2⟩4] positive repair of the decoder for a spin-factor J | t3-signed-legs | draft (review r1); explore/repair-spin-decoder.md | Astra |
| t3-repair-matrix | [⟨1⟩5⟨2⟩4] positive repair of both legs for matrix-factor J. Drafted for H_r(ℝ) only, rate √(η+δ), uniform in r (explore/repair-matrix.md); ℂ, ℍ, linear rate, direct sums open | t3-signed-legs | draft (review r1, H_r(ℝ) part) | Astra |
| t3-repair-sums | [v2 ⟨1⟩5] positive unital legs for H_r(ℂ), H_r(ℍ) uniformly in r, and for arbitrary direct sums of matrix, spin and scalar blocks (any number): all three errors O(√(η+δ)); linear O(η+δ) for sums of real matrix, spin and scalar blocks | t3-repair-matrix, t3-repair-spin-dec, t3-repair-comm | draft (review r1); explore/repair-matrix-2.md | Astra |
| t3-repair-petz | [⟨1⟩5⟨2⟩4] Petz-type decoder Υ(X) = U_{σ^{-1/2}} Δ*(W^{1/2}XW^{1/2}), W approximately invariant; open estimate: Gram bound G ≥ (1−Cη)I for spin ranges | t3-signed-legs | draft (review r1): spin Petz decoder L∘Φ, Gram bound (1−32h)I ≤ G, errors 42h, 33h, 99h | Astra |
| t3-adversary | adversary: positive maps with no positive decoder at dimension-free cost? | — | explored, no counterexample (explore/adversary-n3.md; positive results for identity/transpose block mixtures and classically factoring maps) | Astra |
| t3-bounded-dim | [⟨1⟩5 F3a] fixed dim J: positive repair by state nets, modulus independent of dim H; partial result | t3-signed-legs | accepted (reviewer Opus; partial result, d-dependent modulus) | Astra |
