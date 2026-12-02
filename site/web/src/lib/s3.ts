/**
 * Section 3, "Why the product turns Jordan": every word comes from site/content/03-jordan.md, every
 * number from the engine through site/core/section3.ts. This module only puts the two together.
 */
import { MATRIX_WORDS, DISC_WORDS, jordanModel } from '../../../core/section3.ts';
import type { DiscPt, JordanModel, Section3State } from '../../../core/section3.ts';
import type { KeyId } from '../../../core/index.ts';
import { docNumber, fill, fillText, sections, template } from './content.ts';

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

/** Small numbers (rounding residuals) in scientific notation; others fixed. */
export function small(x: number, plain = false): string {
	if (x === 0) return '0';
	if (Math.abs(x) >= 1e-3) return x.toFixed(3);
	if (plain) return x.toExponential(0).replace('-', '−');
	const [m, e] = x.toExponential(0).split('e');
	return `${m}·10${e.replace('-', '⁻').replace(/\d/g, (d) => '⁰¹²³⁴⁵⁶⁷⁸⁹'[Number(d)]).replace('+', '')}`;
}

const same = (p: DiscPt, q: DiscPt) => Math.abs(p[0] - q[0]) < 1e-12 && Math.abs(p[1] - q[1]) < 1e-12;

/** The one live sentence beside the figure (HTML), chosen by the state. */
export function sentence(st: Section3State, m: JordanModel, xy: { a: DiscPt; b: DiscPt }): string {
	const R = (k: string) => fill(tpl('Readouts', k));
	if (st.transpose) return R('transposeOn');
	if (same(st.a, xy.a) && same(st.b, xy.b)) return R('qubitRange');
	if (m.commNorm < 1e-9) return R('commuting');
	return R('general');
}

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

/** Rounding to zero is shown as 0: these identities are exact. */
const exact = (x: number) => (x < 1e-12 ? '0' : x.toFixed(3));

/** The readout line at the head of the sheet. */
export function readoutLine(st: Section3State, m: JordanModel): ReadoutItem[] {
	const L = (k: string) => fillText(tpl('Readout line', k));
	return [
		{ name: L('commNorm'), value: exact(m.commNorm), tone: m.commNorm < 1e-12 ? 'exact' : 'err', highlight: false },
		{ name: L('map'), value: L(st.transpose ? 'transpose' : 'none'), tone: '', highlight: false },
		{ name: L('defect'), value: String(m.defect), tone: m.defect > 0 ? 'err' : 'exact', highlight: false },
		{ name: L('reversed'), value: exact(m.reversed), tone: m.reversed < 1e-12 ? 'exact' : 'err', highlight: false },
		{ name: L('jordanKept'), value: exact(m.jordanKept), tone: 'exact', highlight: false }
	];
}

export { jordanModel };
export const matrixWords = MATRIX_WORDS;
export const discWords = DISC_WORDS;
