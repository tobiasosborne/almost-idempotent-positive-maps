/**
 * Section 3, "Why the product turns Jordan": every word comes from site/content/03-jordan.md, every
 * number from the engine through site/core/section3.ts. This module only puts the two together.
 */
import { COLUMN_WORDS, HOLE3, jordanModel } from '../../../core/section3.ts';
import type { Coeffs, JordanModel, Section3State } from '../../../core/section3.ts';
import type { KeyId } from '../../../core/index.ts';
import type { Complex } from '../../../engine/index.ts';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';

const D = sections.find((d) => docNumber(d) === 3)!;
const tpl = (list: string, key: string) => template(D, list, key);

/** A label from the Labels list, as plain text. */
export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

export const text = {
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	body: D.prose['Body'] ?? [],
	caption: D.prose['Caption'] ?? []
};

export type KeyEntry = { id: KeyId | 'note'; text: string };
const KEY_NAMES: [string, KeyId][] = [
	['pink over cyan', 'pink-over-cyan'],
	['near-black', 'ink'],
	['pink', 'pink'],
	['green', 'green'],
	['cyan', 'cyan'],
	['yellow', 'yellow']
];

/** The colour bar, parsed from the Key paragraph: "How to read: name, meaning; …". */
export function keyEntries(): KeyEntry[] {
	const p = (D.prose['Key'] ?? [''])[0];
	const m = p.match(/^([^:]*):\s*(.*)$/);
	return (m ? m[2] : p).replace(/\.$/, '').split(/;\s*/).map((e): KeyEntry => {
		for (const [name, id] of KEY_NAMES) if (e.startsWith(name + ', ')) return { id, text: e.slice(name.length + 2) };
		return { id: 'note', text: e };
	});
}

const NAMES = ['1', 'X', 'Y', 'Z'];

/** A signed number with a true minus sign. */
const sgn = (x: number, n = 2) => {
	const s = Math.abs(x).toFixed(n);
	return Number(s) === 0 ? '0' : (x < 0 ? '−' : '') + s;
};

/** c₀·1 + c₁X + c₂Y + c₃Z, dropping terms that round to 0; '0' if all do. */
export function expansion(c: number[], n = 2): string {
	let out = '';
	c.forEach((x, k) => {
		const s = Math.abs(x).toFixed(n);
		if (Number(s) === 0) return;
		const term = k === 0 ? `${s}·1` : `${s}${NAMES[k]}`;
		out += out ? (x < 0 ? ` − ${term}` : ` + ${term}`) : (x < 0 ? `−${term}` : term);
	});
	return out || '0';
}

/** A complex combination j + i·t (j, t real coefficient lists), written compactly. */
export function product(z: Complex[]): string {
	const j = expansion(z.map((w) => w.re)), t = expansion(z.map((w) => w.im));
	if (t === '0') return j;
	if (j === '0') return `i(${t})`;
	return `${j} + i(${t})`;
}

const vec = (c: number[]) => `(${c.map((x) => sgn(x)).join(', ')})`;

/** The two models: the pair as given, and the pair the figure shows (transposed or not). */
export function models(st: Section3State): { given: JordanModel; shown: JordanModel } {
	const given = jordanModel({ ...st, transpose: false });
	return { given, shown: st.transpose ? jordanModel(st) : given };
}

const sameCoeffs = (x: Coeffs, y: Coeffs) => x.every((v, k) => Math.abs(v - y[k]) < 1e-12);

/** The live sentences beside the figure (HTML). */
export function sentences(st: Section3State, xy: { a: Coeffs; b: Coeffs }): string[] {
	const { given, shown } = models(st);
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	const out = [R('products', {
		j: num(product(given.jordan), 'exact'),
		comm: num(product(given.comm), 'err')
	})];
	if (st.transpose) {
		out.push(R('transposeOn', {
			rev: num(small(shown.reversed), 'exact'),
			kept: num(small(shown.kept), 'err'),
			jk: num(small(shown.jordanKept), 'exact')
		}));
	} else out.push(R('transposeOff'));
	if (sameCoeffs(st.a, xy.a) && sameCoeffs(st.b, xy.b)) out.push(R('qubitRange'));
	return out;
}

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

/** Small numbers (rounding residuals) in scientific notation; others fixed. */
export function small(x: number, plain = false): string {
	if (x === 0) return '0';
	if (Math.abs(x) >= 1e-3) return x.toFixed(3);
	if (plain) return x.toExponential(0).replace('-', '−');
	const [m, e] = x.toExponential(0).split('e');
	return `${m}·10${e.replace('-', '⁻').replace(/\d/g, (d) => '⁰¹²³⁴⁵⁶⁷⁸⁹'[Number(d)]).replace('+', '')}`;
}

/** The readout line at the head of the sheet. */
export function readoutLine(st: Section3State): ReadoutItem[] {
	const { given, shown } = models(st);
	const L = (k: string) => fillText(tpl('Readout line', k));
	return [
		{ name: L('jordan'), value: vec(given.jordan.map((z) => z.re)), tone: 'exact', highlight: false },
		{ name: L('half'), value: 'i' + vec(given.comm.map((z) => z.im / 2)), tone: 'err', highlight: false },
		{ name: L('commNorm'), value: given.commNorm.toFixed(3), tone: 'err', highlight: false },
		{ name: L('map'), value: L(st.transpose ? 'transpose' : 'none'), tone: '', highlight: false },
		{ name: L('defect'), value: String(shown.defect), tone: 'err', highlight: false },
		{ name: L('reversed'), value: small(shown.reversed), tone: shown.reversed < 1e-12 ? 'exact' : 'err', highlight: false },
		{ name: L('jordanKept'), value: small(shown.jordanKept), tone: 'exact', highlight: false }
	];
}

export const steps = { hole: String(HOLE3) };

export const columnWords = { ...COLUMN_WORDS, coefficient: (name: string) => label('coefficient', { name }) };
