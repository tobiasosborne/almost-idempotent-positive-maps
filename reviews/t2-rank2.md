# Review of t2-rank2 — round 1 (restated norm-only version, commit d5d5481)

Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (xhigh). Read: NORTHSTAR.md, CLAUDE.md, dictionary.tex v1 (norm-only
ε-JB-algebra, δ-idempotent, S_m, δ-isomorphism), nodes/t2-rank2.tex, nodes/t2-peirce.tex (restated,
δ-idempotents), dag.md rows t2-rank2 / t2-peirce / t2-from-reset, plan/plan.tex line 135.

Acceptance is **conditional on t2-peirce** (currently draft, in review) being accepted with the
facts used here: for exact unit, ‖p‖ ≤ 2, s = ε+δ ≤ 1e-14, the radius-1/8 Riesz projections Q_0,
Q_{1/2}, Q_1 of L_p are real, commute with L_p, are complementary, and ‖(L_p − iI)Q_i‖ ≤ 10^5 s.
Nothing else from t2-peirce is used.

## Gaps

None.

## Nits

1. **Statement, definition of Q_i.** "Peirce spectral projections Q_i of L_p" should say "as in
   t2-peirce (Riesz projections for the radius-1/8 discs about 0, 1/2, 1)". t2-peirce also assumes
   ‖p‖ ≤ 2; the node derives this in ⟨1⟩1⟨2⟩2 (‖p‖ ≤ (1+ε+1.1)/2), so the statement is fine, but a
   reader of the statement alone needs the definition.
2. **⟨1⟩1 layout.** The proofs of ‖k‖ ≤ 4δ and ‖s‖, ‖S‖ ≤ 1.1 sit inside ⟨2⟩1, whose claim is
   only ‖S³−S‖ ≤ 16h. Either put them in their own sub-step or add them to ⟨2⟩1's claim.
3. **⟨1⟩4⟨2⟩2 is stronger than needed.** Positive definiteness already follows without the
   sum-of-squares axiom. ⟨1⟩4⟨2⟩1 gives |q(v)| ≥ (1−γ)‖v‖² > 0 on V∖{0}. For dim V ≥ 2 that set
   is connected, so the continuous q has one sign there, and q(s) = 1. For dim V = 1, q(ts) = t².
   So only the lower square bound is needed. The sum-of-squares argument as written is also
   correct. Worth a one-line remark, because it shows the indefinite ("Minkowski") form is already
   excluded by the lower square bound, which is the crux the orchestrator asked about.
4. **⟨1⟩3⟨2⟩1 is loose but valid.** 2[L_w, L_{Sw}]s = 2(w(D²w) − (Dw)²) is O(h²), so the 4(1.1)³·17h
   term could be dropped. Leave it as it is.
5. **QED wording.** "Thus 13γ = 130000h suffices": spell out that the norm errors are 13γ below
   and γ above, and the multiplicative error is 2γ ≤ 13γ.

## Checked

**Statement vs DAG.** dag.md: "rank-two recognition, norm-only class, uniform in dim Q_{1/2}".
plan.tex: "rank-two recognition gives a spin factor at O(ε), uniformly in dim A_12, with no reset".
The node proves this, with O(ε+δ), the constant 130000 independent of m, and W = 0 included. No
weakening. Hypotheses are an exact unit (as in t2-peirce / t2-class-unit), h ≤ 1e-14, and
dim Q_0A = dim Q_1A = 1.

**⟨1⟩1.**
- k = s²−e = 4(p²−p) uses only ep = p and e² = e.
- ‖s‖² ≤ (1+ε+4δ)/(1−ε) from the lower square bound, so ‖s‖ ≤ 1+3h, ‖S‖ ≤ 1.1, and ‖p‖ ≤ 2.
- F(x) = [L_x, L_{x²}] and ‖F(x)‖ ≤ ε‖x‖³ is the Jordan axiom read as an operator.
- The linear coefficient C_z = [L_z, L_k] + 2[S, L_{Sz}] = ½(F(s+z) − F(s−z)) − F(z) holds, with
  ‖C_z‖ ≤ (2.1³+1)ε = 10.27ε.
- 2(S³−S)z = C_z s − [L_z, L_k]s + 2k(Sz) holds.
- The bound 12.1ε + 20.33δ ≤ 32h is correct.
- ⟨2⟩2: |eigenvalue of L_p on W − ½| ≤ 10^5 h gives ‖D‖ ≤ 2·10^5h, and ‖(I−D²)^{-1}‖ ≤ 1.01.
  Then D = −(I−D²)^{-1}(S³−S)|_W gives ‖D‖ ≤ 16.2h ≤ 17h. D maps W to W because Q_{1/2}
  commutes with L_p.

**⟨1⟩2 (coordinates, dimension-free).**
- On the one-dimensional invariant lines Q_0A and Q_1A, S acts by real scalars d_∓ with
  |d_± ∓ 1| ≤ 2·10^5h.
- ‖aI + bS‖ ≥ max|a + b d_±| ≥ (3/4)M, and ‖aI + bS‖ = ‖L_{x−w}‖ ≤ 1.1(‖x‖+‖w‖). This gives
  M ≤ 1.47(‖x‖+‖w‖).
- (I−D²)w = (I−S²)x + ak + bSk holds (it uses S²e = e+k and S²s = s+Sk).
- The bounds ‖w‖ ≤ 2.24‖x‖ + 5hM, then ‖w‖ ≤ 3‖x‖ and M ≤ 6‖x‖, all hold.
- Injectivity plus dim A = 2 + dim W (from the exact complementary projections) gives
  bijectivity.
