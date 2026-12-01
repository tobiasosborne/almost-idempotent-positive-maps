# Constants review: structural Albert constant propagated (diff 2625df0..c4e3f88)

Reviewer: Claude Opus 5.5. One-pass diff review, not a full node review.
Scope: `git diff 2625df0 HEAD -- nodes/` (HEAD = c4e3f88). I reviewed the committed HEAD versions.
The uncommitted working-tree edit to `nodes/t3-linear-general.tex` is not reviewed here.

## (1) Is the substitution valid? Yes.

`nodes/t2-albert-reset-structural.tex` (accepted) proves exactly the linear estimate that
`t2-reset-bijective` step ⟨1⟩1 sets up and steps ⟨1⟩9–⟨1⟩10 consume:

- **Same objects and normalisations.** Its statement takes `P_t`, `L^t_x`, `F_B`, `D` and `dT`
  "as in t2-reset-bijective, step 1": the same `D = sup_{‖x‖,‖y‖≤1} ‖F_B(x)y‖`, the same JB norms,
  the same normalisation `B(e,·)=0`. Its conclusion is the same triple `Te=0`, `‖T‖≤Kb`, `‖B+dT‖≤KD`.
- **Constants.** Structural step ⟨1⟩5 gives `‖T‖ ≤ 122b` and `‖B+dT‖ ≤ 818D` on `H_3(𝕆)`, both
  `≤ 10^3`. New reset-bijective step ⟨1⟩8 quotes these numbers correctly and takes `k = 10^3` for the
  Albert block.
- **Per-summand constant.** The worst summand constant is now the classical matrix block's `10^4`
  (step ⟨1⟩5: 802, 5408). Spin is 5 (step ⟨1⟩6) and scalar is 0. So `k = 10^4` is uniform, and
  step ⟨1⟩7 gives `K = max{4+52k, 45+271k} = 2 710 045 < 10^7`.
- **Classification.** The structural statement covers finite direct sums of scalar, spin, classical
  matrix and Albert blocks. By HOS 2.9.6, cited in step ⟨1⟩7, these are all finite-dimensional
  JB-algebras, so "K = 10^7 for any finite direct sum" covers every exact source `J`, as the
  assembly requires.
- **No circularity at step level.** The structural node uses reset-bijective steps 1, 2, 4,
  5.1–5.2, 6 and 7, and the new step ⟨1⟩8 uses only structural step ⟨1⟩5. None of those reset steps
  uses step ⟨1⟩8. At node level the two nodes now depend on each other (see §6).
- **Downstream.** Steps ⟨1⟩9–⟨1⟩10 use the estimate only through `K ≥ 1` and the radius
  `δ ≤ 10^-4/K^2`. With `K = 10^7` this gives `t_B = 10^-18` and output `4096·10^7·ε = R_B ε`.
- **Sanctioned.** The structural node's round-1 review (N1) prescribes exactly this amendment and
  leaves it to the orchestrator.
- **Citations.** The header drops HOS 3.2.4 and Schafer. Neither is used anywhere in the remaining
  text: 3.2.4 was used only in the deleted old ⟨2⟩2 and Schafer only in the deleted old ⟨1⟩8. The
  remaining citations, HOS 2.9.6, 3.3.3, 3.3.10 and Loring Cor. 2.6, are still used.

## (2) Arithmetic: all correct

I recomputed every value with exact rationals and 40-digit decimals.

| Quantity | Claimed | Recomputed |
|---|---|---|
| Albert `‖T‖`, residual | 122b, 818D (≤ 10^3) | 120+2, 810+8 ✓ (9π ≈ 28.27 < 30) |
| step ⟨1⟩7 with k = 10^4 | 2 710 045 < 10^7 | max(520 004, 2 710 045) = 2 710 045 ✓ |
| `t_B = 10^-4 K_max^-2` | 10^-18 | 10^-4 · 10^-14 = 10^-18 ✓ |
| `R_B = 4096 K_max` | 4096·10^7 | 4.096·10^10 ✓ |
| `R = max(R_C, R_B)` | 10^311 | 10^311 ✓ (R_B ≪ R_C) |
| `τ = min(1/4, t_C/2, t_B/2)` | 5·10^-321 | min(0.25, 5·10^-321, 5·10^-19) = 5·10^-321 ✓ (now t_C/2, not t_B/2) |
| assembly ⟨2⟩1 "τ < t_B" | — | 5·10^-321 < 10^-18 ✓ |
| assembly ⟨2⟩1 "R_B D h ≤ R D h" | — | R_B ≤ R ✓ |
| `5 + 485 R_B` | — | 19 865 600 000 005 |
| `C_loc = 200000 √(5+485R_B)` | ≈ 8.91·10^11 | 8.914168…·10^11 ✓ |
| `4/C_loc²` | ≈ 5.03·10^-24 | 5.033827…·10^-24 ✓ (= 10^-10/K) |
| t3-theorem QED: `2/√(10^-12/K) ≥ C_loc` | — | 8.91·10^12 ≥ 8.91·10^11 ✓ (holds for any K) |

