/**
 * Section 4, "The genuine Jordan algebras": every word comes from site/content/04-targets.md, every
 * number from site/core/section4.ts (dimensions counted from the strokes the plate prints).
 */
import { COMPONENTS, dimension } from '../../../core/section4.ts';
import type { Field, Member } from '../../../core/section4.ts';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';
import type { Doc } from './content.ts';

const D = sections.find((d) => docNumber(d) === 4)!;
const tpl = (list: string, key: string) => template(D, list, key);

export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

export const text = {
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	body: D.prose['Body'] ?? [],
	caption: D.prose['Caption'] ?? []
};

/** One entry of a sheet's colour bar: a swatch kind and its words (HTML). */
export type SheetKeyEntry = { swatch: string; text: string };

/**
 * A Key paragraph "How to read: name, meaning; …" split into entries. An entry whose name is one
 * of `names` gets that swatch; any other entry is a note about the registration marks.
 */
export function sheetKey(doc: Doc, names: [string, string][]): SheetKeyEntry[] {
	const p = (doc.prose['Key'] ?? [''])[0];
	const m = p.match(/^([^:]*):\s*(.*)$/);
	return (m ? m[2] : p).replace(/\.$/, '').split(/;\s*/).map((e) => {
		for (const [name, swatch] of names) if (e.startsWith(name + ', ')) return { swatch, text: e.slice(name.length + 2) };
		return { swatch: 'reg', text: e };
	});
}

export const key = sheetKey(D, [['green', 'green'], ['one stroke', 'stroke']]);

export const rowName = (f: Field) => label(`row${f}`);

/** The name of a member's family, for the readout line and the sentences. */
export function familyName(x: Member): string {
	return x.kind === 'spin' ? label('familySpin') : label(`family${x.field}`);
}

export function memberCaption(x: Member): string {
	return x.kind === 'spin' ? label('memberM', { m: String(x.m) }) : label('memberN', { n: String(x.n) });
}

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

/** The readout line: the member pressed, its size, k, the count of strokes, the dimension. */
export function readoutLine(x: Member): ReadoutItem[] {
	const L = (k: string) => fillText(tpl('Readout line', k));
	const d = String(dimension(x));
	if (x.kind === 'spin') {
		return [
			{ name: L('family'), value: familyName(x), tone: '', highlight: false },
			{ name: L('sizeSpin'), value: String(x.m), tone: '', highlight: false },
			{ name: L('k'), value: L('none'), tone: '', highlight: false },
			{ name: L('ruleSpin'), value: `1 + ${x.m}`, tone: '', highlight: false },
			{ name: L('dim'), value: d, tone: 'exact', highlight: false }
		];
	}
	const k = COMPONENTS[x.field];
	const pairs = (x.n * (x.n - 1)) / 2;
	return [
		{ name: L('family'), value: familyName(x), tone: '', highlight: false },
		{ name: L('size'), value: String(x.n), tone: '', highlight: false },
		{ name: L('k'), value: String(k), tone: '', highlight: false },
		{ name: L('rule'), value: `${x.n} + ${k}·${pairs}`, tone: '', highlight: false },
		{ name: L('dim'), value: d, tone: 'exact', highlight: false }
	];
}

/** The live sentences beside the plate (HTML): at most three. */
export function sentences(x: Member): string[] {
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	const dim = num(String(dimension(x)), 'exact');
	if (x.kind === 'spin') {
		const v = { m: num(String(x.m)), mPlusOne: dim };
		return [R('spinDimension', v), R('spinRule', v), R('special')];
	}
	const k = COMPONENTS[x.field], pairs = (x.n * (x.n - 1)) / 2;
	const out = [R('dimension', { family: familyName(x), n: num(String(x.n)), dim })];
	out.push(x.n === 1 ? R('dimensionRuleOne') : R('dimensionRule', { n: num(String(x.n)), k: num(String(k)), pairs: num(String(pairs)), dim }));
	out.push(x.field === 'O' ? R('albert') : R('special'));
	return out;
}
