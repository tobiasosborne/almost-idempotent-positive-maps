<h1 align="center">Twice is almost once</h1>

<p align="center"><em>Maps on matrices that are almost idempotent, and the Jordan algebras they nearly keep.</em></p>

<p align="center">
  <a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/"><b>The page</b></a> &nbsp;·&nbsp;
  <a href="site/print/twice-is-almost-once.pdf"><b>The edition</b></a> &nbsp;·&nbsp;
  <a href="paper/paper.pdf"><b>The paper</b></a> &nbsp;·&nbsp;
  <a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/also/twice-is-almost-once.mp4"><b>The film</b></a> &nbsp;·&nbsp;
  <a href="lean/"><b>The Lean proofs</b></a>
</p>

<p align="center"><a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/"><img src="design/renders/readme/page.png" width="880" alt="The first sheet of the page: a ball of dots pressed towards a disc, the same dots after the map is applied twice printed in pink, and a strip for δ."></a></p>

A map is idempotent if doing it twice is the same as doing it once. This repository is about
positive unital maps Φ on matrices for which twice is only *almost* once: ‖Φ² − Φ‖ ≤ η.
Kitaev ([arXiv:2405.02434](https://arxiv.org/abs/2405.02434)) treated the completely positive
case, the quantum channels, where what such a map nearly keeps is an approximate C\*-algebra.
Here the maps are only positive, and the C\*-algebra becomes a Jordan algebra.

## The results

Φ is a positive unital linear map on the complex matrices B(H), H of finite dimension, with
‖Φ² − Φ‖ ≤ η. Norms are operator norms; ‖·‖ₛₐ takes the maximum over hermitian matrices only.
No constant depends on the dimension of H.

| | Applies | Says |
|---|---|---|
| **First theorem** | η ≤ 1/16 | P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))<sup>−1/2</sup>] is exactly idempotent, unital and within 4η of Φ on hermitian matrices. What P keeps, with the product a•b = P(a∘b), obeys each rule of a JB-algebra up to an error of 485η. |
| **Second theorem** | ε ≤ 10⁻¹¹⁰⁵ | A finite-dimensional commutative product that obeys the rules of a JB-algebra up to ε comes from a genuine JB-algebra, with norms and products changed by at most Cε, C = 4096·10⁷. |
| **Third theorem** | η ≤ 10⁻¹¹⁰⁸ | Φ is within Cη of a positive unital decoder into a genuine JB-algebra with no exceptional summand, followed by a positive unital encoder back. Decoding after encoding changes nothing, and the pair respects the Jordan product, each up to Cη, C ≈ 6·10⁸². |
| **Lower bound** | every η | However Φ is factored through a finite-dimensional JB-algebra by positive unital maps, one of the two errors of the third theorem is at least ‖Φ² − Φ‖/8. |
| **Side result** | two families | The exact idempotent P need not be positive, and sometimes no positive unital idempotent is near: positive unital maps with defect at most 2/n on n dimensions that stay at distance at least 1/3 from every one (n = 2ᵏ − 1, k ≥ 4), and quantum channels with defect at most 2/n at distance at least 1/64 (n ≥ 256). |

The second family is the simplex channel of Tian (2026) and of Li, Lin and Ragone (2026), who
showed it far from every idempotent channel; here the idempotent may be any positive unital map.
The thresholds 10⁻¹¹⁰⁵ and 10⁻¹¹⁰⁸ and the large constants are what the proof gives, with no
attempt to make them sharp. The exact statements are at the front of the edition and in the division
“Results” of the paper.

**What is checked.** The three theorems, the lower bound and both families are formalised in
Lean 4 with Mathlib, with the same constants and thresholds; the eight formal theorems of
[`lean/AlmostIdempotent/Main.lean`](lean/AlmostIdempotent/Main.lean) depend only on Lean's
three standard axioms. Two points are proved on paper only: that the first theorem's rate
cannot be improved, and that the second family is entanglement breaking. The written proofs
were produced and reviewed by AI models, which also wrote the formal proofs that Lean checked.
No human mathematician has checked either yet.

## Four ways in

<table>
<tr>
<td width="50%" valign="top">
<a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/"><img src="design/renders/readme/sheets.png" alt="Three sheets of the page."></a>
<p><b><a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/">The page</a></b><br>Eight sheets with figures to move: the ball, the exact projection nearby, the Jordan product, the genuine Jordan algebras, the theorems on a ruler of powers of ten, the proof map.</p>
</td>
<td width="50%" valign="top">
<a href="site/print/twice-is-almost-once.pdf"><img src="design/renders/readme/edition.png" alt="The five covers of the PDF edition."></a>
<p><b><a href="site/print/twice-is-almost-once.pdf">The edition</a></b><br>The page as a book of 36 pages, 189 × 246 mm, with the exact statements at the front. It is printed with five covers; the page deals one at random.</p>
</td>
</tr>
<tr>
<td width="50%" valign="top">
<a href="paper/paper.pdf"><img src="design/renders/readme/paper.png" alt="Three pages of the paper: the title, the first theorem, a structured proof."></a>
<p><b><a href="paper/paper.pdf">The paper</a></b><br>143 pages: introduction, the results, related work, how the proof goes, every lemma with its proof written out in numbered steps, and what the formalisation covers.</p>
</td>
<td width="50%" valign="top">
<a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/also/twice-is-almost-once.mp4"><img src="design/renders/readme/film.png" alt="Four frames of the film."></a>
<p><b><a href="https://tobiasosborne.github.io/almost-idempotent-positive-maps/also/twice-is-almost-once.mp4">The film</a></b><br>90 seconds, without narration. Most shots are the page's own figures set in motion, and the sound is made from what happens on screen.</p>
</td>
</tr>
</table>

