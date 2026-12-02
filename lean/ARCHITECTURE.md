# Lean formalisation: architecture

Target: `NORTHSTAR.md`, section "Encore: Lean formalisation". Process: `CLAUDE.md`, section "Lean
formalisation". The informal blueprint is `nodes/<id>.tex` (the EFFECTIVE chain: `t2-effective`,
`t3-albert-effective`, `t2-albert-reset-structural`, `t3-linear-general` and what they use), with
`dictionary.tex` for every definition. State of each module: `lean/STATUS.md`. Statement
faithfulness notes: `lean/STATEMENTS.md`.

## 1. Infrastructure (read this first; every worker follows it)

* Toolchain `leanprover/lean4:v4.36.0`, Mathlib tag `v4.36.0` (pinned in `lakefile.lean` and
  `lake-manifest.json`). Lean is at `~/.elan/bin`; every shell needs
  `export PATH="$HOME/.elan/bin:$PATH"`.
* **One shared Mathlib.** All packages (Mathlib and its dependencies, with the downloaded
  `.olean` cache) live once in `~/.cache/aipm-lean/packages-v4.36.0`, made **read-only**
  (`chmod -R a-w`), so nobody can ever rebuild or modify Mathlib. Each checkout links to it:
  `lean/.lake/packages -> ~/.cache/aipm-lean/packages-v4.36.0`. Each checkout keeps its own
  `lean/.lake/build` for the project's own files, so builds in different checkouts never share
  a build directory.
* **Resource cap (hard).** The project may use all 12 cores (user ruling, 2026-12-01; previously 6)
  and at most 24 GB of 30 GB RAM (80%, user ruling 2026-12-01; previously 15 GB) in total. Every `lake`/`lean` process runs in the systemd user slice `aipm-lean.slice`
  (`lean/infra/aipm-lean.slice`: `CPUQuota=1200%`, `MemoryHigh=23G`, `MemoryMax=24G`,
  `MemorySwapMax=1G`), enforced by the kernel. On top, `scripts/lake.sh` admits at most 5
  concurrent invocations (flock slots in `~/.cache/aipm-lean/slots`, `AIPM_SLOTS` to change; `AIPM_LOWPRI=1` restricts a build to the last slot at low CPU weight; `AIPM_ORCH=1`, used by `check.sh`, takes one reserved extra slot for pre-merge checks) with
  `LEAN_NUM_THREADS=2` each; others queue ("all build slots busy, waiting..."). Agents are not
  capped; only builds are. Write while you wait for a slot.
* **Worker recipe** (in a fresh worktree):
  ```
  export PATH="$HOME/.elan/bin:$PATH"
  cd <checkout>/lean && scripts/setup-worktree.sh      # links shared Mathlib, installs the slice
  scripts/lake.sh build AlmostIdempotent.Foo.Bar       # build ONE module (and its deps)
  scripts/lake.sh env lean scratch/try.lean            # quick experiments (lean/scratch/ is untracked)
  ```
  Never run `lake` or `lean` directly; never run `lake update`, `lake exe cache get`, or anything
  that writes to `~/.cache/aipm-lean`. Prefer narrow imports in scratch files: `import Mathlib`
  costs ~30 s and ~4 GB.
* **Gate.** `scripts/check.sh` builds everything, fails on any forbidden construct (`axiom`,
  `native_decide`, `unsafe`, `implemented_by`, `@[extern]`, `sorry`/`admit` outside
  `lean/SORRY_ALLOWLIST`, unjustified `maxHeartbeats`) and prints `#print axioms` of the main
  theorems (`scripts/PrintAxioms.lean`). The orchestrator runs it before every merge to `main`.

## 2. Central design decisions

