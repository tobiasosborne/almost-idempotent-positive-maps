# Lemma graph

Status: `open` → `draft` → `accepted` / `rejected`; `input` = literature. Plan step in brackets.
Nothing is proved unless its row says `accepted`.

| id | statement (one line) | depends on | status | prover |
|---|---|---|---|---|
| **N1** | | | | |
| n1-spectral | [⟨1⟩2⟨2⟩1] P²=P, P1=1, ‖P−Φ‖_sa ≤ (3/2)((1−4η)^{-1/2}−1); (R,•) satisfies the product-bound, square-norm, square-positivity axioms at O(η) | Kitaev Prop. 3.1 (input) | draft (review r1) | Astra |
| n1-weighted-kadison | [⟨1⟩2⟨2⟩2] for states ω=ρΦ, range contraction b, hermitian z: \|ω(b∘z)\| ≲ ‖Pz‖ + √η ω(z²)^{1/2} + η‖z‖ | n1-spectral | draft (review r1) | Astra |
| n1-holes | [⟨1⟩2⟨2⟩3] holes h=r∘s−P(r∘s) are doubly small: ‖P(b∘h)‖, ‖P(u∘(b∘h))‖ = O(η) (disputed: three drafts vs one √η draft) | n1-weighted-kadison | draft (review r1) | Astra |
| n1-jordan | [⟨1⟩2⟨2⟩4] Jordan-identity defect of (R,•) is O(η); with n1-spectral: N1 with ε ≤ Cη | n1-spectral, n1-holes | draft (review r1) | Astra |
| n1-sharp | [⟨1⟩2⟨2⟩5] the linear rate is optimal (Jordan defect ≥ cη on an M₄ family; square-norm defect ≥ η/2 on spin family) | n1-spectral | draft (review r1) | Astra |
| **Side result S** | | | | |
| s-corner | [⟨1⟩3⟨2⟩1] positive unital idempotent E on B(H), e = support of invariant state: r↦ere is an isometric unital Jordan embedding of (E(B(H)_sa), E(·∘·)) into (eB(H)e)_sa | Effros–Størmer Lemma 1.2, Thm 1.4 (input) | accepted | Astra |
| s-spin | [⟨1⟩3⟨2⟩2–3] spin-factor family: positive unital Φ, ‖Φ²−Φ‖→0, distance ≥ 1/3 to every positive unital idempotent | s-corner, HOS 2.9.6/2.9.8 | draft (review r1) | Astra |
| s-simplex | [⟨1⟩3⟨2⟩2–3] simplex family: UCP entanglement-breaking Φ, small cb defect, distance ≥ 1/64 to every positive unital idempotent | s-corner | draft (review r1) | Astra |
| **N2** | | | | |
| t2-idempotent | [⟨1⟩4⟨2⟩1] every ε-JB-algebra of dim > 1, ε < 1/2, has an exact nontrivial idempotent | dictionary | draft (review r1) | Astra |
| t2-peirce | [⟨1⟩4⟨2⟩2] exact idempotent p: ‖2L_p³−3L_p²+L_p‖ ≤ Cε; exact commuting Peirce projections; corners approximately JB | t2-idempotent | draft (review r1) | Astra |
| t2-rank2 | [⟨1⟩4⟨2⟩3] dim Q₀J = dim Q₁J = 1 ⇒ J is O(ε)-isomorphic to a spin factor, uniformly in dim Q_{1/2}J | t2-peirce | draft (review r1) | Astra |
| t2-reset | [⟨1⟩4⟨2⟩4] error reset: δ-inclusion J→A (J exact JB, δ ≤ δ₀) improves to Cε-inclusion, C universal. Explore results (unreviewed): BIJECTIVE case drafted for J = S_m (41000ε, explore/reset-averaging.md) and J = ℓ_∞^N (1000ε, explore/reset-adversary.md); proper inclusions drafted only for special targets (ℓ_∞^N into standard hermitian-matrix orders; S_m into Lorentz-cone targets). Proper inclusions into general A open | — | open (high risk) | Astra |
| t2-reset-local-fails | [⟨1⟩4⟨2⟩4] obstruction: there are δ_k-inclusions S_{2k} → H_{4^k}(ℂ), δ_k = π/k², at distance ≥ 1/k from every exact inclusion; so no reset with displacement O(δ), and the linearised (coboundary) right inverse has norm Θ(m) on S_m. Existence-only reset stays open | — | draft (review r1); explore/reset-linearise.md | Astra |
| t2-frame | [⟨1⟩4⟨2⟩5] frame extension and coordinatisation (rank ≥ 3), block assembly | t2-peirce, t2-rank2, t2-reset | open (high risk) | Astra ×2 explore |
| t2-bounded-dim | [⟨1⟩4 F2a] for dim J ≤ d, a modulus ω_d(ε)→0 (compactness); partial result | dictionary | draft (review r1) | Astra |
| **N3** | | | | |
| t3-signed-legs | [⟨1⟩5⟨2⟩1] from a δ-isomorphism v:J→R: D₀=v, U₀=v⁻¹P give U₀D₀=I, D₀U₀=P, product error O(δ) | n1-jordan, N2 | draft (review r1) | Astra |
| t3-product-free | [⟨1⟩5⟨2⟩3] J JC, Δ,Υ positive unital, ‖ΥΔ−I‖ ≤ t ⇒ ‖Υ(Δx∘Δy)−x∘y‖ ≤ 4t | — | draft (review r1) | Astra |
| t3-no-albert | [⟨1⟩5⟨2⟩2] for small η, the range algebra has no almost-isometric almost-multiplicative copy of H₃(𝕆) (non-explicit threshold) | Effros–Størmer Thm 1.4, HOS 2.8.5 | draft (review r1) | Astra |
| t3-repair-comm | [⟨1⟩5⟨2⟩4] positive repair of both legs for commutative J, linear cost | t3-signed-legs | draft (review r1) | Astra |
| t3-repair-spin-enc | [⟨1⟩5⟨2⟩4] positive repair of the encoder for a spin-factor J | t3-signed-legs | draft (review r1) | Astra |
| t3-repair-spin-dec | [⟨1⟩5⟨2⟩4] positive repair of the decoder for a spin-factor J | t3-signed-legs | draft (review r1); explore/repair-spin-decoder.md | Astra |
| t3-repair-matrix | [⟨1⟩5⟨2⟩4] positive repair of both legs for matrix-factor J. Drafted for H_r(ℝ) only, rate √(η+δ), uniform in r (explore/repair-matrix.md); ℂ, ℍ, linear rate, direct sums open | t3-signed-legs | draft (review r1, H_r(ℝ) part) | Astra |
| t3-bounded-dim | [⟨1⟩5 F3a] fixed dim J: positive repair by state nets, modulus independent of dim H; partial result | t3-signed-legs | draft (review r1) | Astra |
