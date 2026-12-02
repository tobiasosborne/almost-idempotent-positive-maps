/**
 * The film: thirteen shots in the order of site/content/film.md, each a whole number of beats at
 * 120 beats a minute (15 frames), with its on-screen words (read from film.md by tools/prep.ts) and
 * the source of every claim on screen. Shared by the picture (Film.tsx) and the score (tools/score.ts);
 * nothing here touches the DOM.
 */
import type { KeyId } from '../../site/core/furniture.ts';
import { keyFor } from '../../site/core/furniture.ts';
import type { DisplayList } from '../../site/core/display.ts';
import { BEAT } from './lib/grid.ts';
import type { Sheet } from './lib/sheet.ts';
import { crosses, furniture } from './lib/sheet.ts';
import { ballList } from './lib/ball.ts';
import { S1, S2, S3, shot1, shot2, shot3 } from './scenes/opening.ts';
import { S4, S8, S12, S13, holding, shot4, shot8, shot12, shot13 } from './scenes/cards.ts';
import { WORDS } from './data/words.ts';

export type Shot = {
  n: number;
  name: string;
  beats: number;
  /** The on-screen words, from site/content/film.md. */
  words: string[];
  /** Where each fact on screen comes from (summary/summary.tex, Lean names, the engine, film.md). */
  sources: string[];
  /** Set while the shot's figure is a plain holding frame. */
  placeholder?: string;
  sheet: (f: number) => Sheet;
};

const w = (n: number) => WORDS[n - 1].lines;
const h = (n: number, b: number) => holding(n, b);

export const SHOTS: Shot[] = [
  {
    n: 1, name: 'once', beats: S1.beats, words: w(1), sheet: shot1,
    sources: [
      'The ball of qubit states from the side, Φ = diag(1, 1, δ) on Bloch vectors, δ = 0.06: design/PLAN.md §4; engine workedExampleT; figure site/core/section1.ts ballFigure.',
      'Holes 0.1 apart in Bloch units: HOLE_STEP, site/core/section1.ts (tested).',
    ],
  },
  {
    n: 2, name: 'twice', beats: S2.beats, words: w(2), sheet: shot2,
    sources: [
      'Heights δ = 0.060 and δ² = 0.0036, η = δ(1 − δ) = 0.0564: engine defectNormUnitalQubit (qubitMaps.test.ts); LEDGER film.md row 1. prep.ts checks the printed 0.0564 against the engine.',
      'The bracket at the pole measures η: magnifiedFigure (section1.test.ts, "pink height at the pole = η × stretch").',
      'Registration crosses offset by η × REG_SCALE: site/core/svg.ts, GRAMMAR §1.',
    ],
  },
  {
    n: 3, name: 'exact', beats: S3.beats, words: w(3), sheet: shot3,
    sources: [
      'P = projection onto span{1, X, Y}, flattening the ball onto the disc: engine spectralIdempotentIteration (spectral.test.ts); PLAN §4.',
      'P² = P: theorem n1 (lean/AlmostIdempotent/Main.lean), summary "Main results at a glance", N1. Here P is exactly idempotent, so its crosses register (η of P = 0).',
    ],
  },
  {
    n: 4, name: 'title', beats: S4.beats, words: w(4), sheet: shot4,
    sources: ['Title: film.md beat 4. The second impression is offset by the worked example\'s η = 0.0564 (engine), the crosses\' rule.'],
  },
  {
    n: 5, name: 'product', beats: 12, words: w(5), sheet: h(5, 12).sheet, placeholder: 'figure from sheet 3 (ordinary against Jordan product)',
    sources: ['XY = iZ, outside span{1, X, Y}: Pauli algebra; hand check PLAN §4; LEDGER film.md.'],
  },
  {
    n: 6, name: 'jordan', beats: 12, words: w(6), sheet: h(6, 12).sheet, placeholder: 'figure from sheet 3 (ab and ba averaged)',
    sources: ['a∘b = (ab + ba)/2: dictionary.tex, "Jordan product".'],
  },
  {
    n: 7, name: 'family', beats: 14, words: w(7), sheet: h(7, 14).sheet, placeholder: 'figure from sheet 4 (the family of Jordan algebras)',
    sources: ['ℝ, ℂ, ℍ, 𝕆, spin factors, one exceptional algebra of dimension 27: dictionary.tex, "Finite-dimensional JB-algebras" (HOS §2.9); summary, setting.'],
  },
  {
    n: 8, name: 'poster', beats: S8.beats, words: w(8), sheet: shot8,
    sources: [
      'Jordan rules within 485 η for η ≤ 1/16, in any dimension: theorem n1 (n1Const = 485, n1Threshold = 1/16), summary "Main results at a glance", N1; engine constants.ts N1_CONST, N1_THRESHOLD.',
      'No number is substituted for η (film.md notes: 485 η at the example would be 27.35 and say nothing). This is the first theorem\'s bound, not the third theorem\'s error.',
    ],
  },
  {
    n: 9, name: 'factorisation', beats: 16, words: w(9), sheet: h(9, 16).sheet, placeholder: 'figure from sheet 6 (the round trip through Δ and Υ)',
    sources: [
      'Φ ≈ ΔΥ for η ≤ 10⁻¹¹⁰⁸ with error ≤ C η, C = 3·10⁶⁹·(5 + 485·4096·10⁷) = 5.96·10⁸² ≤ 6·10⁸²: theorem n3 (n3Threshold, n3Const), summary N3; engine N3_THRESHOLD, N3_CONST. Shown by the owner\'s decision of 2 Dec 2026 (film.md notes; PLAN §10.3).',
      '"never below η/8": max(‖ΔΥ − Φ‖, ‖ΥΔ − I‖) ≥ η/8 for every positive unital factorisation: n3_lower_bound_abstract (n3LowerConst = 8). The bound is on the larger of the two errors.',
    ],
  },
  {
    n: 10, name: 'one-short', beats: 16, words: w(10), sheet: h(10, 16).sheet, placeholder: 'figure from sheet 7 (the counterexample family)',
    sources: [
      'Spin family k = 4, 5, 6 (n = 15, 31, 63): defect at most 2/n, distance at least 1/3 to every positive unital idempotent: side_spin; summary, side result; engine SIDE_SPIN_*.',
      'The crosses step by the proved bound 2/n, not by a measured defect; 1/3 is the theorem\'s bound, not a measurement.',
    ],
  },
  {
    n: 11, name: 'lean', beats: 16, words: w(11), sheet: h(11, 16).sheet, placeholder: 'figure from sheet 8 (the Lean import graph)',
    sources: [
      'Axioms propext, Quot.sound, Classical.choice: #print axioms in lean/STATUS.md (also on the slug line, read by prep.ts).',
      'No claim here about the optimality of the first theorem\'s rate (proved on paper only). No line or theorem counts.',
    ],
  },
  {
    n: 12, name: 'authorship', beats: S12.beats, words: w(12), sheet: shot12,
    sources: ['Summary, "How sure we are": written and reviewed by AI models, checked by Lean; no human mathematician has checked the proofs so far. Set at the size of every other line.'],
  },
  {
    n: 13, name: 'end', beats: S13.beats, words: w(13), sheet: shot13,
    sources: ['Kitaev, "Almost-idempotent quantum channels and approximate C*-algebras", arXiv:2405.02434 (refs/kitaev-2405.02434/); repository README.'],
  },
];

