# Review of t2-effective, part 2 (explore/effective-A2.md, scratch/effective-A2/) — round 1
Verdict: ACCEPT

Scope: part 2 only. As instructed, the reduction of explore/effective-A.md §§1–7 is taken as given.
That covers the relator bound d = 10^7 s, letter norms ≤ 2, Jordan defect h ≤ s, the sufficiency of
‖W_{bb'}‖ ≤ Ms, the 231² expansion and the formula for ε_0. "Accept" therefore means: the three new
claims of part 2 are correct *conditional on part 1*. The note itself says this, in §3 and in the dag row.

## Gaps

None found.

## Nits

1. **Relation to the M of effective-A §7 (§1, "Search and independent verification").** The note
   calls its search "a finite subset of the rational ideal search of effective-A §7" and says that
   "the reported M is the cost bound for this certificate choice". Neither statement is accurate.
   The rows here are the polarized Jordan identity (1), evaluated with substitution through the exact
   table. The cost accounting (N_X, E_X, residual charges) is new. It is not the
   `j(P,V)`-times-monomials enumeration of §7 with its costs 10^7 and N(P)^3 N(V). This costs
   nothing mathematically: downstream, effective-A §7 ("Quantitative column bound") and §6 use M
   only through ‖W_{bb'}‖ ≤ Ms on basis pairs, and that is exactly what part 2 proves with M = 1000C.
   Fix: say so in one sentence, drop "finite subset", and (in part 1) define M as "any constant with
   ‖W_{bb'}‖ ≤ Ms" rather than as the output of the deterministic enumeration.
2. **Seeds are justified only in the text.** verify.py hard-codes the seed classes (10^14 or 0) in
   `build_table`. I matched them to items 1–3 by hand (see Checked). A comment in `build_table` that
   names, for each branch, the item and the relator used would make the verifier self-documenting.
   `key` inside `build_table` is unused.
3. **Wording in "Certificate setup".** "…except that it uses this last expression also for
   b_{0n}(1)" means that the *column formula* (not V) uses m(V_{b01(1)}, V_{b1n(1)}) at v = 1, while
   V uses T. Say this explicitly. It is the distinction that the "restoration" step later pays for.
4. **Coverage paragraph.** Say that the subframe is padded to five old vertices when fewer are
   involved (the code pads with the smallest unused indices), and that sorting keeps the anchors at
   positions 0 and 1. That is why the local representatives V are the same words.
5. **§2 lower bound.** "n1-spectral gives ‖Φr‖ ≥ (1−4η)‖r‖" combines the dictionary bound
   ‖P−Φ‖_sa ≤ (3/2)((1−4η)^{-1/2}−1) with the elementary estimate ≤ 4η for η ≤ 1/16 (as in the
   preamble of n1-holes). Cite it that way.
6. **albert.py** asserts only |g[0,2,7]| = 1/27. The claim ‖G‖ = 1/27 also needs G to have no other
   entries, which the printed output shows but the script does not assert. Add `assert len(g)==2`
   and a check that G∘G = (1/729)(e_1+e_3).
7. **Citation.** Cite McCrimmon by its bibliographic data (*A Taste of Jordan Algebras*, Universitext,
   Springer 2004), with Def. B.5.2 (p. 469), Thm. B.5.3 (p. 470) and §B.5.2 (pp. 471–473), plus the
   local file. The link to a copy on a course web server should at most be secondary.
8. **Slack (observation, no change needed).** In §2 the upper bound is 324·2^8·100^8·2·10^{-35}
   ≈ 1.7·10^{-14}, against a lower bound of 1/100. So η_1, γ could be taken far larger; for example,
   √η + γ < 2·10^{-22} suffices. This does not affect ε_* or η_*, which are dominated by N2.
9. **Process.** When this is promoted to nodes, the Albert lemma should replace step ⟨1⟩1 of
   t3-no-albert as a Lamport-structured proof (rule 3). Its ⟨1⟩2 and QED carry over verbatim with
   δ_1 = γ/8.

## Checked

**(1) Certificate search for the whole-column constant M.**
- Ran `python3 scratch/effective-A2/verify.py | diff - output.txt`: identical, 3.3 s, Python
  integers and `Fraction` only.
- Rebuilt `search.cpp` (g++ -O3, C++17) and regenerated all nine certificate files from `tables.py`
  with pipefail. All nine are byte-identical to `cert/*.txt`, and each run reports `remaining=0`.
- **The table checked independently.** I built H_{n+1}(K) as real 4(n+1)×4(n+1) matrices, with
  K ⊂ ℍ through the left-regular representation (1, i, j, k = ij). I formed the anticommutators of
  all basis pairs and decomposed them. For all 24 presentations (n = 3..10, dim K = 1, 2, 4) the
  result equals verify.py's `tab`; for example, 26,796 pairs at n = 10 over ℍ. The quaternion sign
  rule in `times` and the cyclic table in `tables.py` are both correct.
- **The replay checked independently.** I wrote my own replay from the text of §1, using the matrix
  table above, my own seed classification and my own cost recursion. Raw norm N = 4·N_X·N_Y, leaves
  128. Substitution cost 4(N_Y·E_X + 128‖v_X‖₁·E_Y). Residuals summed per unordered pair, charged
  with |coef| at inner nodes and kept signed at the root. Row bound 108·128⁴. Exact output must
  vanish, the target coefficient must be nonzero, every other charged pair must already be
  certified, and the result is rounded up. It reproduces exactly: 2,545 rows; per-presentation row
  counts 19/69/250/42/153/567/78/287/1080; the same per-presentation maxima;
  C = 44499666465214834958528692850966528; M = 1000C ≈ 4.45·10^37 < 10^38.
- **Soundness of one row.** Leaves are the actual target elements V_b, with norms 2, 16 and 128 at
  depths 0, 1 and 2, since ‖m‖ ≤ 4. Each tree equals V_{out} + Σ coef·D_{ij} + (error ≤ E·s). The
  six exact outputs cancel, so Σ_p c_p D_p equals the value of (1) minus the tree errors. The
  polarization Σ_cyc[L_a, L_{bc}] = (1/16)Σ ε₁ε₂ε₃ J(ε₁a+ε₂b+ε₃c) gives
  (8/16)·27·128³·h on ‖v‖ ≤ 128, and three doublings give the factor 8: 108·128⁴·s. ✓.
  verify.py raises a KeyError if an uncertified pair is charged (including the target appearing at
  an inner node), asserts that the target is new, and asserts full coverage at the end. It checks
  exactly what the proof needs, apart from the seed classes (nit 2).
- **Seeds checked by hand.**
  - Old–old pairs: D = 2(u_b u_{b'} − u_{b∘b'}), so ≤ 2d.
  - q with old: D = 2qu_b. q–q: D = 2(q² − q).
  - T–T: 2(T² − e₀ − q). T with e₀ or q: twice the half-relators.
  - T with old b_{0i}(w): D = 0 exactly, because V_{b_{in}(w̄)} = m(V_{b_{0i}(w)}, T), including the
    sign convention for imaginary w (verify.py conservatively uses 10^14).
  - (b₀₁(1), b_{1n}(v)), v ≠ 1: D = 0 by definition.
  - T with old b supported away from 0 (item 3): I re-derived each step. The half-difference
    identity gives [L_v, L_{r²}] + 2[L_r, L_{rv}] ≤ 216h + 8h. The replacements cost 64d and 128d.
    |2a−1| = 1. Comparing r(zT) with z(rT) and T(rz) gives ‖zT‖ ≤ 16d + 4(224h + 192d), so the
    doubled value is ≈ 1.6·10^10 s ≤ 10^14 s.
  - Item 3 uses only the relators e₀u_b, qu_b, e₀T − T/2 and qT − T/2, not (g+q)T − T. It is
    therefore valid inside a subframe.
- **Coverage for ranks 6–10.** A pair containing a column element involves at most three old
  vertices besides {0, 1}. Sorted restriction keeps 0 and 1 fixed, so the local V's are the same
  target words and the residual is the same element. verify.py asserts that the restricted exact
  product equals the rank-5 table. 24 = 8 ranks × 3 fields.
- **Translation to M.** I checked the column formula of effective-A §6 on basis elements. For i > 0,
  b_{in}(v) ↦ m(V_{b_{0i}(v̄)}, T), since m(b_{in}(v), b_{0n}(1)) = b_{0i}(v̄). For b_{0n}(v), the
  formula gives m(V_{b01(1)}, m(V_{b01(v̄)}, T)), since (b_{0n}(v) ⋄ b₀₁) ⋄ b_{0n} = b₀₁(v̄). It
  agrees with V except at v = 1, where the difference is D(b₀₁(1), b_{1n}(1)) ≤ Cs. Then
  ‖W_{bb'}‖ ≤ (512 + 2 + 1/2)Cs < 1000Cs. ✓.

**(2) Effective Albert exclusion.**
- **Source.** In McCrimmon, refs/mccrimmon-taste/book.pdf (SHA-256 matches the note), Def. B.5.2 on
  p. 469 (PDF p. 496) defines G₈ = H₈(x,y,z) − H₈(y,x,z), with
  H₈ = {U_xU_y z, z, {x,y}} − U_xU_yU_z({x,y}).
  - Thm. B.5.3 on p. 470 says that G₈ vanishes in special algebras: H₈ reduces to the symmetric
    8-tad {x,y,z,y,x,z,x,y}.
  - §B.5.2, pp. 471–473, makes the substitution (1′): x = e₁ − e₃, y = a[12] + b[13] + c[23],
    z = 1[12] + 1[23]. It obtains E₁₃G₈ = 2[a,b,c][13] ≠ 0 on p. 473 (checked on the rendered page;
    the text layer drops the "≠").
  - The note translates this into linear Jordan products correctly: U_x y = 2x(xy) − x²y,
    {x,y} = 2xy, and {a,b,c} = 2(a(bc) + c(ab) − b(ac)), which becomes abc + cba in an associative
    envelope.
- **Speciality.** A sympy check with noncommuting symbols gives H = xyzyxzxy + yxzxyzyx and G = 0.
  Numerically, G is about 10^{-16} on random normalized complex Hermitian 2×2 to 8×8 triples, while
  H is about 10^{-1}.
- **Coefficient sum.** 2(6·3²·2 + 3³·2) = 324 for the formal bracketed expansion; G is homogeneous
  of degree 8. ✓.
- **Witness.** albert.py reproduces its saved output.
  - Its Cayley–Dickson table is alternative and normed (300 random integer tests), with
    (ij)ℓ − i(jℓ) = 2kℓ, k = ij = e₃ and kℓ = e₇.
  - Independently, I used Fano-plane octonions (also tested alternative and normed) with a = e₁,
    b = e₂, c = e₃ and exact rationals. The full G has only the entries ∓e₆/27 at positions 13 and
    31, which equals (2[a,b,c]/108)[13] with [a,b,c] = −2e₆, and G∘G = (1/729)(e₁ + e₃). So
    ‖G‖ = 1/27 in any octonion convention. The inputs are contractions by the triangle inequality.
- **Transfer.** Every line re-derived.
  - |z|_Φ is a seminorm, |cz|_Φ ≤ ‖c‖·|z|_Φ, and |z|_Φ ≤ ‖z‖.
  - Right multiplication: with Y = (1 − h'²)^{-1} and ‖h'‖ ≤ 1/2, we have I ≤ ΦY ≤ (1 + (4/3)‖Φh'²‖)I.
    The normalized map is positive and unital. Kadison at Y^{-1/2}bY^{-1/2}, followed by congruence,
    gives Φ(b(1−h'²)b) ≥ Φb (ΦY)^{-1} Φb. Hence Φ(bh'²b) ≤ Z_b + (4/3)‖Φh'²‖.
  - Applying Φ with n1-holes Step 1 (‖ΦZ_b‖ ≤ 9η, b a range contraction) and replacing Φ² by Φ
    (cost η/4) gives 37η ≤ 40η after rescaling.
  - So |b∘h'|_Φ ≤ 1.08|h'|_Φ + 3.2√η‖h'‖, within (3).
  - (4) is n1-holes QED (s_ω(h) ≤ 12√η) taken as a supremum over ρ.
  - The recursion: B_v and B_{w'} are hermitian range contractions (‖u‖ ≤ 2 and degree ≥ 1), and
    ‖E‖, ‖E'‖ ≤ 2. The terms are 2e_{w'} + 20√η, 2e_v + 20√η, e_v + e_{w'} (left multiplication by
    E and E') and 12√η + 2^{-k}γ. That is (5). The induction 6·100^{k−1} + 52 ≤ 100^k holds.
  - Σc_w A_w = G(u(x)/2, …) = 0 in B(H)_sa, and Σc_w B_w = 2^{-8}u(G). That is (6).
- **Contradiction.** The lower bound is |u(G)|_Φ ≥ ‖Φu(G)‖ ≥ (1−4η)/54 > 10^{-2}. The upper bound
  is 324·256·10^{16}·2·10^{-35} ≈ 1.7·10^{-14} < 10^{-12}. ✓.
- **Inclusions.** Non-unital: (2) places no condition on u(1_F). Restriction to a summand through
  the isometric i(x) = (x, 0) is fine. In the reverse direction, δ(1−δ)^{-3} ≤ γ for δ ≤ γ/8. With
  η_1 = 10^{-70} < 1/16 and δ_1 = 1.25·10^{-36} ≤ 1/2, the hypotheses of t3-no-albert are met.
- **Comparison with accepted t3-no-albert.** Part 2 replaces its non-effective step ⟨1⟩1
  (ultraproduct, Effros–Størmer Thm 1.4(1), HOS 2.8.5) with a quantitative s-identity argument that
  uses only accepted inputs (n1-holes Step 1 and QED, n1-spectral, Kadison). It keeps ⟨1⟩2 and the
  QED unchanged (δ_1 = γ/8). The two are consistent, and the new proof is independent of the old one.

**(3) Assembly.**
- R = 4096·10^{300003} < 10^{300007}.
- D = 2·10^{11}(1 + 192R) ≈ 1.6·10^{300020} < 10^{300021}.
- τ = t_B/2 = ½·10^{-600010}, since t_B = 10^{-4}/K₀² < t_C = 10^{-320}.
- M + 1 < 10^{38}.
- Hence ε_0 > 10^{-600121}/(20·10^{300066}) > 10^{-1200200}.
- For N3, the five terms are:
  - 1/16;
  - ε_*/485 ≈ 2.1·10^{-1200203};
  - 10^{-70};
  - δ_1/(485R_B) ≈ 6·10^{-300046};
  - 10^{-12}/(5 + 485R_B) ≈ 5·10^{-300022}.
- All five are ≥ 10^{-1200203}, and the minimum comes from ε_*/485. Shrinking η_* keeps the
  t3-theorem conclusion valid: the slope condition 2/√η_* ≥ C_loc only improves, and the
  coefficient C_loc = 200000√(5 + 485R_B) is unchanged.
- Both radii remain conditional on part 1, as the note states.

(My check scripts were kept in the session scratchpad, not in the repo. The table check, the
independent replay, the Fano-plane G₈ computation, the sympy reduction and the test of albert.py's
octonion table are each 20–80 lines of Python, as described above.)

## Note (orchestrator, after promotion)
This review read markdown drafts in explore/. The promoted node files (nodes/t2-effective.tex, nodes/t3-albert-effective.tex) were read in full by the extended end-to-end audit (audit/muse2.md, verdict SOUND); no second review round is needed.