The page, the edition and the film are made from the same sources: the words in [`site/content/`](site/content/),
the figures in [`site/core/`](site/core/), the numbers computed by [`site/engine/`](site/engine/) or read
from the Lean development. The paper is typeset from the lemma files in [`nodes/`](nodes/). Each of the
four carries the commit it was built from.

## In this repository

| Path | What it is |
|---|---|
| [`paper/`](paper/) | The paper: `paper.pdf` and its LuaLaTeX sources. |
| [`nodes/`](nodes/), [`dag.md`](dag.md) | The written proofs, one file per lemma, and the table of lemmas with what each depends on. |
| [`dictionary.tex`](dictionary.tex) | Every definition and notation, each stated once. |
| [`reviews/`](reviews/), [`audit/`](audit/) | The review verdicts for each lemma and the end-to-end audits. |
| [`lean/`](lean/) | The Lean 4 formalisation. [`STATEMENTS.md`](lean/STATEMENTS.md) compares the formal statements with the written ones; [`STATUS.md`](lean/STATUS.md) records the axioms and the last full check. |
| [`summary/`](summary/) | A short summary in plain words, `summary.pdf`. |
| [`site/`](site/), [`film/`](film/) | The page, the edition and the film. |
| [`NORTHSTAR.md`](NORTHSTAR.md), [`CLAUDE.md`](CLAUDE.md) | The target, and how the work was organised. |

An earlier attempt is archived at
[almost-idempotent-positive-maps-legacy](https://github.com/tobiasosborne/almost-idempotent-positive-maps-legacy).
The commutative case, where Φ is a stochastic matrix, is treated in
[almost-idempotent-stochastic-maps](https://github.com/tobiasosborne/almost-idempotent-stochastic-maps).

## Checking the Lean result yourself

You need [elan](https://github.com/leanprover/elan) (the Lean installer), `git` and `curl`.
elan installs the pinned Lean version (`lean/lean-toolchain`) the first time it is needed; in
our tests it was already installed, so that download is not in the times below. Then:

    git clone https://github.com/tobiasosborne/almost-idempotent-positive-maps.git
    cd almost-idempotent-positive-maps
    lean/scripts/verify.sh

The script runs, inside `lean/`, the plain recipe `lake exe cache get` (downloads the pinned
Mathlib and its prebuilt files), `lake build` (compiles the whole project) and
`lake env lean scripts/PrintAxioms.lean` (prints the axioms each main theorem uses). It then
fails if a source file contains `sorry`, `admit`, a new `axiom`, `native_decide`, `unsafe`,
`implemented_by` or `@[extern]`, or if any of the eight main theorems is missing from the
printed list or depends on anything other than `propext`, `Classical.choice`, `Quot.sound`.
If everything passes, the output ends with

    'AlmostIdempotent.n1' depends on axioms: [propext, Classical.choice, Quot.sound]
    ... (the same line for n2, n3, n3_lower_bound, side_spin, side_simplex,
         n3_lower_bound_abstract, jbModel_laws)
    VERIFIED: all 8 main theorems built and checked by Lean; each depends only on propext, Classical.choice, Quot.sound.

and otherwise with a line starting `NOT VERIFIED:` that names what failed. You can also run
the three commands by hand from `lean/`. The project's own files are compiled and checked by
Lean's kernel on your machine; Mathlib's prebuilt files come from Mathlib's official build and
are not rechecked.

Tested on 2026-12-02 in fresh clones on a laptop with 12 cores and 30 GB RAM, with Lean
already installed by elan: the Mathlib download took about 1 minute, the build 15 to 20
minutes (925 s and, for the whole script, 1203 s in two runs), printing the axioms 7 s. The
clone then takes 8.5 GB (7.3 GB of it Mathlib in `lean/.lake/packages`, 1.2 GB the project's
build), plus 0.46 GB of Mathlib's download cache (by default in `~/.cache/mathlib`).

The project's own gate, `cd lean && scripts/check.sh`, runs the same checks (shared code in
`lean/scripts/checks-lib.sh`) but expects this project's machine set-up (a shared Mathlib copy
and a resource limit; `lean/ARCHITECTURE.md`, section 1); use `verify.sh` anywhere else.
