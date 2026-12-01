# Lemma graph

Status: `open` → `draft` → `accepted` / `rejected`; `input` = literature. Plan step in brackets.
Nothing is proved unless its row says `accepted`.

| id | statement (one line) | depends on | status | prover |
|---|---|---|---|---|
| **N1** | | | | |
| n1-spectral | [⟨1⟩2⟨2⟩1] P²=P, P1=1, ‖P−Φ‖_sa ≤ (3/2)((1−4η)^{-1/2}−1); (R,•) satisfies the product-bound, square-norm, square-positivity axioms at O(η) | Kitaev Prop. 3.1 (input) | draft (review r1) | Astra |
| n1-weighted-kadison | [⟨1⟩2⟨2⟩2] for states ω=ρΦ, range contraction b, hermitian z: \|ω(b∘z)\| ≲ ‖Pz‖ + √η ω(z²)^{1/2} + η‖z‖ | n1-spectral | draft (review r1) | Astra |
| n1-holes | [⟨1⟩2⟨2⟩3] holes h=r∘s−P(r∘s) are doubly small: ‖P(b∘h)‖, ‖P(u∘(b∘h))‖ = O(η) (disputed: three drafts vs one √η draft) | n1-weighted-kadison | draft (review r1) | Astra |
| n1-jordan | [⟨1⟩2⟨2⟩4] Jordan-identity defect of (R,•) is O(η); with n1-spectral: N1 with ε ≤ Cη | n1-spectral, n1-holes | accepted (reviewer Opus; uses n1-spectral, n1-holes as stated) | Astra |
| n1-sharp | [⟨1⟩2⟨2⟩5] the linear rate is optimal (Jordan defect ≥ cη on an M₄ family; square-norm defect ≥ η/2 on spin family) | n1-spectral | draft (review r1) | Astra |
| **Side result S** | | | | |
| s-corner | [⟨1⟩3⟨2⟩1] positive unital idempotent E on B(H), e = support of invariant state: r↦ere is an isometric unital Jordan embedding of (E(B(H)_sa), E(·∘·)) into (eB(H)e)_sa | Effros–Størmer Lemma 1.2, Thm 1.4 (input) | accepted (reviewer Neon) | Astra |
| s-spin | [⟨1⟩3⟨2⟩2–3] spin-factor family: positive unital Φ, ‖Φ²−Φ‖→0, distance ≥ 1/3 to every positive unital idempotent | s-corner, HOS 2.9.6/2.9.8 | accepted (reviewer Opus) | Astra |
| s-simplex | [⟨1⟩3⟨2⟩2–3] simplex family: UCP entanglement-breaking Φ, small cb defect, distance ≥ 1/64 to every positive unital idempotent | s-corner | draft (review r1) | Astra |
| **N2** (norm-only class, dictionary v1) | | | | |
| t2-class-unit | ordered ε-JB ⊂ norm-only 2ε-JB; the unit of a norm-only ε-algebra can be made exact at cost O(ε) | dictionary | open | Astra |
| t2-idempotent | [⟨1⟩4⟨2⟩1] every norm-only ε-JB-algebra of dim > 1 (ε ≤ ε₀) has an exact nontrivial idempotent. Earlier draft (ordered class) superseded; being restated | t2-class-unit | draft (review r1) | Astra |
| t2-peirce | [⟨1⟩4⟨2⟩2] for a δ-idempotent p in a norm-only ε-algebra: ‖2L_p³−3L_p²+L_p‖ ≤ C(ε+δ); exact Peirce projections with errors C(ε+δ). Earlier draft (exact p, ordered) superseded; being restated | t2-class-unit | open (restating) | Astra |
| t2-rank2 | [⟨1⟩4⟨2⟩3] rank-two recognition, norm-only class, uniform in dim Q_{1/2}. Being restated | t2-peirce | open (restating) | Astra |
| t2-bounded-dim | [F2a] dim ≤ d ⇒ ω_d(ε)-isomorphic to a JB-algebra (compactness), norm-only class; partial result. Being restated | t2-class-unit | open (restating) | Astra |
| t2-reset-local-fails | [⟨1⟩4⟨2⟩4] obstruction: δ_k-inclusions S_{2k} → H_{4^k}(ℂ), δ_k = π/k², at distance ≥ 1/k from every exact inclusion; no reset with displacement O(δ) for spin domains; linearised right inverse Θ(m) | — | draft (review r1); explore/reset-linearise.md | Astra |
| t2-reset-linf | [⟨1⟩4⟨2⟩4] reset for ℓ_∞^n domains, uniform in n, non-unital, one-step: displacement O(δ), residual O(δ²+ε) | t2-peirce | open | Astra |
| t2-reset-spin | reset for spin domains S_m, any m, non-unital; existence form (displacement O(√δ) or none). Bijective case drafted (explore/reset-averaging.md §3) | — | open (high risk) | Astra |
| t2-reset-matrix | reset for H_r(ℝ/ℂ/ℍ) domains uniformly in r. Bijective case being explored (explore/reset-bijective.md) | — | open (high risk) | Astra |
| t2-reset-albert | reset for H₃(𝕆) domains | — | open | — |
| t2-reset-sums | reset for direct sums, any number of blocks | reset-* | open (high risk) | — |
| t2-reset-BK | sub-problem: reset for maps into an exact B(K)_sa (Peirce specialisation) | — | open | Astra |
| t2-from-reset | N2 conditional: norm-only ε-algebra is Rε-isomorphic to a JB-algebra GIVEN the existence-form reset lemma (no displacement clause), first idempotent, Peirce splitting, rank-two recognition; column extension uniform in rank; binary assembly with corners taken in A (no depth dependence); threshold universal but non-effective | t2-reset-*, t2-peirce, t2-rank2, t2-idempotent | draft (review r1); explore/frame-coordinatise.md | Astra |
| t2-frame-merge | merging a new split into the frame | t2-peirce, t2-reset-* | open (high risk) | Astra |
| t2-link-dichotomy | a Peirce link space is either negligible or contains a near-symmetry, uniformly | t2-peirce | open (high risk) | Astra |
| t2-coord-rigidity | rank-three block: bound dims of off-diagonal spaces (nonsingular multiplication, 1,2,4,8), then near-composition algebras are near ℝ, ℂ, ℍ, 𝕆 | t2-peirce, t2-link-dichotomy | open (high risk) | Astra |
| t2-block-merge | cross-block products vanish uniformly in number and size of blocks | t2-peirce | open (high risk) | Astra |
| t2-adversary | adversary: norm-only ε-JB-algebras far from every JB-algebra in growing dimension? | — | open | Astra |
| **N3** | | | | |
| t3-signed-legs | [⟨1⟩5⟨2⟩1] from a δ-isomorphism v:J→R: D₀=v, U₀=v⁻¹P give U₀D₀=I, D₀U₀=P, product error O(δ) | n1-jordan, N2 | draft (review r1) | Astra |
| t3-product-free | [⟨1⟩5⟨2⟩3] J JC, Δ,Υ positive unital, ‖ΥΔ−I‖ ≤ t ⇒ ‖Υ(Δx∘Δy)−x∘y‖ ≤ 4t | — | draft (review r1) | Astra |
| t3-no-albert | [⟨1⟩5⟨2⟩2] for small η, the range algebra has no almost-isometric almost-multiplicative copy of H₃(𝕆) (non-explicit threshold) | Effros–Størmer Thm 1.4, HOS 2.8.5 | draft (review r1) | Astra |
| t3-repair-comm | [⟨1⟩5⟨2⟩4] positive repair of both legs for commutative J, linear cost | t3-signed-legs | draft (review r1) | Astra |
| t3-repair-spin-enc | [⟨1⟩5⟨2⟩4] positive repair of the encoder for a spin-factor J | t3-signed-legs | draft (review r1) | Astra |
| t3-repair-spin-dec | [⟨1⟩5⟨2⟩4] positive repair of the decoder for a spin-factor J | t3-signed-legs | draft (review r1); explore/repair-spin-decoder.md | Astra |
| t3-repair-matrix | [⟨1⟩5⟨2⟩4] positive repair of both legs for matrix-factor J. Drafted for H_r(ℝ) only, rate √(η+δ), uniform in r (explore/repair-matrix.md); ℂ, ℍ, linear rate, direct sums open | t3-signed-legs | draft (review r1, H_r(ℝ) part) | Astra |
| t3-repair-petz | [⟨1⟩5⟨2⟩4] Petz-type decoder Υ(X) = U_{σ^{-1/2}} Δ*(W^{1/2}XW^{1/2}), W approximately invariant; open estimate: Gram bound G ≥ (1−Cη)I for spin ranges | t3-signed-legs | open | Astra |
| t3-adversary | adversary: positive maps with no positive decoder at dimension-free cost? | — | open | Astra |
| t3-bounded-dim | [⟨1⟩5 F3a] fixed dim J: positive repair by state nets, modulus independent of dim H; partial result | t3-signed-legs | draft (review r1) | Astra |
