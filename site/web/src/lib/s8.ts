/**
 * Section 8, "How sure we are": every word comes from site/content/08-how-sure.md, every fact from
 * site/data/ (through site/core/section8.ts) or from slug.json. This module only puts them together.
 */
import {
	axiomNames, contentKey, cone, counts, LEMMAS, markKind, PRINT_AXIOMS, THEOREMS
} from '../../../core/section8.ts';
import type { Lemma, MarkKind, ProofMapWords, Theorem } from '../../../core/section8.ts';
import countsData from '../../../data/counts.json';
import slug from './slug.json';
import { docNumber, fill, fillText, num, sections, template } from './content.ts';

const D = sections.find((d) => docNumber(d) === 8)!;
const tpl = (list: string, key: string) => template(D, list, key);

/** A label from the Labels list, as plain text. */
export const label = (key: string, values?: Record<string, string>) => fillText(tpl('Labels', key), values);

const C = counts();
const withCounts = (p: string) => p.replace('{lemmas}', String(C.lemmas)).replace('{theorems}', String(C.theorems));

export const text = {
	heading: D.title,
	lead: D.prose['Lead'] ?? [],
	authorship: D.prose['Authorship'] ?? [],
	body: D.prose['Body'] ?? [],
	caption: (D.prose['Caption'] ?? []).map(withCounts),
	captionTall: (D.prose['Caption tall'] ?? []).map(withCounts)
};

export const words: ProofMapWords = {
	bands: { N1: label('bandN1'), N2: label('bandN2'), N3: label('bandN3'), Side: label('bandSide') },
	theorems: Object.fromEntries(THEOREMS.map((t) => [t.short, label(contentKey(t.short))]))
};

/** Short band names for the tall arrangement: the last word of each band name ("theorem" dropped). */
export const wordsTall: ProofMapWords = {
	bands: Object.fromEntries(Object.entries(words.bands).map(([k, v]) => [k, v.replace(/^listed under the /, '')])),
	theorems: words.theorems
};

/** The key, parsed from the Key paragraph: "How to read: name, meaning; …". */
export type KeyItem = { glyph: MarkKind | 'join' | 'family' | 'cycle' | 'cross'; name: string; text: string };
const GLYPHS: [string, KeyItem['glyph']][] = [
	['square', 'theorem'], ['disc', 'lean'], ['ink ring alone', 'paper'], ['thin ring', 'thin'], ['dashed ring', 'search'],
	['dotted line', 'family'], ['bowed line', 'cycle'], ['line', 'join'], ['crosses in register', 'cross']
];
export function keyItems(): { lead: string; items: KeyItem[] } {
	const p = (D.prose['Key'] ?? [''])[0];
	const m = p.match(/^([^:]*):\s*(.*)$/);
	const lead = m ? m[1] : '';
	const items = (m ? m[2] : p).replace(/\.$/, '').split(/;\s*(?=(?:square|disc|ink ring alone|thin ring|dashed ring|line|dotted line|bowed line|crosses in register),)/).map((e): KeyItem => {
		for (const [name, glyph] of GLYPHS) {
			if (e.startsWith(name + ', ')) return { glyph, name, text: e.slice(name.length + 2) };
		}
		throw new Error(`content: key entry not understood: ${e}`);
	});
	return { lead, items };
}

/** The readout line at the head of the sheet: counts, each named by its counting rule. */
export function readoutLine() {
	const L = (k: string) => fillText(tpl('Readout line', k));
	return [
		{ name: L('lemmas'), value: String(C.lemmas), tone: '' as const, highlight: false },
		{ name: L('accepted'), value: String(C.accepted), tone: '' as const, highlight: false },
		{ name: L('lean'), value: String(C.lean), tone: 'exact' as const, highlight: false },
		{ name: L('dropped'), value: String(C.dropped), tone: '' as const, highlight: false },
		{ name: L('searches'), value: String(C.searches), tone: '' as const, highlight: false },
		{ name: L('theorems'), value: String(C.theorems), tone: 'exact' as const, highlight: false },
		{ name: L('axioms'), value: String(C.axioms), tone: '' as const, highlight: false }
	];
}

