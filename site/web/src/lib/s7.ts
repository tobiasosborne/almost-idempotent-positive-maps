/**
 * Section 7, "One dimension short": every word comes from site/content/07-one-short.md, every
 * number from site/data/spin-family.json (precomputed from the engine by
 * site/tools/build-spin-family.ts, because the full-norm search at k = 6 takes seconds).
 */
import data from '../../../data/spin-family.json';
import { fmt } from '../../../core/geometry.ts';
import { AXIS_STEP } from '../../../core/section7.ts';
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
	caption: (D.prose['Caption'] ?? []).map((p) => p.replace('{step}', String(AXIS_STEP)))
};

export const key = sheetKey(D, [['near-black', 'ink'], ['pink', 'pink'], ['green', 'green']]);

export function rowWords(r: SpinRow): RowWords {
	return {
		rowK: label('rowK', { k: String(r.k) }),
		rowN: label('rowN', { n: String(r.n), twoToK: String(r.twoToK) }),
		rowM: label('rowM', { m: String(r.m) }),
		legendSa: label('legendSa', { v: F(r.defectHermitian.value) }),
		legendFull: label('legendFull', { lo: F(r.defectFull.lower.value), hi: F(r.defectFull.upper.value) }),
		legendBound: label('legendBound', { v: F(r.defectBound.value) })
	};
}

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

export function readoutLine(r: SpinRow): ReadoutItem[] {
	const L = (k: string, v?: Record<string, string>) => fillText(tpl('Readout line', k), v);
	return [
		{ name: L('k'), value: String(r.k), tone: '', highlight: false },
		{ name: L('m'), value: String(r.m), tone: '', highlight: false },
		{ name: L('n'), value: String(r.n), tone: '', highlight: false },
		{ name: L('bound'), value: `≤ ${F(r.defectBound.value)}`, tone: 'err', highlight: false },
		{ name: L('sa'), value: F(r.defectHermitian.value), tone: 'err', highlight: false },
		{ name: L('full'), value: `${F(r.defectFull.lower.value)} – ${F(r.defectFull.upper.value)}`, tone: 'err', highlight: false },
		{ name: L('dist'), value: L('atLeast', { v: fmt(r.distanceBound.value, 4) }), tone: 'exact', highlight: false }
	];
}

export function sentences(r: SpinRow): string[] {
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	return [
		R('member', { k: num(String(r.k)), m: num(String(r.m)), n: num(String(r.n)), twoToK: num(String(r.twoToK)) }),
		R('defect', {
			bound: num(F(r.defectBound.value), 'err'),
			defectSa: num(F(r.defectHermitian.value), 'err'),
			lo: num(F(r.defectFull.lower.value), 'err'),
			hi: num(F(r.defectFull.upper.value), 'err')
		}),
		R('distance')
	];
}

export const simplexLine = fill(tpl('Readouts', 'simplex'));

/** Axis numbers: 0, 0.1, 0.2, 0.3 (the 1/3 is labelled by the green edge). */
export const axisMarks = [0, 0.1, 0.2, 0.3].map((d) => ({ d, text: d === 0 ? label('axis0') : fmt(d, 1) }));
