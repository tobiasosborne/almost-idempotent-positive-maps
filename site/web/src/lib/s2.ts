/**
 * Section 2, "The exact projection nearby": every word from site/content/02-exact-nearby.md, every
 * number from the engine through site/core/exact.ts. This module only puts the two together.
 */
import { fmt } from '../../../core/geometry.ts';
import { exact, EXACT_PRESETS, N1_THRESHOLD } from '../../../core/exact.ts';
import type { ExactModel, ExactState } from '../../../core/exact.ts';
import { sci, segmentEnds, xzBlock } from '../../../core/section2.ts';
import type { KeyId } from '../../../core/furniture.ts';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';
import type { ReadoutItem } from './s1.ts';

const D = sections.find((d) => docNumber(d) === 2)!;
const tpl = (list: string, key: string) => template(D, list, key);

/** A label from the Labels list, as plain text. */
export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

export const text = {
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	body: (D.prose['Body'] ?? []).map((p) => p.replace(/\^\(([^()]*)\)/g, '<sup>$1</sup>')),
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

const lamList = (ls: number[]) => ls.map((l) => fmt(l, 3)).join(', ');

/** How far P's image reaches outside the ball in the side view (P's x–z block has norm above 1). */
export function pOvershoot(m: ExactModel): number | null {
	if (!m.TP || m.pPositive !== false) return null;
	const [a] = segmentEnds(xzBlock(m.TP));
	return Math.hypot(a[0], a[1]) - 1;
}

/**
 * The live sentences beside the figure (HTML): only the caveats, at most two. The numbers
 * themselves are in the readout line, the eigenvalues in the snap, and P in the presets row.
 */
export function sentences(m: ExactModel): string[] {
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	const out: string[] = [];
	const eta = num(fmt(m.eta, 4), 'err');
	const dist = m.distP === null ? '' : num(sci(m.distP), 'err');
	if (!m.converged) return [R('formulaFails', { eta })];
	if (!m.phiPositive) out.push(R('phiNotPositive', { dist }));
	else if (m.eta >= 0.25) out.push(R('quarter', { eta, dist }));
	else if (m.eta > N1_THRESHOLD) out.push(R('aboveThreshold', { eta }));
	const over = pOvershoot(m);
	if (over !== null) out.push(R('pNotPositive', { by: num(fmt(over, 3), 'err') }));
	return out;
}

/** The readout line at the head of the sheet. */
export function readoutLine(m: ExactModel): ReadoutItem[] {
	const L = (k: string) => fillText(tpl('Readout line', k));
	const yn = (b: boolean | null) => (b === null ? L('undefined') : L(b ? 'yes' : 'no'));
	const dist = m.distP === null ? L('undefined') : `${fmt(m.distP, 3)} ${m.distP <= m.bound4 ? '≤' : '>'} ${fmt(m.bound4, 4)}`;
	return [
		{ name: L('eta'), value: fmt(m.eta, 4), tone: 'err', highlight: false },
		{ name: L('range'), value: L(m.inside ? 'inside' : 'outside'), tone: '', highlight: m.inside },
		{ name: L('dist'), value: dist, tone: '', highlight: m.inside },
		{ name: L('steps'), value: m.converged ? String(m.iterates.length - 1) : L('undefined'), tone: '', highlight: false },
		{ name: L('series'), value: m.seriesGap === null ? L('notSummed') : m.seriesGap === 0 ? '0' : m.seriesGap.toExponential(1).replace('-', '−'), tone: '', highlight: false },
		{ name: L('phiPos'), value: yn(m.phiPositive), tone: '', highlight: false },
		{ name: L('pPos'), value: yn(m.pPositive), tone: m.pPositive ? 'exact' : '', highlight: false }
	];
}

export const presetNames: Record<string, string> = {
	worked: label('presetWorked'),
	plane: label('presetPlane'),
	line: label('presetLine'),
	tilted: label('presetTilted'),
	oblique: label('presetOblique'),
	past: label('presetPast'),
	half: label('presetHalf')
};

export const presets = EXACT_PRESETS.map((p) => ({ key: p.key, name: presetNames[p.key] ?? p.key }));

export const figureWords = {
	snap: {
		linTitle: label('linTitle'),
		decTitle: label('decTitle'),
		defectTitle: label('defectTitle'),
		phi: label('rowPhi'),
		p: label('rowP'),
		gap: (n: number) => label('gap', { n: String(n) }),
		noLimit: label('noLimit'),
		exactZero: '0'
	}
};

/** The model of a state (re-exported for the component). */
export const model = (s: ExactState) => exact(s);
