# Review of n1-weighted-kadison — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (the prover was GPT-6.2 Astra). I read NORTHSTAR.md, CLAUDE.md,
dictionary.tex, nodes/n1-spectral.tex (accepted), this node, its consumer nodes/n1-holes.tex,
the dag row and plan ⟨1⟩2⟨2⟩2.

## Gaps
None. Every step is true as stated. Each justification is enough for a reader who knows the
dictionary and n1-spectral. The only inequality used for positive maps is Kadison's inequality on
hermitian operators. All constants are scalars, independent of dimension. The statement matches
the dag row (`|ω(b∘z)| ≲ ‖Pz‖ + √η ω(z²)^{1/2} + η‖z‖`) and gives explicit constants. It also
states the sharper `‖Φz‖` form that n1-holes uses.

## Nits
1. **Step ⟨1⟩2, positivity of ω.** "Kadison gives D(x,x) ≥ 0" also needs ω = ρΦ to be a positive
   functional, because D(x,x) = ω(Φ(x²) − (Φx)²) is ω applied to a positive operator. This holds
   because Φ is positive and ρ is a state. Say so in a clause.
2. **QED, the bound ‖Φb‖ ≤ 1.** The bound |ω(Φb∘Φz)| ≤ ‖Φz‖ uses ‖Φb∘Φz‖ ≤ ‖Φb‖‖Φz‖ and
   ‖Φb‖ ≤ ‖Φ‖_sa‖b‖ ≤ 1 (n1-spectral step ⟨1⟩2 or the dictionary entry on map norms). The QED
   should name this. It should also name step ⟨1⟩1 for the η‖z‖ term:
   |(ω−ωΦ)(b∘z)| = |ρ(Φ−Φ²)(b∘z)| ≤ η‖b∘z‖ ≤ η‖z‖.
3. **Step ⟨1⟩2, where the scalar 3√η comes from.** Write the chain out once:
   |D(b,z)| ≤ D(b,b)^{1/2}D(z,z)^{1/2} ≤ (9η)^{1/2}(ω(z²)+η‖z‖²)^{1/2}. Then the QED's
   "√(a+c) ≤ √a+√c" yields 3√η ω(z²)^{1/2} + 3η‖z‖. Together with the η‖z‖ from the first term,
   this gives the 4η‖z‖ of the statement. I checked it, and it is correct.
4. **Notation.** Three nodes use δ = ‖P−Φ‖_sa: this one, n1-holes and n1-jordan. n1-spectral calls
   the same quantity r, and n1-holes also uses r for a range contraction. A dictionary entry for
   this quantity (CLAUDE.md rule 1), or one consistent symbol, would remove the clash.

## Checked
- Step ⟨1⟩1: 3/2((1−4η)^{-1/2}−1) = 6η/(s(1+s)) with s = √(1−4η). This is ≤ 3.72η at η = 1/16,
  so δ ≤ 4η. ‖Φb−b‖ = ‖(Φ−P)b‖ ≤ δ uses Pb = b with b hermitian.
  ‖ωΦ−ω‖_sa = ‖ρ(Φ²−Φ)‖_sa ≤ η.
- Step ⟨1⟩2: D is a real symmetric bilinear form on B(H)_sa, because ∘ is commutative. Kadison is
  applied only to hermitian x, and positivity of ω then gives D(x,x) ≥ 0, so Cauchy–Schwarz
  holds. D(b,b) = [ωΦ(b²)−ω(b²)] + [ω(b²)−ω((Φb)²)] ≤ η + 2δ ≤ 9η, using
  b²−(Φb)² = b(b−Φb) + (b−Φb)Φb. D(z,z) ≤ ωΦ(z²) ≤ ω(z²) + η‖z‖².
- QED: ω(b∘z) = (ω−ωΦ)(b∘z) + D(b,z) + ω(Φb∘Φz) is an identity. The total is
  ‖Φz‖ + 3√η ω(z²)^{1/2} + 4η‖z‖, and ‖Φz‖ ≤ ‖Pz‖ + 4η‖z‖ gives 8η.
- No Schwarz inequality for non-hermitian operators or for products is used anywhere.
- Numerics: in the random-instance chain test described in reviews/n1-holes.md (six positive,
  non-CP maps; η between 5·10⁻³ and 4·10⁻²; 60 random tuples each; 5 random pure ρ per tuple),
  the largest value of (left side − right side) of the first inequality was −0.20. It was never
  violated. Here η was a numerically optimized lower bound on ‖Φ²−Φ‖, which makes the check
  stricter.
