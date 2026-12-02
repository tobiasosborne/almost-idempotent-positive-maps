/**
 * Section 1, "Doing it twice": every word comes from site/content/00-front.md and 01-twice.md,
 * every number from the engine through site/core/press.ts. This module only puts the two together.
 */
import { applyT, fmt, HOLE_STEP, sixStretch, STRIP_STEP } from '../../../core/index.ts';
import type { BlochPt, KeyId, Press } from '../../../core/index.ts';
import { docNumber, fill, fillText, front, num, sections, template } from './content.ts';

const D = sections.find((d) => docNumber(d) === 1)!;
const tpl = (list: string, key: string) => template(D, list, key);

/** A label from the Labels list, as plain text. */
export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

export const text = {
	title: front.title,
	plain: front.prose['Lead'] ?? [],
	subtitle: front.prose['Subtitle'] ?? [],
	opening: front.prose['Opening'] ?? [],
	credit: front.prose['Credit'] ?? [],
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	body: D.prose['Body'] ?? [],
	caption: D.prose['Caption'] ?? []
};

/** The colour bar, parsed from the Key paragraph: "How to read: name, meaning; …". */
export type KeyEntry = { id: KeyId | 'note'; text: string };

const KEY_NAMES: [string, KeyId][] = [
	['pink over cyan', 'pink-over-cyan'],
	['near-black', 'ink'],
	['pink', 'pink'],
	['green', 'green'],
	['cyan', 'cyan'],
	['yellow', 'yellow']
];

export function keyEntries(): { lead: string; entries: KeyEntry[] } {
	const p = (D.prose['Key'] ?? [''])[0];
	const m = p.match(/^([^:]*):\s*(.*)$/);
	const lead = m ? m[1] : '';
	const entries = (m ? m[2] : p).replace(/\.$/, '').split(/;\s*/).map((e): KeyEntry => {
		for (const [name, id] of KEY_NAMES) {
			if (e.startsWith(name + ', ')) return { id, text: e.slice(name.length + 2) };
		}
		return { id: 'note', text: e };
	});
	return { lead, entries };
}

/**
 * The live sentences beside the figure (HTML): at most three, and none that repeats a number the
 * readout line already prints, except the 485η sentence, whose caveat is the point.
 */
export function sentences(p: Press): string[] {
	const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
	const out: string[] = [];
	if (p.TP === null) {
		out.push(R('outOfRange'), R('exactUndefined', { delta: num(fmt(p.delta, 3)) }));
		return out;
	}
	if (p.distP === 0) out.push(R('exactItself'));
	else if (!p.inside) out.push(R('outOfRange'), R('exactNoClaim'));
	else out.push(R(p.TP[2][2] === 0 ? 'exactFlat' : 'exactIdentity'));
	if (p.inside && p.rangeError !== null) {
		out.push(R(p.bound485 >= 1 ? 'jordanWeak' : 'jordanBites', { bound: num(fmt(p.bound485, 2)), err: num(fmt(p.rangeError, 4), 'exact') }));
	}
	return out;
}

/** Where the point goes, for the line under the magnified view (HTML). */
export function pointLine(p: Press, point: BlochPt): string {
	const [x, z] = point;
	const once = applyT(p.T, [x, 0, z]), twice = applyT(p.T2, [x, 0, z]);
	return fill(tpl('Readouts', 'point'), {
		x: num(fmt(x, 2)), y: num('0'), z: num(fmt(z, 2)),
		z1: num(fmt(once[2], 3)), z2: num(fmt(twice[2], 4), 'err'),
		gap: num(fmt(Math.abs(once[2] - twice[2]), 4), 'err')
	});
}

export type ReadoutItem = { name: string; value: string; tone: '' | 'err' | 'exact'; highlight: boolean };

/** The readout line at the head of the sheet. */
export function readoutLine(p: Press): ReadoutItem[] {
	const L = (k: string) => fillText(tpl('Readout line', k));
	const dist = p.distP === null
		? L('undefined')
		: `${fmt(p.distP, 3)} ${p.distP <= p.bound4 ? '≤' : '>'} ${fmt(p.bound4, 4)}`;
	return [
		{ name: L('delta'), value: fmt(p.delta, 3), tone: '', highlight: false },
		{ name: L('delta2'), value: fmt(p.T2[2][2], 4), tone: '', highlight: false },
		{ name: L('eta'), value: fmt(p.eta, 4), tone: 'err', highlight: false },
		{ name: L('range'), value: L(p.inside ? 'inside' : 'outside'), tone: '', highlight: p.inside },
		{ name: L('dist'), value: dist, tone: '', highlight: false },
		{ name: L('bound'), value: fmt(p.bound485, 2), tone: '', highlight: false },
		{ name: L('rangeError'), value: p.rangeError === null ? L('undefined') : fmt(p.rangeError, 4), tone: 'exact', highlight: false },
		{ name: L('cp'), value: L(p.cp ? 'yes' : 'no'), tone: '', highlight: false }
	];
}

/** Hole steps as the captions state them. */
export const steps = {
	across: fmt(HOLE_STEP, 1),
	height: (K: number) => String(Number((HOLE_STEP / K).toPrecision(3))),
	strip: fmt(STRIP_STEP, 2),
	sixK: sixStretch()
};

export const figureWords = {
	ball: {
		ball: label('figBall'),
		point: label('figPoint'),
		pDisc: label('figPDisc'),
		pIdentity: label('figPAll'),
		window: (K: number) => label('figWindow', { K: String(K) })
	},
	mag: {
		once: (h: string) => label('figOnce', { h }),
		twice: (h: string) => label('figTwice', { h }),
		exact: (h: string) => label('figExact', { h }),
		bracket: (eta: string) => label('figBracket', { eta })
	}
};
