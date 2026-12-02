<script lang="ts">
	/**
	 * print: the results, stated exactly — the heart of the edition, two spreads of their own after
	 * sheet 6.
	 *
	 * The setting, the three theorems and the lower bound are the `## Statements` block of
	 * site/content/06-theorems.md, verbatim, through site/core/plate.ts (the same clauses sheet 6 sets
	 * and its test reads back character for character). This component only adds presentation:
	 * stacked fractions, a yellow ground under the hypothesis that says where a theorem applies, and a
	 * rail that repeats, from the same text, where it applies and its constant, with its Lean name.
	 *
	 * The side result is not in that block. Its two families are set from site/content/07-one-short.md
	 * (the paragraph of the body that states the first family, the readout that states the second),
	 * with displayed lines that restate the Lean statements `side_spin` and `side_simplex`
	 * (site/data/lean-excerpts.json) in the notation of the setting; the page says so, and a guard
	 * below fails the build if those Lean statements stop saying what the displayed lines say.
	 */
	import { docNumber, sections, template } from '#lib/content.ts';
	import { clauses, label as l6 } from '../s6.ts';
	import { axioms, label as l8 } from '../s8.ts';
	import { THEOREMS } from '../../../../core/section8.ts';
	import { mathInline } from '../../../../core/plate.ts';
	import { SIDE_SIMPLEX_DISTANCE, SIDE_SPIN_DISTANCE } from '../../../../engine/constants.ts';

	const doc = (k: number) => sections.find((d) => docNumber(d) === k)!;
	const lead = (k: number) => (doc(k).prose['Lead'] ?? [])[0] ?? '';
	const th = (short: string) => {
		const t = THEOREMS.find((x) => x.short === short);
		if (!t) throw new Error(`print statements: no Lean theorem ${short}`);
		return t;
	};
	const file = (t: { file: string }) => t.file.replace(/^lean\//, '');

	// ── presentation only: fractions stacked (never inside an exponent), hypotheses on yellow ──
	const FRAC = /(?<![\d−/·])(\d+|n)\/(\d+|n)(?![\d/])(?![^<]*<\/sup>)/g;
	const DIGSUP = '⁰¹²³⁴⁵⁶⁷⁸⁹';
	/** fractions of figures as the face's own diagonal fractions (the text stays "1/16", so it copies
	    out as written); exponents of figures as the face's own superscript figures; ½ as its glyph */
	const frac = (h: string) => h
		.replace(FRAC, (m: string, a: string, b: string) => (/^\d+$/.test(a) && /^\d+$/.test(b) ? `<span class="ff">${a}/${b}</span>` : m))
		.replace(/<span class="frac"><span>1<\/span><span>2<\/span><\/span>/g, '½')
		.replace(/<sup>(\d+)<\/sup>/g, (_, d: string) => [...d].map((c) => DIGSUP[+c]).join(''));
	function present(h: string, hyp: string[]): string {
		for (const s of hyp) {
			const m = mathInline(s);
			if (h.includes(m)) h = h.replace(m, `<span class="hyp">${m}</span>`);
		}
		return frac(h);
	}
	const plainOf = (h: string) => h.replace(/<[^>]+>/g, '');
	/** the text of a clause, as plain text (markup undone except super/subscripts) */
	const clauseText = (c: (typeof clauses)[number]) =>
		c.parts.map((p) => (p.kind === 'text' ? p.html : p.lines.join(' '))).join(' ');
	const find = (c: (typeof clauses)[number], re: RegExp) => plainOf(clauseText(c).replace(/<sup[^>]*>([^<]*)<\/sup>/g, '^$1')).match(re)?.[1];
	/** a rail value, set from text found in the clause (super/subscripts restored) */
	const SUP = '⁻⁰¹²³⁴⁵⁶⁷⁸⁹', PLAIN = '−0123456789';
	function toSup(x: string): string {
		return [...x].map((ch) => SUP[PLAIN.indexOf(ch)] ?? ch).join('');
	}
	function rail(s: string | undefined): string {
		if (!s) return '';
		const h = frac(mathInline(s.replace(/\^([−0-9]+)/g, (_m: string, x: string) => toSup(x))));
		// a long constant breaks once, before its bracket
		return plainOf(h).length > 16 ? h.replace('·(', '·<br>(') : h;
	}

	type Panel = {
		id: string; name: string; sub: string; html: { kind: 'text' | 'display'; html: string[] }[];
		applies: string; constant: string; constLabel: string; lean: { short: string; lines: string }[]; notFormal?: string; words?: string;
	};
	const head = (h: string) => {
		const m = h.replace(/\.$/, '').match(/^(.*?)\s*\((.*)\)$/);
		return m ? { name: m[1], sub: m[2] } : { name: h.replace(/\.$/, ''), sub: '' };
	};
	const leanRef = (short: string) => {
		const t = th(short);
		return { short, lines: `${file(t)}, lines ${t.firstLine}–${t.lastLine}` };
	};

	const byHead = (s: string) => {
		const c = clauses.find((c) => c.head.startsWith(s));
		if (!c) throw new Error(`print statements: the Statements block has no clause “${s}…”`);
		return c;
	};
	const setting = byHead('Setting');

	/** a display line too long for the column breaks after " and " and before ", where" (no character changes) */
	function breakLong(l: string): string[] {
		if (plainOf(l).length < 60) return [l];
		return l.replace(/ and (?=‖)/, ' and\u0000').replace(/, where /, ',\u0000where ').split('\u0000');
	}

	function panel(c: (typeof clauses)[number], o: Omit<Panel, 'name' | 'sub' | 'html'>, hyp: string[]): Panel {
		const { name, sub } = head(c.head);
		return {
			...o, name, sub,
			html: c.parts.map((p) => (p.kind === 'text' ? { kind: 'text', html: [present(p.html, hyp)] } : { kind: 'display', html: p.lines.flatMap(breakLong).map((x) => present(x, hyp)) }))
		};
	}

	const c1 = byHead('First theorem'), c2 = byHead('Second theorem'), c3 = byHead('Third theorem'), c4 = byHead('Lower bound');
	const theorems: Panel[] = [
		panel(c1, {
			id: 'n1', applies: rail(find(c1, /Suppose (η ≤ [\d/]+)/)), constLabel: 'constant', constant: rail(find(c1, /with (ε = \d+η)/)),
			lean: [leanRef('n1')], notFormal: 'Not checked in Lean: that the order η cannot be improved.', words: lead(2)
		}, ['η ≤ 1/16']),
		panel(c2, {
			id: 'n2', applies: rail(find(c2, /If 0 ≤ (ε ≤ 10\^[−\d]+)/)), constLabel: 'constant', constant: rail(find(c2, /where (C = [\d·^]+)/)),
			lean: [leanRef('n2')], words: lead(4)
		}, ['0 ≤ ε ≤ 10⁻¹¹⁰⁵']),
		panel(c3, {
			id: 'n3', applies: rail(find(c3, /Suppose (η ≤ 10\^[−\d]+)/)), constLabel: 'constant', constant: rail(find(c3, /where (C = [^,]+),/)),
			lean: [leanRef('n3')]
		}, ['η ≤ 10⁻¹¹⁰⁸']),
		panel(c4, {
			id: 'lower', applies: 'no condition on η', constLabel: 'at least', constant: rail(find(c4, /at least (‖Φ\^2 − Φ‖\/8)/)),
			lean: [leanRef('n3_lower_bound'), leanRef('n3_lower_bound_abstract')],
			words: (doc(6).prose['Body'] ?? []).find((p) => p.startsWith('The lower bound')) ?? ''
		}, ['with no condition on η'])
	];

	// ── the side result (site/content/07-one-short.md, and the Lean statements) ──
	const d7 = doc(7);
	const spinPara = (d7.prose['Body'] ?? []).find((p) => p.includes('1/3')) ?? '';
	const simplexLine = template(d7, 'Readouts', 'simplex');
	const spin = th('side_spin').text, simplex = th('side_simplex').text;
	const guard: [string, boolean][] = [
		['side_spin: k ≥ 4', spin.includes('(hk : 4 ≤ k)')],
		['side_spin: n = 2ᵏ − 1', spin.includes('Cn (2 ^ k - 1)')],
		['side_spin: positive unital', spin.includes('IsPositiveMap Φ ∧ Φ 1 = 1')],
		['side_spin: defect ≤ 2/n', spin.includes('‖Φ (Φ X) - Φ X‖ ≤ 2 / ((2 ^ k - 1 : ℕ) : ℝ) * ‖X‖')],
		['side_spin: every positive unital idempotent', spin.includes('IsPositiveMap Ε → Ε 1 = 1 → (∀ X, Ε (Ε X) = Ε X)')],
		['side_spin: distance ≥ 1/3 on hermitian X, ‖X‖ = 1', spin.includes('∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ 1 / 3 ≤ ‖Φ X - Ε X‖') && SIDE_SPIN_DISTANCE === 1 / 3],
		['side_simplex: n ≥ 256', simplex.includes('(hn : 256 ≤ n)')],
		['side_simplex: on n − 1 dimensions, completely positive', simplex.includes('Cn (n - 1) →L[ℂ] Cn (n - 1)) →CP')],
		['side_simplex: unital', simplex.includes('Ψ 1 = 1')],
		['side_simplex: cb defect ≤ 2/n', simplex.includes('‖M.map (fun X ↦ Ψ (Ψ X) - Ψ X)‖ ≤ 2 / (n : ℝ) * ‖M‖')],
		['side_simplex: every positive unital idempotent', simplex.includes('IsPositiveMap Ε → Ε 1 = 1 → (∀ X, Ε (Ε X) = Ε X)')],
		['side_simplex: distance ≥ 1/64', simplex.includes('∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ 1 / 64 ≤ ‖Ψ X - Ε X‖') && SIDE_SIMPLEX_DISTANCE === 1 / 64]
	];
	const broken = guard.filter(([, ok]) => !ok).map(([w]) => w);
	if (broken.length) throw new Error(`print statements: the Lean side results no longer say ${broken.join('; ')}`);

	const m = (s: string) => frac(mathInline(s));
	const sides = [
		{
			id: 'side_spin', name: l8('sideSpin'), html: frac(spinPara),
			hyp: m('k ≥ 4'),
			display: [m('dim H = n = 2ᵏ − 1, Φ positive and unital,'), m('‖Φ² − Φ‖ ≤ 2/n,'), m('‖Φ − E‖ₛₐ ≥ 1/3 for every positive unital E with E² = E.')],
			constant: m('1/3'), lean: leanRef('side_spin')
		},
		{
			id: 'side_simplex', name: l8('sideSimplex'), html: frac(simplexLine),
			hyp: m('n ≥ 256'),
			display: [m('dim H = n − 1, Ψ unital and completely positive,'), m('sup<k> ‖id<k> ⊗ (Ψ² − Ψ)‖ ≤ 2/n,').replace(/&lt;k&gt;/g, '<sub>k</sub>'), m('‖Ψ − E‖ₛₐ ≥ 1/64 for every positive unital E with E² = E.')],
			constant: m('1/64'), lean: leanRef('side_simplex')
		}
	];
	const axiomNames = axioms.map((a) => a.name);
</script>

{#snippet thm(p: Panel, no: number)}
	<article class="pe-thm" id="res-{p.id}">
		<header class="pe-thm-head">
			<span class="no">{no}</span>
			<h3>{p.name}</h3>
			{#if p.sub}<span class="sub">{p.sub}</span>{/if}
		</header>
		<div class="pe-thm-body">
			<div class="formal">
				{#each p.html as part}
					{#if part.kind === 'text'}<p>{@html part.html[0]}</p>{:else}<div class="disp">{#each part.html as l}<div>{@html l}</div>{/each}</div>{/if}
				{/each}
			</div>
			<aside class="rail">
				<div class="r r-app"><span class="k">applies</span><span class="v"><span class="hyp">{@html p.applies}</span></span></div>
				<div class="r r-const"><span class="k">{p.constLabel}</span><span class="v num">{@html p.constant}</span></div>
				<div class="r r-lean"><span class="k">Lean</span>{#each p.lean as x}<span class="v"><code>{x.short}</code> <span class="ln">{x.lines}</span></span>{/each}
					{#if p.notFormal}<span class="nf">{p.notFormal}</span>{/if}</div>
				{#if p.words}<div class="r r-words"><span class="k">in words</span><span class="v">{@html p.words}</span></div>{/if}
			</aside>
		</div>
	</article>
{/snippet}

<section class="pe-res" data-pe-page="results" data-pe-head={l6('plateTitle')} id="results" data-pe-outline={l6('plateTitle')}>
	<div class="pe-res-page pe-res-1">
		<header class="pe-res-open">
			<h2 class="pe-h">{l6('plateTitle')}</h2>
			<p class="pe-res-note">{l6('plateNote')}, as the page states them (<code>site/content/06-theorems.md</code>, the block checked character for character against the Lean statements), and the two counterexample families of the side result. Yellow: where a result applies. Green: the Lean theorem that checks it.</p>
		</header>
		<article class="pe-thm pe-setting">
			<header class="pe-thm-head"><h3>{setting.head.replace(/\.$/, '')}</h3></header>
			{#each setting.parts as part}{#if part.kind === 'text'}<p>{@html frac(part.html)}</p>{/if}{/each}
		</article>
		{@render thm(theorems[0], 1)}
	</div>
	<div class="pe-res-page pe-res-2">{@render thm(theorems[1], 2)}</div>
	<div class="pe-res-page pe-res-3">{@render thm(theorems[2], 3)}{@render thm(theorems[3], 4)}
		<p class="pe-res-axioms">Each Lean theorem named on these pages depends on three axioms only: {#each axiomNames as a, i}<code>{a}</code>{i < axiomNames.length - 2 ? ', ' : i === axiomNames.length - 2 ? ' and ' : ''}{/each}, the standard axioms built into Lean. The statements verbatim, and the recorded output of <code>#print axioms</code>, are in the appendix.</p>
	</div>
	<div class="pe-res-page pe-res-4">
		<header class="pe-thm-head pe-side-head"><span class="no">5</span><h3>{l8('bandSide')}</h3><span class="sub">no exact idempotent nearby</span></header>
		<p class="pe-side-lead">{@html lead(7)}</p>
		{#each sides as s, i (s.id)}
			<article class="pe-thm pe-side" id="res-{s.id}">
				<header class="pe-thm-head"><span class="no">5{'ab'[i]}</span><h3>{s.name}</h3></header>
				<div class="pe-thm-body">
					<div class="formal">
						<p>{@html s.html}</p>
						<div class="disp">{#each s.display as l}<div>{@html l}</div>{/each}</div>
					</div>
					<aside class="rail">
						<div class="r r-app"><span class="k">applies</span><span class="v"><span class="hyp">{@html s.hyp}</span></span></div>
						<div class="r r-const"><span class="k">distance at least</span><span class="v num">{@html s.constant}</span></div>
						<div class="r r-lean"><span class="k">Lean</span><span class="v"><code>{s.lean.short}</code> <span class="ln">{s.lean.lines}</span></span></div>
					</aside>
				</div>
			</article>
		{/each}
		<p class="pe-res-fine">The displayed lines of the two families restate the Lean statements <code>side_spin</code> and <code>side_simplex</code> in the notation of the setting; the sentences above them are the page's own (<code>site/content/07-one-short.md</code>). E ranges over the exactly idempotent positive unital maps on the same matrices.</p>
	</div>
</section>