export const STARTS: number[] = (() => {
  const s: number[] = [];
  let t = 0;
  for (const sh of SHOTS) { s.push(t); t += sh.beats * BEAT; }
  return s;
})();
export const TOTAL = SHOTS.reduce((a, s) => a + s.beats * BEAT, 0);

export function shotAt(frame: number): { k: number; shot: Shot; f: number; n: number } {
  const fr = Math.max(0, Math.min(frame, TOTAL - 1));
  let k = 0;
  while (k + 1 < SHOTS.length && STARTS[k + 1] <= fr) k++;
  return { k, shot: SHOTS[k], f: fr - STARTS[k], n: SHOTS[k].beats * BEAT };
}

export function sheetAt(frame: number): Sheet {
  const { shot, f } = shotAt(frame);
  return shot.sheet(f);
}

/** The display lists a sheet prints (ball slots through the core, placed lists, and the crosses). */
export function listsOf(sheet: Sheet): DisplayList[] {
  return [
    ...sheet.balls.filter((b) => (b.reveal ?? 1) > 0).map(ballList),
    ...sheet.placed.map((p) => p.list),
    furniture(sheet, new Set()),
    crosses(sheet.eta),
  ];
}

/** The key entries a sheet's marks need: the inks of its lists, the inks of its words. */
export function inksOf(sheet: Sheet): Set<KeyId> {
  const out = keyFor(listsOf(sheet));
  for (const l of sheet.lines) {
    if (l.ink === 'pink' || l.second || l.tint?.ink === 'pink') out.add('pink');
    if (l.ink === 'green') out.add('green');
    if (l.ink === 'ink') out.add('ink');
    if (l.highlight) out.add('yellow');
  }
  return out;
}

let first: Map<KeyId, number> | null = null;
/** The frame at which each key entry is first printed in the film (computed once, by walking the film). */
export function firstPrinted(): Map<KeyId, number> {
  if (first) return first;
  first = new Map();
  for (let f = 0; f < TOTAL; f++) {
    for (const id of inksOf(sheetAt(f))) if (!first.has(id)) first.set(id, f);
  }
  return first;
}

/** The colour bar at a frame: every entry whose ink has been printed by then. */
export function keyAt(frame: number): Set<KeyId> {
  const out = new Set<KeyId>();
  for (const [id, f] of firstPrinted()) if (f <= frame) out.add(id);
  return out;
}