- No step depends on dim W: the only spectral information used is on the two one-dimensional
  lines and the operator bound on W.

**⟨1⟩3.**
- The quadratic coefficient [S, L_{w²}] + 2[L_w, L_{Sw}] = ½(F(s+w) + F(s−w)) − F(s), with norm
  ≤ (2.1³ + 1.1³)ε ≤ 10.6ε.
- [S, L_{w²}]s = (S²−I)w² − kw².
- ‖(I−S²)w²‖ ≤ 107.4h ≤ 110h, and ‖z‖ ≤ 1.01(110 + 30.8)h = 142.2h ≤ 145h.
- F(w)s = b(w + wk − S²w) + [L_w, L_z]s holds. Its b-vector has norm ≥ 0.99, so
  |b| ≤ 387.1h/0.99 = 391h ≤ 400h.
- ‖w² − ae‖ ≤ 1.1·400h + 145h = 585h ≤ 600h.
- Homogeneity is of degree 2.

**⟨1⟩4 (the crux).**
- v² − q(v)e = t²k + 2tDw + (w² − λ(w²)e) holds.
- With |t| ≤ 6‖v‖ and ‖w‖ ≤ 3‖v‖ from ⟨1⟩2 (a = 0), the constant is 144 + 612 + 5400 = 6156 ≤ 6200.
- The two-sided bound on |q(v)| follows from (1±ε)‖v‖² for ‖v²‖ and (1±ε) for ‖e‖, with
  margin: 6202h ≪ γ = 10^4h.
- Sign: if q(v) ≤ 0, y = √(−q)e gives y² = −q e exactly and ‖y‖² ≤ 2‖v‖². The sum-of-squares
  axiom then forces (1−ε) ≤ 6200h + 3ε, which is impossible. So q > 0, and
  (1−γ)‖v‖² ≤ q(v) ≤ (1+γ)‖v‖² pointwise. This is uniform in m; nothing is summed over a basis.
  (See nit 3 for a proof without the sum-of-squares axiom.)

**⟨1⟩5 (norm recovery).**
- (ae+ru)(e+σu) = (a+σr)(e+σu) + σr(u²−e) holds.
- λ(e+σu) = 1, so ⟨1⟩2 gives ‖e+σu‖ ≥ 1/6.
- ‖u²−e‖ ≤ 6200h/(1−γ) ≤ 2γ and ‖u‖ ≤ (1−γ)^{-1/2} ≤ 1+γ.
- Dividing the product bound by ‖e+σu‖ gives |a+σr| − 12γr ≤ (1+ε)‖ae+ru‖. Maximising over σ
  gives |a| + r. Then (1−12γ)/(1+γ) ≥ 1−13γ.
- The upper bound is the triangle inequality. The case r = 0 is ‖ae‖ = |a|‖e‖.
- The error is linear in γ, and testing against only the two elements e ± u is dimension-free.

**QED against the dictionary δ-isomorphism.**
- F_0(a, ξ) = ae + Uξ with U: (ℝ^m, Euclidean) → (V, g) an isometry. It is real linear, and
  F_0(1, 0) = e.
- It is bijective: A = ℝe ⊕ V by ⟨1⟩2, and dim V = 1 + dim W = m.
- Norm: ‖F_0(a,ξ)‖ ∈ [(1−13γ), (1+γ)]·(|a| + |ξ|), and |a| + |ξ| is exactly the S_m norm.
- Product: F_0(x)F_0(y) − F_0(x∘y) = B(Uξ, Uη) with B(v,v') = vv' − g(v,v')e, because every
  product involving e is exact. B is symmetric bilinear. ‖B(v,v)‖ ≤ 6200h‖v‖² ≤ 0.63γ·q(v) ≤ 2γ·q(v).
  Polarization with q(v ± v') summing to 4 gives ‖B(v,v')‖ ≤ 2γ√(q(v)q(v')) = 2γ|ξ||η|
  ≤ 2γ‖x‖‖y‖.
- So all three dictionary conditions hold with δ = 13γ = 130000h, independently of m.
- Positivity is correctly not claimed; the dictionary does not require it.

**Numerics** (python3/numpy; scripts in the session scratchpad, not committed):
- *Algebraic identities.* I checked every identity the proof uses in a random 7-dimensional
  commutative algebra with exact unit and arbitrary s, z, w, a, b (not near-idempotent): C_z as
  the linear coefficient, the S³−S identity, the quadratic coefficient, the first commutator on s,
  F(w)s, the coordinate identity, and the test identity for σ = ±1. All residuals are ≤ 5e-14.
- *End-to-end.* I took exact S_m (m = 1, 2, 5, 20, 60) with the norm |a| + |v| and product
  x∘y + t·P(x,y), where P is random and symmetric, P(e,·) = 0, and its bilinear norm is ≤ 1;
  t = 1e-5 and 1e-7. With p = (e+f₁)/2:
  - The radius-1/8 Riesz projections have dimensions (1, m−1, 1).
  - Computing s, λ and q as in the node, sup |q(v)/‖v‖² − 1|/t ≤ 0.58 and
    sup |‖ae+v‖/(|a|+√q(v)) − 1|/t ≤ 0.29 over 400 samples.
  - These are O(t), with no growth in m (they shrink, as random perturbations average out), far
    inside γ = 10^4 h.
- These checks are consistent with the proof; they do not replace it.
