/**
 * Writes the film's generated inputs, read from the repository, never typed:
 * - src/data/words.ts: the on-screen words of each beat, parsed from the table of site/content/film.md;
 * - src/data/slug.ts: the slug line's facts (branch and commit from git; the axioms of
 *   AlmostIdempotent.n1 and the date of the last end-to-end check from lean/STATUS.md), as
 *   site/web/scripts/slug.ts reads them for the page.
 * It also checks every number the words print against the engine, and stops if one disagrees.
 * Run from film/: `node tools/prep.ts` (Node 24 strips the types).
 */
import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { press, WORKED_DELTA } from '../../site/core/press.ts';
import { fmt } from '../../site/core/geometry.ts';
import {
  N1_CONST, N1_THRESHOLD, N3_CONST, N3_LOWER_CONST, N3_THRESHOLD, SIDE_SPIN_DISTANCE, exactLog10,
} from '../../site/engine/constants.ts';

const root = execSync('git rev-parse --show-toplevel', { encoding: 'utf8' }).trim();
const film = readFileSync(path.join(root, 'site/content/film.md'), 'utf8');

// ---- the words ------------------------------------------------------------------------------------
const rows = film.split('\n').filter((l) => /^\|\s*\d+\s*\|/.test(l));
const beats = rows.map((l) => {
  const cells = l.split('|').slice(1, -1).map((c) => c.trim());
  const n = Number(cells[0]);
  const lines = [...cells[2].matchAll(/`([^`]+)`/g)].map((m) => m[1]);
  return { n, beat: cells[1], lines };
});
if (beats.length !== 13 || beats.some((b, i) => b.n !== i + 1 || b.lines.length === 0)) {
  throw new Error('prep: site/content/film.md no longer has 13 beats with words in backticks');
}
const words = beats;

// ---- truth checks: every number on screen against the engine ---------------------------------------
const fail: string[] = [];
const need = (ok: boolean, what: string) => { if (!ok) fail.push(what); };
const has = (n: number, s: string) => words[n - 1].lines.join(' / ').includes(s);
const p = press(WORKED_DELTA);
need(has(2, `η = ${fmt(p.eta, 4)}`), `beat 2 prints η = ${fmt(p.eta, 4)} (engine, δ = ${WORKED_DELTA})`);
need(has(8, `${N1_CONST} η`), `beat 8 prints ${N1_CONST} η (N1_CONST)`);
need(N1_THRESHOLD === 1 / 16 && has(8, 'η ≤ 1/16'), 'beat 8 prints η ≤ 1/16 (N1_THRESHOLD)');
need(has(8, '485 η') && !/\d\.\d/.test(words[7].lines.join(' ')), 'beat 8 substitutes no number for η');
need(exactLog10(N3_THRESHOLD) === -1108 && has(9, 'η ≤ 10⁻¹¹⁰⁸'), 'beat 9 prints 10⁻¹¹⁰⁸ (N3_THRESHOLD)');
const c = Number(N3_CONST.mantissa) * 10 ** (N3_CONST.exponent - 82);
need(c <= 6 && c > 5.9 && has(9, '6·10⁸² η'), `beat 9 prints 6·10⁸² ≥ C = ${c.toFixed(3)}·10⁸² (N3_CONST)`);
need(N3_LOWER_CONST === 8 && words[8].lines[2]?.includes('η/8') && words[8].lines[2].includes('every η'), 'beat 9, third line: the lower bound η/8 for every η (N3_LOWER_CONST)');
need(words[8].lines[1]?.includes('10⁻¹¹⁰⁸') && !words[8].lines[1].includes('η/8'), 'beat 9: upper and lower bound on separate lines');
need(SIDE_SPIN_DISTANCE === 1 / 3 && has(10, '1/3'), 'beat 10 prints 1/3 (SIDE_SPIN_DISTANCE)');
need(!/485\s*η\s*=|27\.3/.test(film.replace(/## Notes[\s\S]*/, '')), 'the words never put the example into the bound');
if (fail.length) throw new Error('prep: the words disagree with the engine:\n  ' + fail.join('\n  '));

// ---- the slug ----------------------------------------------------------------------------------------
const git = (args: string) => execSync(`git ${args}`, { cwd: root, encoding: 'utf8' }).trim();
const status = readFileSync(path.join(root, 'lean', 'STATUS.md'), 'utf8');
const ax = status.match(/'AlmostIdempotent\.n1' depends on axioms: \[([^\]]*)\]/);
const checked = status.match(/CHECK PASSED \((\d{4}-\d{2}-\d{2}), ([0-9a-f]+)\)/);
if (!ax || !checked) throw new Error('prep: lean/STATUS.md no longer has the axioms line or the CHECK PASSED record');
const slug = {
  branch: git('rev-parse --abbrev-ref HEAD'),
  commit: git('rev-parse --short HEAD'),
  axioms: ax[1].split(',').map((s) => s.trim()),
  checked: checked[1],
  checkedAt: checked[2],
  source: 'lean/STATUS.md',
};

// The page's own words for the sheet header and the key (site/content/01-twice.md).
const twice = readFileSync(path.join(root, 'site/content/01-twice.md'), 'utf8');
const sheetName = twice.match(/- `sheetName`: `([^`]+)`/)?.[1];
const key = twice.match(/## Key\s+How to read: ([^\n]+)/)?.[1];
// the crosses' meaning: the page states it in its slug note (it left the Key on 2 Dec 2026)
const crossNote = twice.match(/- `slugNote`: `([^`]+)`/)?.[1];
if (!sheetName || !key || !crossNote) throw new Error('prep: 01-twice.md lost `sheetName`, `slugNote` or the Key paragraph');

// ---- where the film follows the page over film.md (critique 2, 2 Dec 2026) -----------------------------
// Each is checked, and listed in ADJUSTED so NOTES.md and the report can say what differs from film.md.
const adjusted: string[] = [];
// (a) beat 11: the axioms in the order the page and the slug print them (lean/STATUS.md), not typed
{
  const l = words[10].lines[1];
  const m = l?.match(/^axioms: (.+)$/);
  const typed = m ? m[1].split(',').map((x) => x.trim()) : [];
  if (!m || typed.length !== slug.axioms.length || !typed.every((a) => slug.axioms.includes(a))) throw new Error('prep: beat 11 no longer lists the axioms of lean/STATUS.md');
  const ordered = `axioms: ${slug.axioms.join(', ')}`;
  if (ordered !== l) { words[10].lines[1] = ordered; adjusted.push(`beat 11: axioms in the order of lean/STATUS.md and the slug ("${ordered}"; film.md has "${l}")`); }
}
// (b) beat 9: the third theorem's constant worded as the page words it (06-theorems.md, label cEta)
const theorems = readFileSync(path.join(root, 'site/content/06-theorems.md'), 'utf8');
{
  const cEta = theorems.match(/- `cEta`: `([^`]+)`/)?.[1];
  if (!cEta || !/C ≈ 6·10⁸²/.test(cEta)) throw new Error('prep: 06-theorems.md lost the cEta label "Cη, C ≈ 6·10⁸²"');
  const l = words[8].lines[1];
  if (l.includes('≤ 6·10⁸² η')) { words[8].lines[1] = l.replace('≤ 6·10⁸² η', `≤ ${cEta}`); adjusted.push(`beat 9: "≤ ${cEta}" as the page words the constant (film.md has "≤ 6·10⁸² η", true as a bound but readable as another constant)`); }
}
// (c) beat 7: the algebras named in words, as on sheet 4 (04-targets.md labels); film.md's first line,
// the symbols ℝ ℂ ℍ 𝕆, is not printed (the grammar sets no math symbols as display type)
const targets = readFileSync(path.join(root, 'site/content/04-targets.md'), 'utf8');
const label = (k: string) => { const v = targets.match(new RegExp('- `' + k + '`: `([^`]+)`'))?.[1]; if (!v) throw new Error(`prep: 04-targets.md lost the label ${k}`); return v; };
const PLATE_WORDS = { R: label('rowR'), C: label('rowC'), H: label('rowH'), O: label('rowO'), spin: label('rowSpin'), exceptional: label('exceptional') };
adjusted.push(`beat 7: the rows named in the page's words (${Object.values(PLATE_WORDS).join(', ')}); film.md's line "${words[6].lines[0]}" is not printed`);

const banner = '// Generated by tools/prep.ts from the repository; do not edit.\n';
writeFileSync(new URL('../src/data/words.ts', import.meta.url),
  banner + `export const WORDS: { n: number; beat: string; lines: string[] }[] = ${JSON.stringify(words, null, 2)};\n` +
  `export const SHEET_NAME = ${JSON.stringify(sheetName)};\nexport const KEY_TEXT = ${JSON.stringify(key)};\nexport const CROSS_TEXT = ${JSON.stringify(crossNote)};\n` +
  `export const PLATE_WORDS = ${JSON.stringify(PLATE_WORDS)};\nexport const ADJUSTED: string[] = ${JSON.stringify(adjusted, null, 2)};\n`);
writeFileSync(new URL('../src/data/slug.ts', import.meta.url),
  banner + `export const SLUG = ${JSON.stringify(slug, null, 2)};\n`);
for (const a of adjusted) console.error(`prep: follows the page: ${a}`);
console.error(`prep: 13 beats from film.md; slug ${slug.branch} ${slug.commit} · ${slug.axioms.join(', ')} · checked ${slug.checked}; the numbers agree with the engine`);
