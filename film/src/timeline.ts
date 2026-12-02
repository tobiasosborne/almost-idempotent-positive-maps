/**
 * The film: thirteen shots in the order of site/content/film.md, each a whole number of beats at
 * 120 beats a minute (15 frames), with its on-screen words (read from film.md by tools/prep.ts) and
 * the source of every claim on screen. Shared by the picture (Film.tsx) and the score (tools/score.ts);
 * nothing here touches the DOM.
 */
import { BEAT } from './lib/grid.ts';
import type { Sheet } from './lib/sheet.ts';
import { S1, S2, S3, shot1, shot2, shot3 } from './scenes/opening.ts';
import { S4, S8, S12, S13, shot4, shot8, shot12, shot13 } from './scenes/cards.ts';
import { S9, S10, S11, shot5, shot6, shot7, shot9, shot10, shot11 } from './scenes/figures.ts';
import { WORDS } from './data/words.ts';

export type Shot = {
  n: number;
  name: string;
  beats: number;
  /** The on-screen words, from site/content/film.md. */
  words: string[];
  /** Where each fact on screen comes from (summary/summary.tex, Lean names, the engine, film.md). */
  sources: string[];
  sheet: (f: number) => Sheet;
};

const w = (n: number) => WORDS[n - 1].lines;

export const SHOTS: Shot[] = [
  {
    n: 1, name: 'once', beats: S1.beats, words: w(1), sheet: shot1,
    sources: [
      'The ball of qubit states in 3D, Φ = diag(1, 1, δ) on Bloch vectors, δ = 0.06: design/PLAN.md §4; engine workedExampleT; scene site/core/ball3d.ts (outlines computed exactly from the matrices), drawn by site/web/src/lib/three/ballRenderer.ts.',
      'Screen: the page\'s default SCREENS.rows (dots on the surface in rows 0.1 apart in height); true scale throughout, nothing stretched.',
    ],
  },
  {
    n: 2, name: 'twice', beats: S2.beats, words: w(2), sheet: shot2,
    sources: [
      'Twice = Φ² = diag(1, 1, δ²): the same dots printed again in pink where Φ² carries them, and pink fill where once and twice disagree (ball3d.ts). Seen edge on at true scale: heights 0.06 and 0.0036.',
      'δ then moves 0.06 → 0.2 → 0.06, as the page\'s strip does; δ is printed while it moves; the crosses follow η = δ(1 − δ) of the state shown (press.ts, engine defectNormUnitalQubit). Back at 0.06: η = 0.0564, checked by prep.ts.',
      'Crosses offset by η × REG_SCALE: site/core/svg.ts; their meaning is the slugNote of site/content/01-twice.md.',
    ],
  },
  {
    n: 3, name: 'exact', beats: S3.beats, words: w(3), sheet: shot3,
    sources: [
      'P = projection onto span{1, X, Y}, the disc: engine spectralIdempotentIteration. P² = P: theorem n1 (Main.lean); summary N1.',
      'δ slides 0.06 → 0, the page\'s preset for P: press(0).T = diag(1, 1, 0) = P, η = 0, so the two impressions coincide and the crosses register (η = δ(1 − δ) shown live). Then the camera rises to look from above (orthographic, elevation 90°): a true view of P.',
    ],
  },
  { n: 4, name: 'title', beats: S4.beats, words: w(4), sheet: shot4, sources: ['Title: film.md. Second impression offset by the worked example\'s η = 0.0564 (engine).'] },
  {
    n: 5, name: 'product', beats: 12, words: w(5), sheet: shot5,
    sources: ['a = X, b = Y (PRESET_XY): ab = iZ, ba = −iZ, a∘b = 0; columns of section3.ts computed by the engine (section3.test.ts checks the mirror property). "leaves the disc": iZ is not in span{1, X, Y}; hand check PLAN §4.'],
  },
  {
    n: 6, name: 'jordan', beats: 12, words: w(6), sheet: shot6,
    sources: ['ab and ba are mirror images in the real axis; their real part, the Jordan product a∘b = (ab + ba)/2, is where they agree (green): section3.ts; dictionary.tex "Jordan product". Pair: PRESET_GENERAL.'],
  },
  {
    n: 7, name: 'family', beats: 14, words: w(7), sheet: shot7,
    sources: ['One green stroke per real number; strokes = dimension n + k·n(n − 1)/2, 27 for the exceptional algebra (k = 8, n = 3): section4.ts (section4.test.ts); dictionary.tex "Finite-dimensional JB-algebras" (HOS §2.9). Spin factors are named in the words; the plate on screen shows ℝ, ℂ, ℍ for n ≤ 4 and 𝕆 for n = 3.'],
  },
  {
    n: 8, name: 'poster', beats: S8.beats, words: w(8), sheet: shot8,
    sources: ['Theorem n1 (n1Const = 485, n1Threshold = 1/16), summary N1; engine N1_CONST, N1_THRESHOLD. No number substituted for η; the first theorem\'s bound, not the third\'s error.'],
  },
  {
    n: 9, name: 'factorisation', beats: S9.beats, words: w(9), sheet: shot9,
    sources: [
      'The ruler: one hole per decade from 485 to 10⁻¹¹⁰⁸ (1,111 holes), yellow where the theorems apply: section6.ts (section6.test.ts), constants from engine constants.ts (exact records).',
      'Upper bound for η ≤ 10⁻¹¹⁰⁸, all three errors ≤ C η with C = 5.96·10⁸² ≤ 6·10⁸²: n3 (n3Threshold, n3Const). Lower bound for every η, the larger of the two round-trip errors ≥ η/8: n3_lower_bound_abstract (n3LowerConst). prep.ts checks the numbers and that the two are on separate lines.',
      'The reader\'s ring and pink bounds of the page (core t ≥ 0.9) are not printed: they would put the worked example\'s η into the bounds.',
    ],
  },
  {
    n: 10, name: 'one-short', beats: S10.beats, words: w(10), sheet: shot10,
    sources: [
      'Spin family k = 4, 5, 6 (n = 15, 31, 63): rows of section7.ts from site/data/spin-family.json (engine, site/tools/build-spin-family.ts). The strip printed once in ink with its leading edge at 0, again as a pink outline offset by the exact defect on hermitian inputs, (n − 1)/n² (spinFamilyDefectSa); green field and edge from the proved distance 1/3: side_spin.',
      'The crosses step by the same offset the pink prints (0.0622, 0.0312, 0.0156): the defect on hermitian inputs, which the page uses; the full defect lies slightly above it (spin-family.json defectFull).',
    ],
  },
  {
    n: 11, name: 'lean', beats: S11.beats, words: w(11), sheet: shot11,
    sources: [
      'Proof map from site/data/proofmap.json and lean-excerpts.json (section8.ts): ink = lemmas and joins, green = Lean counterparts and the eight theorems stated in Lean.',
      'Axioms: #print axioms in lean/STATUS.md; slug line from git and lean/STATUS.md (prep.ts). No optimality claim, no counts.',
    ],
  },
  { n: 12, name: 'authorship', beats: S12.beats, words: w(12), sheet: shot12, sources: ['Summary, "How sure we are"; set at the size of the other lines.'] },
  { n: 13, name: 'end', beats: S13.beats, words: w(13), sheet: shot13, sources: ['Kitaev, arXiv:2405.02434 (refs/kitaev-2405.02434/); README.'] },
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
