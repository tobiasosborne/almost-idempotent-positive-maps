/**
 * Section 7, "One dimension short": every word comes from site/content/07-one-short.md, every
 * number from site/data/spin-family.json (precomputed from the engine by
 * site/tools/build-spin-family.ts, because the full-norm search at k = 6 takes seconds).
 */
import data from '../../../data/spin-family.json';
import { fmt } from '../../../core/geometry.ts';
import type { RowWords, SpinRow } from '../../../core/section7.ts';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';
import { sheetKey } from './s4.ts';

const D = sections.find((d) => docNumber(d) === 7)!;
const tpl = (list: string, key: string) => template(D, list, key);

export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

export const rows: SpinRow[] = data.spin;
export const third: number = rows[0].distanceBound.value;

const F = (x: number) => fmt(x, 4);

export const text = {
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	body: D.prose['Body'] ?? [],
	caption: D.prose['Caption'] ?? []
};

export const key = sheetKey(D, [['near-black', 'ink'], ['pink', 'pink'], ['green', 'green']]);

export const rowWords = (r: SpinRow): RowWords => ({ row: label('row', { n: String(r.n) }) });

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

/** The readout line for the pressed row: every number, each named as bound, exact or bracket. */
export function readoutLine(r: SpinRow): ReadoutItem[] {
	const L = (k: string, v?: Record<string, string>) => fillText(tpl('Readout line', k), v);
	return [
		{ name: L('k'), value: String(r.k), tone: '', highlight: false },
		{ name: L('m'), value: String(r.m), tone: '', highlight: false },
		{ name: L('n'), value: String(r.n), tone: '', highlight: false },
		{ name: L('sa'), value: F(r.defectHermitian.value), tone: 'err', highlight: false },
		{ name: L('full'), value: `${F(r.defectFull.lower.value)} – ${F(r.defectFull.upper.value)}`, tone: 'err', highlight: false },
		{ name: L('bound'), value: `≤ ${F(r.defectBound.value)}`, tone: 'err', highlight: false },
		{ name: L('dist'), value: L('atLeast', { v: fmt(r.distanceBound.value, 4) }), tone: 'exact', highlight: false }
	];
}

/** The one live sentence: what the pressed row is, and why it is one short. */
export function sentence(r: SpinRow): string {
	return fill(tpl('Readouts', 'member'), { k: num(String(r.k)), m: num(String(r.m)), n: num(String(r.n)), twoToK: num(String(r.twoToK)) });
}

export const simplexLine = fill(tpl('Readouts', 'simplex'));

/** Axis numbers: 0, 0.1, 0.2, and the proved 1/3 at the green edge. */
export const axisMarks = [
	...[0, 0.1, 0.2].map((d) => ({ d, text: d === 0 ? label('axis0') : fmt(d, 1) })),
	{ d: third, text: label('axisThird') }
];
