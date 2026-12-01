# Review of t2-effective, part 1 (explore/effective-A.md) — round 1
Verdict: ACCEPT

Scope. This round covers the compactness audit and Sections 1–7 of `explore/effective-A.md`, plus the formula
ε_* = 1e-110·τ/[20RD(M+1)]. M is taken from Part 2 (`explore/effective-A2.md`, reviewed separately). I checked
the document against the current text of `nodes/t2-uniformity.tex`, `t2-links.tex`, `t2-blocks.tex` and
`t2-assembly.tex` (after commit 2625df0).

## Gaps

None. I found no false step and no missing estimate. Every replacement closes with an explicit constant that
does not depend on dimension, rank or the number of blocks. The items below are corrections and housekeeping.

## Nits

1. **The Adams citation has no local copy (CLAUDE.md citation rule).** §2 cites Adams through an external URL;
   `refs/` has no copy. I fetched the scan and read the statement: J. F. Adams, *Vector fields on spheres*,
   Ann. of Math. 75 (1962) 603–632. Theorem 1.1 on p. 603 reads: "If ρ(n) is as defined above, then there do
   not exist ρ(n) linearly independent vector fields on S^{n−1}". Here n = (2a+1)2^b, b = c+4d, 0 ≤ c ≤ 3 and
   ρ(n) = 2^c + 8d. This is exactly what §2 uses: n−1 independent fields force n−1 < ρ(n), hence n ≤ ρ(n), hence
   n ∈ {1,2,4,8}. Fix: add `refs/adams-1962/` with a README row, cite "Theorem 1.1, p. 603", and drop the URL.
   §2 renames Adams' letters (a,c,d) as (u,b,a); say so or use his letters.
2. **Audit table, row "Uniformity Step 5".** The refined-diagonal contradiction is Step ⟨1⟩6 (with ⟨2⟩1) of
   `t2-uniformity`. Step ⟨1⟩5 (existence at the largest eligible size) was already effective: sizes are at most
   dim A, followed by C-reset. Relabel the row. The current `t2-assembly` Step 1 now also cites Stage 1 "for
   sufficiently small h"; that use is covered by the same row, and a cross-reference would help.
3. **Audit table, row "(U1)–(U5)", label "[Input]".** In the effective chain these limit statements are no longer
   invoked anywhere; every test that used them is replaced. "[Input]" suggests they are still assumed. Write "no
   longer used (true, accepted, but not needed)".
4. **§3, tensor correction, residual arithmetic.** The anticommutator residual of X₀ = skew(A_j) against J_i is
   bounded by 26u + 4d′. That bound omits the symmetrisation cost ‖X₀−A_j‖ ≤ 3u, which enters on both sides. A
   correct bound is ‖A_iA_j+A_jA_i‖ + 2·3u + 4d′ ≤ 32u + 4d′. The total becomes 3u + 6(32u+4d′)/2 = 99u + 12d′.
   This is still < 14d′ because d′ ≥ 100u, so the conclusion 100^j·u and λ = 1e18·u stand.