const R = (k: string, v: Record<string, string> = {}) => fill(tpl('Readouts', k), v);
const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const code = (s: string) => `<code>${esc(s)}</code>`;
const shortFile = (f: string) => f.replace(/^lean\/AlmostIdempotent\//, '');
const shortName = (n: string) => n.replace(/^AlmostIdempotent\./, '');
const and = (xs: string[]) => (xs.length <= 1 ? xs.join('') : `${xs.slice(0, -1).join(', ')}${fillText(tpl('Readouts', 'and'))}${xs[xs.length - 1]}`);
const byId = new Map(LEMMAS.map((l) => [l.id, l]));
const plainHeadline: Record<string, string> = {
	'first-theorem': label('n1'), 'second-theorem': label('n2'), 'third-theorem': label('n3'),
	'lower-bound': label('n3LowerBound'), 'side-result': label('bandSide').replace(/^listed under the /, '')
};

function status(l: Lemma): string {
	if (l.status === 'accepted') return R('stAccepted');
	if (l.status === 'draft') return R('stDraft');
	if (l.status === 'superseded') return R('stSuperseded');
	if (l.status === 'explored') return R('stExplored');
	if (l.status === 'off-path') return R(/not reviewed/.test(l.statusRaw) ? 'stOffPathDraft' : 'stOffPath');
	throw new Error(`section 8: status ${l.status} has no wording`);
}

/** The live sentences beside the map (HTML), for the pressed mark, in reading order (at most three). */
export function sentences(selected: string | null): string[] {
	if (!selected) return [R('none')];
	const th = THEOREMS.find((t) => t.name === selected);
	if (th) return theoremSentences(th);
	const l = byId.get(selected);
	if (!l) return [R('none')];
	const out: string[] = [];
	const route = l.serves.length ? R('routeServes', { list: esc(and(l.serves.map((s) => plainHeadline[s] ?? s))) }) : R('routeNone');
	out.push(R('lemmaHead', { label: `<b>${esc(l.label)}</b>`, status: status(l), route }));
	const uses: string[] = [];
	uses.push(l.uses.length ? R('uses', { list: esc(and(l.uses.map((u) => byId.get(u)!.label.toLowerCase()))) }) : R('usesNone'));
	if (l.usesFamily.length) uses.push(R('usesFamily', { list: esc(and(l.usesFamily.map((u) => byId.get(u)!.label.toLowerCase()))) }));
	if (l.externalInputs.length) uses.push(R('inputs', { list: esc(l.externalInputs.join('; ')) }));
	out.push(uses.join(' '));
	out.push(leanSentence(l));
	return out;
}

function leanSentence(l: Lemma): string {
	const L = l.lean;
	if (!L.established) return R('leanNone');
	const parts: string[] = [];
	const files = [...new Set([...L.files, ...L.declarations.map((d) => d.file)])];
	if (L.declarations.length === 1) {
		const d = L.declarations[0];
		parts.push(R('leanDeclOne', { name: code(shortName(d.name)), file: esc(shortFile(d.file)), line: num(String(d.line)) }));
	} else if (L.declarations.length > 1) {
		const d = L.declarations[0];
		parts.push(R('leanDecl', {
			n: num(String(L.declarations.length)), m: num(String(files.length)),
			name: code(shortName(d.name)), file: esc(shortFile(d.file)), line: num(String(d.line))
		}));
	} else if (files.length) {
		parts.push(R('leanFiles', { m: num(String(files.length)), file: esc(shortFile(files[0])) }));
	}
	if (L.architecture.length) parts.push(R('leanArch', { path: esc(and(L.architecture.map((p) => shortFile(p) + '/'))) }));
	if (L.headlineTheorems.length) parts.push(R('leanHeadline', { names: and(L.headlineTheorems.map((n) => code(shortName(n)))) }));
	return parts.join(' ');
}

function theoremSentences(th: Theorem): string[] {
	const out = [R('theoremHead', {
		plain: `<b>${esc(label(contentKey(th.short)))}</b>`, lean: code(th.short), file: esc(shortFile(th.file)),
		first: num(String(th.firstLine)), last: num(String(th.lastLine))
	})];
	const below = [...cone(th.name).below].filter((id) => byId.has(id));
	if (!below.length) out.push(R('theoremNoRoots'));
	else out.push(R('theoremRests', {
		n: num(String(below.length)),
		k: num(String(below.filter((id) => byId.get(id)!.lean.established).length), 'exact')
	}));
	return out;
}

/** The kind of mark of a lemma or theorem id (for the accessible names of the hit targets). */
export function kindOf(id: string): MarkKind {
	const l = byId.get(id);
	return l ? markKind(l) : 'theorem';
}

/** The accessible name of a mark: its plain label or theorem name. */
export function markName(id: string): string {
	const l = byId.get(id);
	if (l) return l.label;
	const th = THEOREMS.find((t) => t.name === id)!;
	return `${label(contentKey(th.short))} (${th.short})`;
}

export const theoremRows = THEOREMS.map((t) => ({
	t,
	plain: label(contentKey(t.short)),
	lines: label('lines', { first: String(t.firstLine), last: String(t.lastLine) })
}));

export function statementTitle(t: Theorem): string {
	return label('statementTitle', { lean: t.short, file: shortFile(t.file), first: String(t.firstLine), last: String(t.lastLine) });
}

/** The verbatim statement, as numbered lines. */
export function statementLines(t: Theorem): { n: number; text: string }[] {
	return t.text.split('\n').map((text, i) => ({ n: t.firstLine + i, text }));
}

export const axioms = axiomNames().map((name) => ({ name, text: fillText(tpl('Axioms', contentKey(name))) }));

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const [y, mo, d] = slug.checked.split('-').map(Number);

export const printAxioms = {
	title: label('printAxiomsTitle', { file: PRINT_AXIOMS.file, first: String(PRINT_AXIOMS.firstLine), last: String(PRINT_AXIOMS.lastLine) }),
	lines: PRINT_AXIOMS.text.split('\n').map((text, i) => ({ n: PRINT_AXIOMS.firstLine + i, text })),
	checked: label('checked', { date: `${d} ${MONTHS[mo - 1]} ${y}`, commit: slug.checkedAt })
};

const group = (n: number) => n.toLocaleString('en-GB');
export const development = label('development', {
	files: group(countsData.leanFiles.value),
	lines: group(countsData.leanLines.nonBlank.value),
	decls: group(countsData.declarations.total)
});