1. **Ambient algebra.** `H` is `E` with `[NormedAddCommGroup E] [InnerProductSpace ℂ E]
   [FiniteDimensional ℂ E]`; `B(H)` is `E →L[ℂ] E` with Mathlib's operator norm, C⋆-algebra
   structure and Loewner order (`StarOrderedRing`); `B(H)_sa` is `selfAdjoint (E →L[ℂ] E)`
   (subtype norm, order, real module). Matrices `Mₙ(ℂ)` appear only as `B(ℂⁿ)` with
   `ℂⁿ = EuclideanSpace ℂ (Fin n)` (`AlmostIdempotent.Cn`); Mathlib's scoped matrix norms and
   matrix order are never opened in this project. `Mathlib.LinearAlgebra.Complex.FiniteDimensional`
   must be imported (it provides `FiniteDimensional ℝ E`, hence `CompleteSpace E` and the star on
   `E →L[ℂ] E`); `Ambient/Defs.lean` does this.
2. **Maps and their norms.** A map on `B(H)` is `Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)`;
   positivity is the predicate `IsPositiveMap` (a bridge to Mathlib's `PositiveLinearMap` can be
   added when needed); unitality is `Φ 1 = 1`. Norm bounds on maps are stated pointwise,
   `∀ X, ‖L X‖ ≤ c * ‖X‖` (`‖L‖_sa`: quantify over self-adjoint `X`). No `LinearMap ↦
   ContinuousLinearMap` conversions in statements.
3. **Several products on one carrier: always explicit data.** Approximate structures
   (`IsNormApproxJB`, `IsOrderedApproxJB`) are `Prop` predicates over an explicit bilinear map
   `m : A →ₗ[ℝ] A →ₗ[ℝ] A` and an explicit unit `e`. `δ`-inclusions/isomorphisms
   (`IsApproxIncl`) take both products as explicit functions. The unit-exactified product, corner
   products and transported products are new bilinear maps on the same type, never new `Mul`
   instances, never type synonyms carrying instances.
4. **Exact algebras are types with instances.** Genuine (exact) algebras carry their canonical
   `Mul`/`One`/norm instances: `SpinFactor m`, `HermMat 𝕜 n` (𝕜 = ℝ, ℂ, ℍ[ℝ]; `Albert =
   HermMat Octonion 3`), `Octonion`. Each is a one-purpose `structure` (not a type synonym of
   `ℝ × _` or of `selfAdjoint (Matrix _ _ _)`), so no Mathlib instance competes. The model
   algebra `JBModel s` is a *reducible* iterated `Prod`/`Pi` of these, so its operations and its
   sup norm are Mathlib's product/`Pi` instances; no instance is declared on `JBModel s`.
5. **Norms of the models.** `SpinFactor`: `|a| + ‖v‖`. `HermMat`: `jordanNorm`, the order-unit
   norm for the cone of squares (`Jordan/Models/JordanNorm.lean`), gated by the closed inductive
   `Prop` class `HermMat.StandardCase` (cases: ℝ, ℂ, ℍ[ℝ] any n; Octonion n = 3). The facts "this is a norm",
   "= operator norm" (ℝ, ℂ), "= norm through the complex embedding" (ℍ) are theorems of the
   Jordan library.
6. **Abstract JB-algebras.** For the exact theory (Peirce, frames, coordinatisation) the Jordan
   library may define a class for (finite-dimensional) JB-algebras. Rule: it extends Mathlib's
   hierarchy with ONE path to each parent (`NormedAddCommGroup`, `NormedSpace ℝ`,
   `NonUnitalNonAssocCommRing`, `IsCommJordan`), `Prop`-valued mixins for the axioms, and
   `example : … := rfl` checks that `Module ℝ`, the norm and the additive group arrive by one
   definitional path. Its order is defined from the cone of squares, never as a global instance
   on a type that already has one.
7. **Constants.** Headline values in `Constants.lean`. Every module that produces a constant
   exports it by name (`def fooConst : ℝ := …`) together with the inequality it satisfies;
   downstream modules use the name, never the digits.
