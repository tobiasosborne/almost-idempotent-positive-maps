<script lang="ts">
	/**
	 * print: the appendix. Every word and number comes from the content files, the data files, the
	 * engine's constants or the sheets' own modules; nothing is retyped.
		 *   B  the constants, each with where it comes from (site/engine/constants.ts)
	 *   C  the eight Lean statements verbatim, with file and true line numbers (site/data/lean-excerpts.json)
	 *   D  the axioms and the recorded output of #print axioms
	 *   E  checking the proofs yourself, and the colophon (site/content/09-colophon.md)
	 */
	import colophonRaw from '../../../../content/09-colophon.md?raw';
	import counts from '../../../../data/counts.json';
	import excerpts from '../../../../data/lean-excerpts.json';
	import { front, inline } from '#lib/content.ts';
	import { EDITION, backOf, type Study } from './edition.ts';
	import { THEOREMS } from '../../../../core/section8.ts';
	import { axioms, printAxioms, statementTitle, theoremRows } from '../s8.ts';
	import {
		N1_CONST, N1_P_DISTANCE, N1_THRESHOLD, N2_CONST, N2_THRESHOLD, N3_CONST, N3_LOWER_CONST,
		N3_THRESHOLD, SIDE_SIMPLEX_DISTANCE, SIDE_SPIN_DISTANCE
	} from '../../../../engine/constants.ts';
	import coverData from '../../../../print/data/cover.json';
	/** the cover of this copy: the colophon describes only the covers this copy has */
	let { cover = EDITION.cover }: { cover?: Study } = $props();

	// ── the colophon, with its code blocks kept (content.ts folds indented lines into prose) ──
	type Block = { kind: 'p' | 'code' | 'li'; html: string };
	const colophon: Record<string, Block[]> = {};
	{
		let sec = '';
		let buf: string[] = [];
		let code: string[] = [];
		const flush = () => {
			if (buf.length) (colophon[sec] ??= []).push({ kind: buf[0].startsWith('- ') ? 'li' : 'p', html: md(buf.join(' ').replace(/^- /, '')) });
			buf = [];
		};
		const flushCode = () => {
			if (code.length) (colophon[sec] ??= []).push({ kind: 'code', html: esc(code.join('\n')) });
			code = [];
		};
		for (const line of colophonRaw.split('\n')) {
			if (line.startsWith('## ')) { flush(); flushCode(); sec = line.slice(3).trim(); continue; }
			if (line.startsWith('# ')) continue;
			if (line.startsWith('    ')) { flush(); code.push(line.slice(4)); continue; }
			flushCode();
			if (!line.trim()) { flush(); continue; }
			if (line.startsWith('- ')) flush();
			buf.push(line.trim());
		}
		flush(); flushCode();
	}
	function esc(s: string) { return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); }
	/** inline markdown of the colophon: `code` and *emphasis* */
	function md(s: string) {
		const parts = s.split(/(`[^`]+`)/);
		return parts.map((p) => (p.startsWith('`') && p.endsWith('`') ? `<code>${esc(p.slice(1, -1))}</code>` : inline(p))).join('');
	}

	// ── the constants: value as the engine holds it, and its source as the engine records it ──
	const sci = (x: { mantissa: string; exponent: number }) => `${x.mantissa === '1' ? '' : x.mantissa + '·'}10<sup>${String(x.exponent).replace('-', '−')}</sup>`;
	const constants = [
		{ v: '1/16', ok: N1_THRESHOLD === 1 / 16, what: 'the first theorem assumes η ≤ 1/16', lean: 'n1Threshold', sum: 'N1' },
		{ v: String(N1_P_DISTANCE), ok: true, what: 'the first theorem: ‖P − Φ‖ₛₐ ≤ 4η (a literal 4 in the Lean statement of n1)', lean: 'AlmostIdempotent.n1', sum: 'N1' },
		{ v: String(N1_CONST), ok: true, what: 'the first theorem: ε = 485η, the error allowed in each rule of R = P(B(H)ₛₐ)', lean: 'n1Const', sum: 'N1' },
		{ v: sci(N2_THRESHOLD), ok: true, what: 'the second theorem assumes ε ≤ 10⁻¹¹⁰⁵', lean: 'n2Threshold', sum: 'N2' },
		{ v: '4096·10<sup>7</sup>', ok: N2_CONST === 4096e7, what: 'the second theorem: C = 4096·10⁷', lean: 'resetConstB', sum: 'N2' },
		{ v: sci(N3_THRESHOLD), ok: true, what: 'the third theorem assumes η ≤ 10⁻¹¹⁰⁸', lean: 'n3Threshold', sum: 'N3' },
		{ v: sci(N3_CONST), ok: true, what: 'the third theorem: C = 3·10⁶⁹·(5 + 485·4096·10⁷), about 6·10⁸²', lean: 'n3Const', sum: 'N3' },
		{ v: `1/${N3_LOWER_CONST}`, ok: true, what: 'the lower bound: the larger of ‖ΔΥ − Φ‖ₛₐ and ‖ΥΔ − I‖ is at least ‖Φ² − Φ‖/8', lean: 'n3LowerConst, n3_lower_bound', sum: 'N3' },
		{ v: '1/3', ok: SIDE_SPIN_DISTANCE === 1 / 3, what: 'first counterexample family: distance at least 1/3 to every positive unital idempotent, with defect at most 2/n, n = 2ᵏ − 1, k ≥ 4', lean: 'side_spin', sum: 'Side result' },
		{ v: '1/64', ok: SIDE_SIMPLEX_DISTANCE === 1 / 64, what: 'second counterexample family: distance at least 1/64 to every positive unital idempotent, with defect at most 2/n even when the map acts on part of a larger system, n ≥ 256', lean: 'side_simplex', sum: 'Side result' }
	];
	if (constants.some((c) => !c.ok)) throw new Error('print appendix: a constant differs from site/engine/constants.ts');

	const rows = THEOREMS.map((t) => ({ t, row: theoremRows.find((r) => r.t.name === t.name)! }));
	const lines = (text: string, first: number) => text.split('\n').map((s, i) => ({ n: first + i, s }));
	const n = (x: number) => x.toLocaleString('en-GB');
</script>

<section class="pe-app" data-pe-page="appendix" data-pe-head="Appendix">
	<header class="pe-app-open" data-pe-outline="Appendix">
		<h2 class="pe-h">Appendix</h2>
	</header>

	<div class="pe-app-sec" id="app-constants" data-pe-outline="The constants">
		<h3 class="pe-h">The constants</h3>
		<p class="pe-note">Every constant of the theorems, as the page's engine holds it (<code>site/engine/constants.ts</code>), with the name it has in the Lean development and the result of the summary (<code>summary/summary.tex</code>) it belongs to. None depends on the dimension.</p>
		<table class="pe-const">
			<thead><tr><th>value</th><th>what it is</th><th>Lean</th><th>summary</th></tr></thead>
			<tbody>
				{#each constants as c (c.lean)}
					<tr><td class="v">{@html c.v}</td><td>{c.what}</td><td><code>{c.lean}</code></td><td>{c.sum}</td></tr>
				{/each}
			</tbody>
		</table>
	</div>

	<div class="pe-app-sec" id="app-lean" data-pe-outline="The eight theorems in Lean">
		<h3 class="pe-h">The eight theorems in Lean</h3>
		<p class="pe-note">Verbatim from <code>{excerpts.theorems[0].file}</code> at commit <code>{excerpts.theorems[0].commit.slice(0, 7)}</code>, the last commit that changed the file, with its true line numbers. {excerpts.theorems[0].textNote.replace(/^Lines \d+–\d+ verbatim, except that/, 'In each,')}</p>
		{#each rows as { t, row } (t.name)}
			<div class="pe-lean">
				<h4><span class="plain">{row.plain}</span> <code>{t.name}</code></h4>
				<p class="ttl">{statementTitle(t)}</p>
				<pre>{#each lines(t.text, t.firstLine) as l (l.n)}<span class="line"><span class="ln">{l.n}</span>{l.s}</span>{/each}</pre>
			</div>
		{/each}
	</div>

	<div class="pe-app-sec" id="app-axioms" data-pe-outline="The axioms and the check">
		<h3 class="pe-h">The axioms and the check</h3>
		<dl class="pe-ax">
			{#each axioms as a (a.name)}<div><dt><code>{a.name}</code></dt><dd>{a.text}</dd></div>{/each}
		</dl>
		<p class="ttl">{printAxioms.title}</p>
		<pre class="ax">{#each printAxioms.lines as l (l.n)}<span class="line"><span class="ln">{l.n}</span>{l.text}</span>{/each}</pre>
		<p class="pe-note">{printAxioms.checked} {excerpts.printAxioms.caveat}</p>
	</div>

	<div class="pe-app-sec" id="app-check" data-pe-outline="Checking the proofs yourself">
		<h3 class="pe-h">Checking the proofs yourself</h3>
		{#each colophon['Checking the proofs yourself'] ?? [] as b}
			{#if b.kind === 'code'}<pre class="pe-code">{@html b.html}</pre>{:else}<p>{@html b.html}</p>{/if}
		{/each}
		<h4>Repository</h4>
		{#each colophon['Repository'] ?? [] as b}<p>{@html b.html}</p>{/each}
	</div>

	<div class="pe-app-sec pe-colophon" id="app-colophon" data-pe-outline="Colophon">
		<h3 class="pe-h">Colophon</h3>
		<div class="pe-col2">
			<div>
				{#if front.prose['Author']?.length}
					<h4>Author</h4>
					{#each front.prose['Author'] as p}<p>{@html p}</p>{/each}
				{/if}
				<h4>Credit</h4>
				{#each front.prose['Credit'] ?? [] as p}<p>{@html p}</p>{/each}
				<h4>Design</h4>
				{#each colophon['Design'] ?? [] as b}<p>{@html b.html}</p>{/each}
				{#if cover === 'ball' || backOf(cover) === 'holes'}
				<h4>The covers</h4>
				<p>{#if cover === 'ball'}Front: the ball of the first sheet at the worked example, a still of the page's own three-dimensional drawing at print resolution, with the title and the registration crosses printed twice. {/if}{#if backOf(cover) === 'holes'}Back: the Lean development as a perforated green form: one paper hole for every 20 non-blank lines of a file, rounded up, so that a file of 1 to 20 such lines has one hole; the files in the order of their paths, one place left unpunched between two files, each top-level folder starting a new row. {n(coverData.totals.files)} files, {n(coverData.totals.nonBlank)} non-blank lines.{/if}</p>
				{/if}
				<h4>Counts, with their rules</h4>
				<p>{n(counts.leanFiles.value)} Lean files. {counts.leanFiles.rule}</p>
				<p>{n(counts.leanLines.nonBlank.value)} non-blank lines. {counts.leanLines.nonBlank.rule}</p>
				<p>{n(counts.declarations.total)} declarations ({n(counts.declarations.theorem)} by theorem, {n(counts.declarations.lemma)} by lemma). {counts.declarations.rule}</p>
				<p>{n(counts.nodesByStatus.total)} rows in the lemma table of the written proof, {n(counts.nodesByStatus.counts.accepted)} of them accepted. {counts.nodesByStatus.rule}</p>
			</div>
			<div>
				<h4>Sources</h4>
				<ul>{#each colophon['Sources'] ?? [] as b}<li>{@html b.html}</li>{/each}</ul>
			</div>
		</div>
	</div>
</section>
