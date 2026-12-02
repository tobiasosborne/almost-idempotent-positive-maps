/**
 * Section 5, "Cutting along a projection": every word comes from site/content/05-peirce.md, every
 * number from the engine through site/core/section5.ts. This module only puts the two together.
 */
import { GRID_WORDS, HOLE5, PAD_WORDS, blockOf, cellEntries, unitV } from '../../../core/section5.ts';
import type { PeirceModel, Section5State } from '../../../core/section5.ts';
import type { KeyId } from '../../../core/index.ts';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';
import { small } from './s3.ts';

const D = sections.find((d) => docNumber(d) === 5)!;
const tpl = (list: string, key: string) => template(D, list, key);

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

export function keyEntries(): KeyEntry[] {
	const p = (D.prose['Key'] ?? [''])[0];
	const m = p.match(/^([^:]*):\s*(.*)$/);
	return (m ? m[2] : p).replace(/\.$/, '').split(/;\s*/).map((e): KeyEntry => {
		for (const [name, id] of KEY_NAMES) if (e.startsWith(name + ', ')) return { id, text: e.slice(name.length + 2) };
		return { id: 'note', text: e };
	});
}

/** The largest rounding residual of the identities the sheet checks. */
export function worst(m: PeirceModel): number {
	return Math.max(...Object.values(m.residuals));
}

const size = (r: number, c: number) => `${r}×${c}`;

/** The live sentences beside the figure (HTML). */
export function sentences(st: Section5State, m: PeirceModel): string[] {
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	const r = st.rank, q = 3 - r;
	let big = 0, bigHalf = 0;
	for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
		if (blockOf(r, i, j) !== 0.5) continue;
		const e = cellEntries(m, r, i, j);
		big = Math.max(big, Math.hypot(e.a.re, e.a.im));
		bigHalf = Math.max(bigHalf, Math.hypot(e.product.re, e.product.im));
	}
	return [
		R('pieces', { rank: num(String(r)), n1: num(size(r, r)), nHalf: num(`${size(r, q)}, ${size(q, r)}`), n0: num(size(q, q)) }),
		R('half', { big: num(big.toFixed(3)), bigHalf: num(bigHalf.toFixed(3), 'exact') }),
		R('check', { residual: num(small(worst(m)), 'err') })
	];
}

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

export function readoutLine(st: Section5State, m: PeirceModel): ReadoutItem[] {
	const L = (k: string) => fillText(tpl('Readout line', k));
	const v = unitV(st.v).map((x) => (x < 0 ? '−' : '') + Math.abs(x).toFixed(2));
	const r = m.residuals;
	return [
		{ name: L('rank'), value: String(st.rank), tone: '', highlight: false },
		{ name: L('v'), value: `(${v.join(', ')})`, tone: '', highlight: false },
		{ name: L('idem'), value: small(r.idempotent, true), tone: 'err', highlight: false },
		{ name: L('one'), value: small(r.one, true), tone: 'err', highlight: false },
		{ name: L('half'), value: small(r.half, true), tone: 'err', highlight: false },
		{ name: L('zero'), value: small(r.zero, true), tone: 'err', highlight: false },
		{ name: L('sum'), value: small(r.sum, true), tone: 'err', highlight: false }
	];
}

export const steps = { hole: String(HOLE5) };

export const gridWords = { ...GRID_WORDS, a: label('gridA'), pa: label('gridPA') };
export const padWords = PAD_WORDS;
