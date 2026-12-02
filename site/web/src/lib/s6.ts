/**
 * Section 6, "The three theorems, stated plainly": every word from site/content/06-theorems.md,
 * every number from the engine's constants through site/core/section6.ts; the statements plate is
 * the content's Statements block, typeset by site/core/plate.ts without changing a character.
 */
import { holeExponents, reading, sciFormat } from '../../../core/section6.ts';
import type { Reading, Sci } from '../../../core/section6.ts';
import { statementClauses } from '../../../core/plate.ts';
import type { KeyId } from '../../../core/furniture.ts';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';
import type { ReadoutItem } from './s1.ts';

const D = sections.find((d) => docNumber(d) === 6)!;
const tpl = (list: string, key: string) => template(D, list, key);

export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

const rawFiles = import.meta.glob('../../../content/06-*.md', { query: '?raw', import: 'default', eager: true }) as Record<string, string>;
const raw = Object.values(rawFiles)[0];

/** The raw Markdown of a `## Section` of the content file. */
function rawSection(name: string): string {
	const m = raw.split(/^## /m).find((b) => b.startsWith(name + '\n'));
	if (!m) throw new Error(`content: 06 has no ${name}`);
	return m.slice(name.length + 1);
}

export const clauses = statementClauses(rawSection('Statements'));

export const holes = holeExponents().length;

export const text = {
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	body: D.prose['Body'] ?? [],
	caption: (D.prose['Caption'] ?? []).map((p) => p.replace('{holes}', holes.toLocaleString('en-GB')))
};

export type KeyEntry = { id: KeyId | 'note'; text: string };
const KEY_NAMES: [string, KeyId][] = [['near-black', 'ink'], ['pink', 'pink'], ['green', 'green'], ['cyan', 'cyan'], ['yellow', 'yellow']];

export function keyEntries(): KeyEntry[] {
	const p = (D.prose['Key'] ?? [''])[0];
	const m = p.match(/^([^:]*):\s*(.*)$/);
	return (m ? m[2] : p).replace(/\.$/, '').split(/;\s*/).map((e): KeyEntry => {
		for (const [name, id] of KEY_NAMES) if (e.startsWith(name + ', ')) return { id, text: e.slice(name.length + 2) };
		return { id: 'note', text: e };
	});
}

const H = (s: Sci, sig = 3) => sciFormat(s, sig, true);
const T = (s: Sci, sig = 3) => sciFormat(s, sig, false);

/** The live sentences (HTML): the first theorem, the third, the lower bound. */
export function sentences(r: Reading): string[] {
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	const out: string[] = [];
	if (!r.first) out.push(R('firstOut'));
	else if (r.bites) out.push(R('first', { fourEta: num(T(r.fourEta, 4)), bound485: num(T(r.bound485, 4), 'err') }));
	else out.push(R('firstVacuous', { bound485: num(T(r.bound485, 4), 'err') }));
	if (r.third) out.push(R('third', { boundC: num(T(r.boundC), 'err') }));
	else out.push(R('thirdOut', { decades: num(r.decades.toFixed(1)) }));
	out.push(R('lowerBound', { eta: num(T(r.eta)), etaOver8: num(T(r.lower), 'err') }));
	return out;
}

/** The readout line; values are HTML (exponents as <sup>, which the number face sets from its own digits). */
export function readoutLine(r: Reading): ReadoutItem[] {
	const L = (k: string) => fillText(tpl('Readout line', k));
	const T = (s: Sci, sig = 3) => sciFormat(s, sig, true);
	const yn = (b: boolean) => L(b ? 'applies' : 'notApplies');
	return [
		{ name: L('eta'), value: T(r.eta), tone: '', highlight: false },
		{ name: L('first'), value: yn(r.first), tone: '', highlight: r.first },
		{ name: L('four'), value: r.first ? T(r.fourEta, 4) : L('noClaim'), tone: 'err', highlight: false },
		{ name: L('b485'), value: r.first ? T(r.bound485, 4) : L('noClaim'), tone: 'err', highlight: false },
		{ name: L('second'), value: yn(r.second), tone: '', highlight: r.second },
		{ name: L('third'), value: yn(r.third), tone: '', highlight: r.third },
		{ name: L('cEta'), value: r.third ? T(r.boundC) : L('noClaim'), tone: 'err', highlight: false },
		{ name: L('lower'), value: T(r.lower), tone: 'err', highlight: false },
		{ name: L('decades'), value: r.decades.toFixed(1), tone: '', highlight: false }
	];
}

export const rulerWords = {
	top: label('top'),
	sixteenth: label('sixteenth'),
	bite: label('bite'),
	worked: label('worked'),
	second: label('secondTrack'),
	third: label('thirdTrack'),
	eta: 'η',
	bounds: { four: label('bFour'), '485': label('b485'), C: label('bC'), lower: label('bLower') },
	rowStart: (e: number) => `10${String(e).split('').map((c) => ({ '-': '⁻', '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹' })[c] ?? c).join('')}`
};

export { reading, H as fmtHtml, T as fmtText };
