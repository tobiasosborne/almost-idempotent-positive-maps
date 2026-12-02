/**
 * The text of the page, read at build time from site/content/*.md: the one source of words.
 * Components never hold prose; they ask this module for it.
 *
 * Format of a content file: `# Title`, then `## Section` blocks. A section is either paragraphs
 * of prose, or a list of templates, one per line: - `key`: `text with {placeholders}`.
 */
const raw = import.meta.glob('../../../content/0*.md', { query: '?raw', import: 'default', eager: true }) as Record<string, string>;

export type Doc = {
	file: string;
	title: string;
	/** Prose sections: paragraphs, as HTML (only *emphasis* is interpreted). */
	prose: Record<string, string[]>;
	/** Template sections: key → template text (unescaped). */
	lists: Record<string, Record<string, string>>;
};

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** Escape, then interpret *emphasis* (with \* as a literal star). */
export function inline(s: string): string {
	return esc(s)
		.replace(/\\\*/g, '\u0000')
		.replace(/\*([^*]+)\*/g, '<em>$1</em>')
		.replace(/\u0000/g, '*');
}

export function parse(file: string, md: string): Doc {
	const doc: Doc = { file, title: '', prose: {}, lists: {} };
	let section = '';
	let para: string[] = [];
	const flush = () => {
		if (para.length && section) (doc.prose[section] ??= []).push(inline(para.join(' ')));
		para = [];
	};
	for (const line of md.split('\n')) {
		const t = line.trim();
		if (t.startsWith('## ')) { flush(); section = t.slice(3).trim(); continue; }
		if (t.startsWith('# ')) { flush(); doc.title = t.slice(2).trim(); continue; }
		const item = t.match(/^- `([A-Za-z0-9]+)`: `(.*)`$/);
		if (item) { flush(); (doc.lists[section] ??= {})[item[1]] = item[2]; continue; }
		if (!t) { flush(); continue; }
		para.push(t);
	}
	flush();
	return doc;
}

/** All content files, by their number: 0 is the front matter, 1–8 the sections. */
export const docs: Doc[] = Object.entries(raw)
	.sort(([a], [b]) => a.localeCompare(b))
	.map(([file, md]) => parse(file.split('/').pop() ?? file, md));

export function docNumber(d: Doc): number {
	return Number(d.file.slice(0, 2));
}

export const front: Doc = docs.find((d) => docNumber(d) === 0)!;
export const sections: Doc[] = docs.filter((d) => docNumber(d) >= 1 && docNumber(d) <= 8);

/** Fill a template's {placeholders}. Values are HTML (already escaped by the caller). */
export function fill(template: string, values: Record<string, string> = {}): string {
	return inline(template).replace(/\{([A-Za-z0-9]+)\}/g, (_, k: string) => {
		if (!(k in values)) throw new Error(`content: no value for {${k}} in “${template}”`);
		return values[k];
	});
}

/** The same, as plain text (for SVG labels and aria attributes). */
export function fillText(template: string, values: Record<string, string> = {}): string {
	return template.replace(/\{([A-Za-z0-9]+)\}/g, (_, k: string) => {
		if (!(k in values)) throw new Error(`content: no value for {${k}} in “${template}”`);
		return values[k];
	}).replace(/\\\*/g, '*');
}

/** A number set inline in prose: the text face with tabular figures (see the rule in README). */
export function num(s: string, tone: '' | 'err' | 'exact' = ''): string {
	return `<span class="n${tone ? ' ' + tone : ''}">${esc(s)}</span>`;
}

/** Look up a template, failing loudly if the content file lacks it. */
export function template(d: Doc, list: string, key: string): string {
	const t = d.lists[list]?.[key];
	if (t === undefined) throw new Error(`content: ${d.file} has no ${list} / ${key}`);
	return t;
}