5. **Stale status text.** Several passages predate Part 2:
   - the header says "The certificate cost has not been evaluated";
   - the audit row for Blocks Steps 3–4 says "[Hard numerically] … not been evaluated";
   - the §6 paragraphs "[Hard for direct coordinate estimates]" ("It supplies no anchored extension in ranks four
     through eleven") and "[Sketch]" are superseded by the "[proved here]" reduction that follows them;
   - §7 says "The search has not been run", and its last paragraph says an evaluated exponent "is still
     missing".

   Part 2 now claims M < 10^38. Update these passages or mark them as history, so the document does not
   contradict itself.
6. **The numerical instantiation uses superseded B-reset constants.** §7 takes K₀ = 10^300003. The current
   accepted `t2-reset-bijective` gives K_max = 10^7 for every finite sum (t_B = 10^-18, R_B = 4096·10^7), and
   `t2-assembly` Step 1 now uses R = 10^311 and τ = 5·10^-321. The formula is monotone in K, so the old
   instantiation is still valid, only pessimistic. Using the boxed formula with M = 10^38 I computed:
   - old constants: log₁₀ ε_* = −1200186.41, so the dag's 10^-1200200 is valid;
   - current constants: log₁₀ ε_* = −1105.19, i.e. ε_* ≈ 6·10^-1106.

   Restate the instantiation with the current inputs. The η_* figure should be recomputed to match.
7. **Quaternionic spectral theorem not cited.** Two places use spectral decompositions of quaternionic Hermitian
   matrices without citing them. §5 "Old anchor" uses the spectral values of a, the cut c = 1_{[1/2,∞)}(a), and
   operator norm = max |eigenvalue|. §6 uses "every source contraction … has a maximizing rank-one
   eigenprojection". For K = ℍ cite Loring Cor. 2.6 or Wiegmann §5 (both in `refs/`), as `t2-blocks` Step 2
   does.
8. **The final paragraph's "these dominate all preliminary tolerances" should list them.** I list them under
   Checked; adding that list would make the formula self-verifying.
9. **Interface with Part 2.** Part 1 needs exactly ‖W_{bb′}‖ ≤ Ms for all b,b′ ∈ 𝓑_{n+1}, 3 ≤ n ≤ 10 and K ∈ {ℝ,ℂ,ℍ}.
   This must use only (a) relator bounds that §6–§7 actually prove for the evaluated letters, each ≤ 10^7 s with
   s = 10^50 t, and (b) the Jordan defect. `effective-A2` uses its own seeds (e.g. ‖zT‖ ≤ 16d + 4(224h+192d)) and
   its own cost bookkeeping, not the §7 step-3 rule. The Part 2 reviewer should check that every seed is derived
   at the moving anchors and evaluated letters of §7. This is not a Part 1 defect.
10. **One constant is loose and one convention is missing (harmless).**
    - §5, two vertices: "Q_i p is within 320s of p_i". The symbol rule gives ‖Q_iQ_{ij} − Q_i‖ ≤ s, hence ≤ 2s.
    - §2: the Euclidean norm |x|² is read off at i (coefficient a); the coefficient c at j differs by ≤ 4·10^4 s.
      State that one end is fixed per edge, as is done for the ordering of H.

## Checked

**Audit completeness.** I listed every compactness or ultraproduct use in the four nodes and matched each to its
replacement:

| Node and step | Replaced in |
|---|---|
| uniformity (U1)–(U5), Step ⟨1⟩4 limits, Step ⟨1⟩6 (Stage 1 by contradiction) | §4 Stage 1 |
| links Step 1 (F²−F = o(1), rounded projections exist) | §1, (3) |
| links Step 2 (finite-stage dimension equalities via U2) | §1 rank comparisons |
| links Step 4 (x² = ‖x‖²(p+q) in the limit) | §2, (4) |
| links Step 5 (transitivity via HOS 2.8.20) | §2, (5) |
| links Steps 6–7 and QED (H_l(K) via HOS 2.7.8/2.8.9; dimension transfer; offending triples and quadruples) | §2 (Adams) and §3 |
| blocks ⟨2⟩1–2 (spin limit, ultraproduct dimension test of the spectral ranges) | §5, two vertices |
| blocks ⟨2⟩3 (t2-bounded-dim compactness) | §5, three vertices |
| blocks Step 2 (rank-one cut, both cases of the partition) | §5, old anchor |
| blocks Step 3 ("H_{l+1}(K) by compactness of the fixed matrix unit ball", γ_g in the exact limit) | §7 |
| blocks Step 4 (limit F = γ_g) | §6, §7 |
| blocks Step 5 (products on a varying source; discarded old part) | §6 reduction, §7 |
| blocks Step 6 and QED (isometry by successive squares, U2) | §6 conditional norm test |
| assembly Step 2 (merge threshold by contradiction) | §4 Assembly |

Steps already effective: uniformity Steps 2, 3 (the rank constancy is a continuity argument, not compactness)
and 5; links Steps 3 and 8; the blocks closing B-resets; assembly Steps 1 (apart from Stage 1), 3 and QED.

The inputs carry explicit thresholds:
- `t2-peirce`: s ≤ 10^-14, ‖p‖ ≤ 2.
- `t2-rank2`: h = ε+δ ≤ 10^-14, approximate idempotent allowed, dim Q₀ = dim Q₁ = 1.
- `t2-idempotent`: ε ≤ 1/4.
- `t2-class-unit`: ε ≤ 1/8.
- `t2-reset-linf`: δ ≤ 10^-320, no target-defect hypothesis.
- `t2-reset-bijective`: δ ≤ 10^-4/K², no target-defect hypothesis. Its Haar average over a compact convex set is
  an existence step, not a threshold.

No compactness use is missing from the table; the only fault is the step label (nit 2).

**§1, dimension identities.** Line by line:
- ‖T_X‖ ≤ 2, ‖f(T_X)‖ ≤ 56t.
- ‖Q_X − g(T_X)‖ ≤ 27·10^5 bh + 27d ≤ 4·10^6 t (uniformity Step 4 plus the 3d multiplier change); exact for ∅
  and [r].
- (1) from the half-difference of J(p±z) minus J(z).
- (2) using |2a−1| = 1 and 2·8‖pz−az‖.
- ‖[T_i,T_j]‖ ≤ 100t.
- Resolvent commutators: 2500²·100t/8 ≤ 10^8 t.
- The 27 products sum to I, each of norm < 320³ < 4·10^7, and ‖(T_i−a_i)V‖ < 10^14 t.
- Discarded terms: f(A) ≥ 3/2 for A ∈ {3/2,2,5/2,3}, divided difference ≤ 54 ≤ 60, ‖V‖ < 10^17 t.
- Retained symbols lie in {0,1}; ‖F²−F‖ ≤ 27·272·10^17 t < 10^22 t.
- H is a projection since (2F−I)² = I+X, and ‖H−F‖ ≤ ½(2‖F‖+1)·2‖X‖ ≤ 10^25 t.
- Letter errors ≤ 10^33 t; the rule gives ≤ 27·20·(1+320+320²)·10^33 t ≈ 5.6·10^40 t ≤ s.
- Rank-comparison rows: the symbols are disjoint indicators summing to the target on the retained grid
  (A ≤ 1). Composition blocks P_iPP_j − δ_ijP_j and PΣP_iP − P have zero symbol, with coefficient sums 2 and 4.
- The listed auxiliary words (T_i−½)H_ij, T_kH_ij, (I−Q_{S∪T})Q_S, Q_TQ_S, T_TQ_S and (I−Q_{S∪T})H_{S,T} all
  have zero symbol.
- Empty and full sets are exact.

**§2, link squares, transitivity and link dimensions.**
- ‖[L_r,L_x]‖ ≤ 36t+32s and ‖ry−y‖ ≤ 70s.
- Quadratic coefficient ≤ 9h (≤ 35h as claimed).
- ‖(T²−T)y‖ ≤ 110s, ‖Ty−Q_iy‖ ≤ 230s, ‖y−ap−cq‖ ≤ 530s.
- The [L_x,L_y]p computation gives |a−c|/4 ≤ ~8.6·10^3 s.
- ‖y−ar‖ ≤ 10^5 s; a < 0 is excluded by the square-sum axiom.
- (4) with l = 10^6 s.
- Triangles: ‖(T_i−½)z‖ ≤ 54s, ‖F_{ik}z−z‖ ≤ 540s, ‖B−2xy‖ ≤ 1200s.
- The [L_y,L_{x²}]+2[L_x,L_{xy}] identity applied to p_k gives ‖4x(xy)−y‖ ≤ 100l, hence (5) ≤ 200l. Both
  directions hold by relabelling, so transitivity and equal dimensions around a triangle follow.
- The tangent-field construction is correct (independence from the absence of zero divisors; projection to v^⊥).
- The Adams bound gives n ∈ {1,2,4,8} (statement verified, nit 1).

**§3, triangle coordinates and the octonion exclusion.**
- The Euclidean displayed estimate ≤ 1000l; ||B(x,y)|²−1| ≤ 51·1000l ≤ u. B(w,y) = B(y,w) uses the fixed H-ordering
  and commutativity.
- From (e_i ± e_j)/√2: ‖A_i*A_j+A_j*A_i‖ ≤ 2u; ‖A_j+A_j*‖ ≤ 6u; ‖A_iA_j+A_jA_i‖ ≤ 26u.
- The maps X ↦ (X+J_iXJ_i)/2 are idempotent, commuting contractions that impose anticommutation and commute with
  taking the skew part. The polar factor of a skew S anticommuting with the earlier J_i is skew, orthogonal and
  still anticommuting. |m(a,v)| = |a||v|.
- (Z,·) has a unit, and D_z + D_z* = 2⟨z,1⟩I gives the quadratic equation and left and right alternativity, with
  inverse (2⟨z,1⟩1−z)/|z|². HOS 2.2.6 checked in refs/hos: "Any quadratic, alternative real division algebra is
  isomorphic to either ℝ, ℂ, ℍ or 𝕆." The norm is preserved.
- Reverse products are within 2000l + 2λ of L_ā and R_b̄. Doubled H₃(K) products give ab at 13, āc at 23 and cb̄
  at 12.
- Fourth vertex: ‖ac‖ ≤ 150s; the full polarisation of J (sum over signs divided by 16) gives
  ‖[L_c,L_a]‖ ≤ 3000s, so (6) ≤ ~7·10^4 s ≪ λ.
- The chain D′, M′, N′ yields 10λ, 18λ, 36λ, 108λ and an associator ≤ 432λ via the onto map c ↦ N₀⁻¹N_c1 with
  lower norm ≥ 1/4.
- Cayley–Dickson: (ij)ℓ − i(jℓ) = 2kℓ.

**§4, norm test (7), Stage 1 and the merge.**
- (7): HOS 3.2.4 checked (C(a) ≅ C(Sp a) isometrically). Contractions are convex combinations of symmetries,
  giving (1−v)‖w(z)‖² ≤ ‖w(1)‖+β. The lower bound needs only a norm-one projection f with xf = ±f.
- Stage 1:
  - w(a,b) = v₀(a−a_ie_i) + a_iu′ + bu is unital; ‖u²−u‖ ≤ 4t, ‖Tu−u‖ ≤ 2s.
  - Computing T(zu) both ways gives ‖v₀(a)u − a_iu‖ ≤ 500s.
  - The quadratic expansion gives ≤ d + 2000s + 16t ≤ 2100s.
  - The atoms (p_k, u, u′) all have norm ≥ 1/2; error ≤ 10^4 s.
- Merge:
  - ‖ab‖ ≤ 2(36t+16s)+4s ≤ 110s.
  - Product error < 1000s; lower bound 1/640; error ≤ 10^6 s.
  - Bijective because Σ E_ij = 0 across components.

**§5, initial blocks and the old anchor.**
- Two vertices:
  - ‖Q_Sp_i − p_i‖ ≤ 5d + 8·10^6 t ≤ s and ‖p²−p‖_C ≤ 30s.
  - L_p^C is within 3t+2s of T_i on C, and g within 13(3t+2s).
  - The Riesz one-projection is within 4·10^6·31s of g(L_p^C), and ‖Q₁^C − Q_i|_C‖ < 10^9 s.
  - Rank ≤ 1 by injectivity of Q_i. Rank ≥ 1 because Q₁^Cp ≈ Q_ip ≈ p_i.
  - L_{p′}^C = I − L_p^C exactly, giving the zero cluster.
  - `t2-rank2` hypotheses hold with h = 31s, so the error is ≤ 130000·31s < 5·10^6 s, with parameter
    1 + dim E_ij.
- Three vertices:
  - U_{e_i} = 2L_{e_i}²−L_{e_i}, 4L_{e_i}L_{e_j}, ‖G‖ ≤ 48, ‖w−G‖ ≤ 48s.
  - The 36-pair table defect ≤ 5760λ; the corner defect ≤ 10^4 λ.
  - Component recovery uses disjoint support symbols (Q_iH_jk, H_ijH_ik etc. have zero symbol), giving
    ‖w(X)‖ ≥ 1/3840.
  - Error ≤ 10^8 λ; dimension 3+3k.
- Old anchor:
  - ‖a²−a‖ ≤ 40s, ‖c−a‖ ≤ 80s, c ≠ 0.
  - ‖αMx−T_iαx‖ ≤ 200s, the M² comparison ≤ 600s, ‖αg(M)−Q_iα‖ ≤ 2000s.
  - g(L_c) = U_c, so rank c = 1.

**§6.**
- The formula matches `t2-blocks` (eq:t2-blocks-column), with norm ≤ 320·276 < 10^5.
- Conditional norm test: the quaternionic Householder reflection z with zfz = f₀ exists, and f₀ = 2z∘(z∘f) − f
  (both verified numerically). ‖w(f)‖ ≥ ~1/9 ≥ 1/12 since v ≤ t. Error ≤ 12β + t ≤ 16(β+t).
- Reduction to the local tests:
  - ‖α(c)−p‖ ≤ 170s, ‖kt₀‖ ≤ 3·10^4 s, ‖d_gt₀−t₀‖ ≤ 4·10^4 s, ‖d_g²−d_g‖ ≤ 1000s.
  - The generalised commutator bound has constants 126h, 8000s and 64.
  - The two-step residual bound ≤ 3.5·10^12 s; |w(Z)−Z_*| ≤ 10^15 s.
  - ‖α(y)w(Z)‖ ≤ 1.33·10^18 s.
  - y = x − f′xf′ satisfies g′y = yg′ = 0 and y∘Z = 0 exactly.
  - z and a are supported on span(e₁, e₂, column vector); ranks 3 ≤ n ≤ 10.
  - Nine bilinear pieces give 9β_loc + 10^20 s.

**§7 (soundness of ‖W_{bb′}‖ ≤ Ms given a certificate, and the formula).**
- Relator bounds at the evaluated letters: 5t, 440s, d, l+170s, ≤ 350s, s, 4·10^4 s, all ≤ 10^7 s.
- e_kT = 0 for k ≥ 2 follows from the Peirce rules (A₀(e′) ⊂ A₀(e_k)).
- Exact implication: checked against HOS 2.8.9 (stated for any unital Jordan algebra), 2.8.10 (the star links t_i
  are arbitrary), 2.8.11–15, (2.89) and 2.8.18. The coordinate map φ is well defined, equal on all ordered old
  edges via U_{u(σ)+q}, and satisfies φ(ā) = φ(a)*, φ(1) = 1, φ(ab) = φ(a)φ(b). G_n equals the entrywise
  homomorphism: verified numerically that Z_b = z⋄t′ and Z_p = s′⋄(a⋄t′) in H₅(ℍ).
- Termination argument (ideal = span of rows; Jordan identity linearised over ℚ; injectivity into the real
  extension) is correct. The cost rules are sound: N(UV) = 2N(U)N(V), ‖j(P,V)‖ ≤ hN(P)³N(V).
- 231 = dim H₁₁(ℍ); coordinates ≤ 1; β_loc ≤ (231²M + 10^21)s; β_whole ≤ 10^23(M+1)s.

**The formula for ε_*.** With h = 20ε: t = RDh ≤ 10^-110 τ/(M+1), s = 10^50 t, l = 10^56 t, u = 10^61 t,
λ = 10^79 t. Every threshold used holds:
- t ≤ 10^-110.
- bh, Dh ≤ 10^-14.
- Peirce/rank2 parameter 31s ≤ 10^-14.
- Binomial series: 4‖F²−F‖ ≤ 1/2.
- 14·100^7 u + u < 1/2 and 432λ < 1.
- 10^4 s, 10^6 s, 5·10^6 s, 10^8 λ < τ.
- 1 − t − 2000s > 0.
- β + v ≤ 10^-3 and 16(β_whole + t) ≤ 1.6·10^-36 τ < τ.
- Merge and extension inputs < τ ≤ t_B/2.
- 4t < t_B and ε ≤ 1/8.
- The `t2-assembly` QED list holds: Rh ≤ 1/4, h+8Rh ≤ 1, 130000Dh < τ, RDh < τ, 2(R_Bh+ε) < t_B.

**Numerics** (python3/numpy, scratchpad):
- The five polarisation identities used — (1), the quadratic coefficient, [L_y,L_{x²}]+2[L_x,L_{xy}], and the
  16-term full polarisation — hold to 1e-13 in a random commutative nonassociative algebra.
- Column moves in H₅(ℍ) are exact.
- The quaternionic reflection and the f₀ identity hold.
- Octonion associator (ij)ℓ − i(jℓ) = 2kℓ.
- The §3 correction procedure on perturbed octonion left multipliers: actual cost/(100^j u) ≤ 0.006, final
  anticommutators ~1e-14.
- ε_* = 10^-1200186.4 (old constants), 10^-1105.2 (current constants), with M = 10^38.

## Note (orchestrator, after promotion)
This review read markdown drafts in explore/. The promoted node files (nodes/t2-effective.tex, nodes/t3-albert-effective.tex) were read in full by the extended end-to-end audit (audit/muse2.md, verdict SOUND); no second review round is needed.