The assembly constants `b = 1+192R` and `D = 2·10^11 b` are written symbolically. With
`R = 10^311` unchanged, they are unchanged in value. The QED conditions of `t2-assembly` are
symbolic in `R`, `R_B`, `τ` and `t_B`, so no numeric value further down the chain needs updating.
`t2-uniformity` uses `τ` only through `τ = min(...)` and `τ ≤ t_C/2` (L185), and both still hold.

## (3) Remaining old values in nodes/*.tex: none in use

At HEAD, `git grep` for `300003|600010|600011|300020|150009|R_{\rm sp}` over `nodes/` finds one hit:
`t2-reset-bijective.tex` L367–370, a closing remark that mentions `K = 10^300003` as a cruder
alternative bound. It is not used anywhere. Every other node that uses the N2 coefficient
(`t3-theorem-linear`, `t3-linear-general`, `t3-repair-linear-complex-C`, `t3-theorem` ⟨1⟩1–⟨1⟩5)
carries `R_B` symbolically. The only numeric approximations in nodes are the two in the
`t3-theorem` remark, which are correct.

## (4) t3-theorem remark: correctly simplified

The old remark ran a two-stage argument:

1. Use the general `R_B = 4096·10^300003` to pass the Albert-exclusion test and so learn that `J` is
   special.
2. Re-run the B-reset on the now special source to get `R_sp = 4096·10^7`.

That argument is no longer needed, because N2 now delivers `R_B = 4096·10^7` for every source,
Albert summands included. The new remark says exactly this. The statement now fixes
`R_B = 4096·10^7`, which agrees with the `t2-assembly` statement. The old value "≈ 9·10^11" for the
special coefficient matches the new `C_loc ≈ 8.91·10^11`.

## (5) What else moved

- **In the three files**, the diff touches only these places:
  - `t2-reset-bijective`: header citations, statement (L12–16), step ⟨1⟩8 (whose old substeps
    ⟨2⟩1–⟨2⟩4 were deleted), and the new closing remark.
  - `t2-assembly`: statement (L12) and step ⟨1⟩1 (L18–21).
  - `t3-theorem`: statement (L20) and the remark.

  Steps 1–7 and 9–10 of `t2-reset-bijective`, and the remaining steps of the other two nodes, are
  unchanged.
- **Same commit, not announced in the commit message.** The commit also adds
  `nodes/t3-linear-general.tex` (new file, 376 lines, header `accepted`, matching its `dag.md` row)
  and its `\nodefile` line in `nodes/main.tex`. It also commits `nodes/main.pdf`, which grew from 92
  to 99 pages; the smaller byte size is not a truncation. `t3-linear-general` uses `R_B` only
  symbolically, so this addition raises no constants issue. It is still an unrelated change bundled
  into the propagation commit.

## (6) Nits and follow-ups outside nodes/ (do not affect the verdict on nodes)

- **N1 (nit, `t2-reset-bijective` L367–370).** The closing remark asserts `K = 10^300003`, but its
  proof was deleted from the node. Either cite where it was proved ("proved in step ⟨1⟩8 of the
  version at commit 2625df0") or delete the remark. An accepted node should not state a bound that
  it does not prove or cite.
- **N2 (nit, `t3-theorem` remark).** `η_* ≤ 10^-12/K ≈ 5.03·10^-26`, which is already 100 times
  smaller than `4/C_loc² = 10^-10/K`. So the operative limit is always `η ≤ η_*`, and the "beats 2"
  threshold never binds. The sentence is true, but it reads as if `5.03·10^-24` mattered. This was
  also true of the old remark.
- **F1 (stale, `dag.md`).**
  - L18 (N2 header) still says `C = 4096·10^300003`.
  - L28 (`t2-albert-reset-structural`) still says "t2-reset-bijective not yet amended".
  - L36 (`t2-reset-bijective`) still lists `10^300003 with Albert blocks`, and its depends-on is `—`.
    It now depends on `t2-albert-reset-structural`, step ⟨1⟩5. The node-level 2-cycle is acyclic at
    step level (see §1) and should be noted on the row.
- **F2 (stale, `summary/summary.tex`).** L109 says `C = 4096·10^300003`, and L136–138 say
  "below roughly 5·10^-300020" and "10^300003; without exceptional blocks it costs 10^7". The summary
  now contradicts the nodes and must be updated (CLAUDE.md rule 5), together with its PDF.
- The historical review and audit files (`reviews/*.md`, `audit/closure-review.md`,
  `audit/fable.md`, `audit/muse.md`) and the `explore/` notes keep the old values as records of
  earlier states. They need no edit.

Scope of the verdict: `nodes/*.tex` at HEAD. Items F1 and F2 above must still be fixed before the
propagation is complete repo-wide.

CONSISTENT