8. **Module system.** Every file starts with the copyright header, then `module`, `public import`s,
   a `/-! … -/` module docstring, and `@[expose] public section` (Mathlib's current convention).

## 3. Conventions (binding)

Mathlib naming and style; every declaration documented; `Type*`; no `autoImplicit` (enforced);
`variable` blocks local to sections; no `open … in` leaks; `@[simp]` only on simp-normal lemmas;
`@[ext]` on structures; use `fun_prop`, `positivity`, `gcongr`, `norm_num`, `linarith`,
`nlinarith`, `field_simp`, `module`, `abel`, `ring`; no `set_option maxHeartbeats` except as a
documented last resort on one declaration, with a `-- heartbeats: <reason>` comment on the line
above; the Mathlib standard linter set is on (`lakefile.lean`) and must stay clean. Files aim
under ~400 lines, one concept each, imports as narrow as possible. General facts not specific to
this project go in `AlmostIdempotent/ForMathlib/<MathlibPath>.lean`, in Mathlib's namespaces,
written for upstreaming. Each file starts (after the docstring) with a short "Implementation
notes" section on anything non-obvious about the formalisation choices.

## 4. Layers and module map

Root namespace `AlmostIdempotent`, directory `lean/AlmostIdempotent/`. Imports go downward only.

| Layer | Directory | Content | Blueprint |
|---|---|---|---|
| 0 | `ForMathlib/` | upstreamable API | — |
| 1 | `Ambient/` | B(H), positive maps, Kadison, states | `n1-spectral` ⟨1⟩1–2, dictionary §1 |
| 1 | `OrderUnit/` | order-unit spaces | dictionary §2 |
| 1 | `Approx/Defs`, `Constants` | approximate predicates, constants | dictionary §3 |
| 2 | `Jordan/` | exact Jordan/JB theory and the models | HOS ch. 2–3, 6; dictionary §2 |
| 2 | `Inputs/` | literature results, each a named statement, proved like the rest | refs/ |
| 3 | `N1/` | spectral idempotent, range algebra, N1 | `n1-*` |
| 3 | `Approx/` | class/unit, first idempotent, Peirce for δ-idempotents, rank two | `t2-class-unit`, `t2-idempotent`, `t2-peirce`, `t2-rank2` |
| 4 | `Resets/` | C-reset, B-reset, Albert structural reset | `t2-reset-linf`, `t2-reset-bijective`, `t2-albert-reset-structural` |
| 5 | `Structure/` | corners, links, blocks, assembly, effective thresholds, N2 | `t2-uniformity`, `t2-links`, `t2-blocks`, `t2-assembly`, `t2-effective` |
| 6 | `Factorization/` | legs, repairs, linear-rate N3, lower bound, Albert exclusion | `t3-*` (linear chain) |
| 6 | `SideResult/` | Effros–Størmer corner, spin and simplex families | `s-*` |
| 7 | `Main.lean` | the headline statements only | — |

The detailed per-file module map and dependency graph is in `lean/STATUS.md` (kept current;
it is what tells the orchestrator which modules are unblocked).

## 5. Interfaces and the worker contract

**Pitfall (found by a worker).** A `sorry` proof inside a definition or instance can make Lean
drop an unused instance hypothesis from the exported signature, so the interface silently says
more than intended. For every data-carrying interface declaration with a `sorry`, check the
exported signature with `#print sig` before committing it.

Interfaces come first: every layer has statement files (definitions final, theorems with `sorry`
bodies) committed to `main` before its proofs start, so layers are proved in parallel against
stable interfaces. Files with `sorry` are listed in `lean/SORRY_ALLOWLIST`.

A worker task names: the ONE file it owns; the files it may read; its imports; the fixed
statements it must prove; the blueprint (node id, step numbers, dictionary entries); and the
acceptance test: `scripts/lake.sh build <Module>` succeeds, no `sorry` and no forbidden construct
in the owned file, linter-clean, every declaration documented. The worker commits on its own
branch in its worktree and touches no other file (except new helper files it creates under its
own module's directory, or `ForMathlib/` files it creates, which it names in its report).

**A worker never changes an interface** (a fixed definition or theorem statement). If a
statement is false or unprovable as stated, an interface lacks something, a needed Mathlib fact
is absent, or the informal step does not go through, it STOPS and reports (proposing the fix or
the API lemma and where it belongs). A statement that turns out false is a mathematical result:
report it with the counterexample.
