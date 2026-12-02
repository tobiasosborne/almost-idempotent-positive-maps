# Review of t2-approx-hurwitz — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (xhigh). Prover: GPT-6.2 Astra.

## Gaps

None found. Every step is true as written, every inequality chain closes with large slack, and
the hypotheses are exactly what t2-effective provides before ⟨2⟩2, without using any dimension
bound. The node is therefore a valid replacement for the citation of Adams in t2-effective ⟨2⟩2.

## Nits

1. **Statement, second hypothesis: source.** The bound ‖B(x,y)‖ ≤ (2(1+h)+1200s)‖x‖‖y‖ needs
   ‖xy‖ ≤ (1+h)‖x‖‖y‖ in the working algebra A (product axiom of the dictionary's norm-only
   class, A having defect h after t2-class-unit) together with ‖B(x,y)−2xy‖ ≤ 1200s. Only the
   second is "the estimate preceding (5)". Cite both. Also say that (5) is stated for ambient unit
   x,y, and the displayed third hypothesis follows by bilinearity (homogeneity).
2. **Remark, arithmetic.** 20·R·D·ε ≤ 20·10^311·4·10^324·10^-1105 = 8·10^-469, not 8·10^-468.
   The stated bound is still a valid (weaker) upper bound. Fix the exponent.
3. **⟨1⟩5, induction.** Say explicitly that J₂, J₃ restricted to the invariant complement are
   still skew, orthogonal and anticommuting, which is what lets the construction repeat.
4. **Odd n (clarity, not a defect).** For odd n ≥ 3, ⟨1⟩3⟨2⟩2 produces an invertible skew S on
   an odd-dimensional space, which is impossible. So the hypotheses are already inconsistent
   there, and ⟨1⟩5 at n = 3 reasons about operators that cannot exist. The logic is correct (a
   contradiction is derived either way). One sentence would stop a reader from suspecting an error.
5. **Integration into t2-effective.** (a) Replace the whole text of ⟨2⟩2, including its own
   identification by the inverse of B(x₁,·), with a citation of this node. Remove "Adams Thm. 1.1"
   from the dependency line of t2-effective and from dag.md. (b) Downstream, ⟨1⟩3⟨2⟩1 uses only
   j ≤ n ≤ 8: the bound 99u+12d' ≤ 14d', the test 14·100⁷u+u < 1/2, and λ = 10^18 u
   (√8·100⁸ ≈ 2.8·10^16). The value set {1,2,4,8} is then recovered independently by HOS 2.2.6.
   ⟨1⟩3⟨2⟩2 (octonion exclusion) and ⟨1⟩5⟨2⟩2 (dimension 3+3·dim K) use only the outputs of
   ⟨1⟩3, so nothing the Adams step supplied is lost.

## Checked

- **⟨1⟩1.** Conversion factor √(1+l)/(1−l), bilinear norm about 2 < 5. Coefficient
  201l·√(1+l)/(1−l)^{3/2} ≤ 1000l. B(w,y) = B(y,B(y,x)) by symmetry, so |B(w,y)−x| ≤ 1000l.
  The three-term chain gives 51000l ≤ 10^5 l = u. u = 10^61 t ≤ 10^-49.
- **⟨1⟩2.** O = T(T*T)^{-1/2} is unitary V → Z. A(e₁) = (T*T)^{1/2}, and |√r−1| ≤ |r−1| ≤ u.
  The polarization difference is A(a)*A(b)+A(b)*A(a), bounded by 2u. Skew: 2u + 2·2·u = 6u.
  Anticommutation: 2u + 2·(6u·2) = 26u.
- **⟨1⟩3.** ‖X−A_j‖ ≤ 3u. {X,J_i}: 26u + 2·2·100^i u + 6u ≤ 32u + 4d', since i < j.
  P_i is a contraction and a projection onto the operators anticommuting with J_i (JYJ = Y on that
  set, −Y on the commutant). It preserves skewness. P_iP_k = P_kP_i uses J_iJ_k = −J_kJ_i. The
  product lands in the intersection of the ranges. P_i(X)−X = J_i{X,J_i}/2. Telescoping gives
  35u + 4d' ≤ 5d', with d' ≥ 100u. Polar step: S*S = −S² commutes with S and with every J_i, so
  J_j = SF^{-1} is orthogonal, skew and anticommuting. 10d'+u ≤ 100^j u, and
  (5·10^6+1)·10^-49 < 1/2.
- **⟨1⟩4.** K* = (−1)³(−1)³K = K and K² = KK* = I. AK + KA has norm ≤ 3δ, with
  δ = (26+4·10^8)u ≈ 4·10^-41. The identity 2P_σA v = σ{K,A}v for Kv = σv holds. Lower bound:
  √(1−u) − 3δ/2 > 1/2. Injective linear map W → V_{−σ}, so n−4 ≤ dim V_{−σ} ≤ n/2. This also
  covers dim V_σ = n/2. Sharp at n = 8.
- **⟨1⟩5.** C*D ∈ {±J₂, ±J₃, ±J₂J₃}, all skew, so ⟨Cz,Dz⟩ = 0. J₂ and J₃ permute
  {z, J₂z, J₃z, J₂J₃z} up to sign. The complement is invariant.
- **QED and small cases.** n = 1, 2 allowed. n = 3, 5, 6, 7 are excluded (4 ∤ n). n = 4, 8 allowed.
- **Non-circularity.** t2-effective ⟨1⟩2 preamble and ⟨2⟩1 state that no dimension bound is used.
- **Threshold.** D ≈ 3.84·10^324 < 4·10^324. t ≤ 10^-110 holds, so ε_* = 10^-1105 is unchanged.

## Summary

The argument is a correct, quantitative, topology-free Hurwitz-type count. It corrects three
multipliers to an exact anticommuting skew orthogonal family, then bounds n−4 ≤ n/2 with the
involution K and gets 4 | n from the invariant four-planes. All constants are explicit and
dimension-free, and they fit inside the existing threshold. Accept. The nits are presentational,
plus one exponent in the remark.
