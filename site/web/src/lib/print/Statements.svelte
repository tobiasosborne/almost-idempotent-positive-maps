<script lang="ts">
	/**
	 * print: the results, stated exactly — the heart of the edition. Six pages: the setting; one page
	 * for each theorem; the lower bound; the side result with its two families.
	 *
	 * The setting, the three theorems and the lower bound are the `## Statements` block of
	 * site/content/06-theorems.md, verbatim, through site/core/plate.ts (the clauses sheet 6 sets and
	 * its test reads back character for character). Only presentation is added: displayed lines in
	 * one maths face (Noto Sans Math) with stacked fractions, hypotheses on yellow, and a rail that
	 * repeats from the same text where the result applies and its constant, with its Lean name.
	 *
	 * The side result is not in that block. Each family is stated as its Lean statement says
	 * (`side_spin`, `side_simplex` in site/data/lean-excerpts.json), in the notation of the setting;
	 * a guard below fails the build if those statements stop saying so. Their sentences "in words"
	 * are the page's own (site/content/07-one-short.md).
	 */
	import { docNumber, sections } from '#lib/content.ts';
	import { clauses, label as l6 } from '../s6.ts';
	import { axioms, label as l8 } from '../s8.ts';
	import { THEOREMS } from '../../../../core/section8.ts';
	import { mathInline } from '../../../../core/plate.ts';
	import { SIDE_SIMPLEX_DISTANCE, SIDE_SPIN_DISTANCE } from '../../../../engine/constants.ts';

	type Clause = (typeof clauses)[number];
	const doc = (k: number) => sections.find((d) => docNumber(d) === k)!;
	const lead = (k: number) => (doc(k).prose['Lead'] ?? [])[0] ?? '';
	const th = (short: string) => {
		const t = THEOREMS.find((x) => x.short === short);
		if (!t) throw new Error(`print statements: no Lean theorem ${short}`);
		return t;
	};
	const leanRef = (short: string) => {
		const t = th(short);
		return { short, where: `${t.file.replace(/^lean\//, '')}, lines ${t.firstLine}–${t.lastLine}` };
	};

	// ── presentation ──
	const FRAC = /(?<![\d−/·])(\d+|n)\/(\d+|n)(?![\d/])(?![^<]*<\/sup>)/g;
	/** running text (Commissioner): its own diagonal fractions and superscript figures, so it copies out as written */
	const prose = (h: string) => h
		.replace(FRAC, (m: string, a: string, b: string) => (/^\d+$/.test(a) && /^\d+$/.test(b) ? `<span class="ff">${a}/${b}</span>` : m))
		.replace(/<span class="frac"><span>1<\/span><span>2<\/span><\/span>/g, '½')
		.replace(/<sup(?: class="pw")?>([^<]*)<\/sup>/g, (m: string, x: string) => supChars(x) ?? m)
		.replace(/<sub>([^<]*)<\/sub>/g, (m: string, x: string) => subChars(x) ?? m);
	// The text copied out of the PDF must say what the page says (critique 2, B11). So the displays
	// print real characters where an embedded face has the glyph: exponents and indices as Unicode
	// superscripts and subscripts (Commissioner has ⁰–⁹, Noto Sans Mono the rest, by print.css), ½ as
	// one character, and numeric fractions as diagonal fractions on one baseline (the faces' "frac"
	// feature), not stacked: a stacked fraction is read out line by line, numerator first.
	const SUPC: Record<string, string> = { '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹', '−': '⁻', '+': '⁺', '=': '⁼', '(': '⁽', ')': '⁾', n: 'ⁿ', i: 'ⁱ', T: 'ᵀ', k: 'ᵏ' };
	const SUBC: Record<string, string> = { '0': '₀', '1': '₁', '2': '₂', '3': '₃', '4': '₄', '5': '₅', '6': '₆', '7': '₇', '8': '₈', '9': '₉', a: 'ₐ', e: 'ₑ', o: 'ₒ', x: 'ₓ', h: 'ₕ', k: 'ₖ', l: 'ₗ', m: 'ₘ', n: 'ₙ', p: 'ₚ', s: 'ₛ', t: 'ₜ' };
	/** an exponent as superscript characters; a "/" in it is a small raised fraction slash (⁻¹⁄²) */
	const supChars = (x: string) => ([...x].every((c) => c in SUPC || c === '/') ? [...x].map((c) => (c === '/' ? '<span class="sl">⁄</span>' : SUPC[c])).join('') : null);
	const subChars = (x: string) => ([...x].every((c) => c in SUBC) ? [...x].map((c) => SUBC[c]).join('') : null);
	const chars = (h: string) => h
		.replace(/<span class="frac"><span>1<\/span><span>2<\/span><\/span>/g, '½')
		.replace(/<sup(?: class="pw")?>([^<]*)<\/sup>/g, (m: string, x: string) => (supChars(x) ? `<span class="u">${supChars(x)}</span>` : m))
		.replace(/<sub>([^<]*)<\/sub>/g, (m: string, x: string) => subChars(x) ?? m);
	/** displayed mathematics (one maths face): real superscripts, ½, diagonal fractions */
	const disp = (h: string) => chars(h).replace(FRAC, (m: string, a: string, b: string) => (/^\d+$/.test(a) && /^\d+$/.test(b) ? `<span class="ff">${a}/${b}</span>` : m));
	const mark = (h: string, hyp: string[]) => {
		for (const s of hyp) {
			const m = mathInline(s);
			if (h.includes(m)) h = h.replace(m, `<span class="hyp">${m}</span>`);
		}
		return h;
	};
	const plainOf = (h: string) => h.replace(/<[^>]+>/g, '');
	const textOf = (c: Clause) => plainOf(c.parts.map((p) => (p.kind === 'text' ? p.html : p.lines.join(' '))).join(' ').replace(/<sup[^>]*>([^<]*)<\/sup>/g, '^$1'));
	/** a value found in a clause's text, set as displayed mathematics */
	const m = (s: string) => disp(mathInline(s.replace(/\^([−0-9]+)/g, (_: string, x: string) => [...x].map((ch) => '⁻⁰¹²³⁴⁵⁶⁷⁸⁹'['−0123456789'.indexOf(ch)]).join(''))));
	function found(c: Clause, re: RegExp, what: string): string[] {
		const r = textOf(c).match(re);
		if (!r) throw new Error(`print statements: the ${c.head} clause no longer states ${what}`);
		return r.slice(1);
	}
	/** a display line too long for the measure breaks after " and " and before ", where" (no character changes) */
	const breakLong = (l: string) => (plainOf(l).length < 58 ? [l] : l.replace(/ and (?=‖)/, ' and\u0000').replace(/, where /, ',\u0000where ').split('\u0000'));

	type Part = { kind: 'text' | 'display'; html: string[] };
	type Rail = { applies: string; constant: { v: string[]; what: string }; lean: { short: string; where: string }[]; note?: string; words?: string };
	type Panel = { no: string; id: string; name: string; sub: string; parts: Part[]; rail: Rail };
	const head = (h: string) => {
		const r = h.replace(/\.$/, '').match(/^(.*?)\s*\((.*)\)$/);
		return r ? { name: r[1], sub: r[2] } : { name: h.replace(/\.$/, ''), sub: '' };
	};
	const byHead = (s: string) => {
		const c = clauses.find((c) => c.head.startsWith(s));
		if (!c) throw new Error(`print statements: the Statements block has no clause “${s}…”`);
		return c;
	};
	const parts = (c: Clause, hyp: string[]): Part[] =>
		c.parts.map((p) => (p.kind === 'text'
			? { kind: 'text', html: [prose(mark(p.html, hyp))] }
			: { kind: 'display', html: p.lines.flatMap(breakLong).map((x) => disp(mark(x, hyp))) }));
	const panel = (no: string, c: Clause, hyp: string[], rail: Rail): Panel => ({ no, id: c.head, ...head(c.head), parts: parts(c, hyp), rail });

	const setting = byHead('Setting');
	const c1 = byHead('First theorem'), c2 = byHead('Second theorem'), c3 = byHead('Third theorem'), c4 = byHead('Lower bound');
	const [h1] = found(c1, /Suppose (η ≤ \d+\/\d+)/, 'its hypothesis');
	const [k1] = found(c1, /with ε = (\d+)η/, 'ε');
	const [h2] = found(c2, /If 0 ≤ (ε ≤ 10\^[−\d]+)/, 'its hypothesis');
	const [k2] = found(c2, /where C = ([\d·^]+)/, 'C');
	const [h3] = found(c3, /Suppose (η ≤ 10\^[−\d]+)/, 'its hypothesis');
	const [k3, a3] = found(c3, /where C = ([^,]+), about ([^.]+)\./, 'C');
	const [k4] = found(c4, /at least ‖Φ\^2 − Φ‖\/(\d+)/, 'its constant');

	const words6 = doc(6).prose['In words'] ?? [];
	if (words6.length !== 3) throw new Error('print statements: 06-theorems.md must give three sentences under "In words"');
	const theorems: Panel[] = [
		panel('1', c1, [h1], {
			applies: m(h1), constant: { v: [m(k1)], what: m(`ε = ${k1}η`) + ': the error allowed in each rule' },
			lean: [leanRef('n1')], note: 'Not checked in Lean: that the order η cannot be improved.', words: words6[0]
		}),
		panel('2', c2, ['0 ≤ ' + h2.replace(/\^([−\d]+)/, (_, x: string) => [...x].map((ch) => '⁻⁰¹²³⁴⁵⁶⁷⁸⁹'['−0123456789'.indexOf(ch)]).join(''))], {
			applies: m(h2), constant: { v: [m(k2)], what: 'C: norms and products are distorted by at most ' + m('Cε') },
			lean: [leanRef('n2')], words: words6[1]
		}),
		panel('3', c3, [h3.replace(/\^([−\d]+)/, (_, x: string) => [...x].map((ch) => '⁻⁰¹²³⁴⁵⁶⁷⁸⁹'['−0123456789'.indexOf(ch)]).join(''))], {
			applies: m(h3), constant: { v: m(k3).split('·(').map((x, i, all) => (i < all.length - 1 ? x + '·' : '(' + x)).concat(m('≈ ' + a3)), what: 'C: each of the three errors is at most ' + m('Cη') },
			lean: [leanRef('n3')], words: words6[2]
		}),
		panel('4', c4, ['with no condition on η'], {
			applies: 'no condition on η', constant: { v: [m(`1/${k4}`)], what: 'the larger of the two errors is at least ' + m(`‖Φ^2 − Φ‖/${k4}`) },
			lean: [leanRef('n3_lower_bound'), leanRef('n3_lower_bound_abstract')],
			words: (doc(6).prose['Body'] ?? []).find((p) => p.startsWith('The lower bound')) ?? ''
		})
	];

	// ── the side result, as the Lean statements say it ──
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

	const every = 'for every positive unital map E on B(H) with E² = E.';
	const sides: Panel[] = [
		{
			no: '5a', id: 'side_spin', name: l8('sideSpin'), sub: '',
			parts: [
				{ kind: 'text', html: [prose(`For every <span class="hyp">k ≥ 4</span>, with n = 2ᵏ − 1, there is a positive unital map Φ on B(H), dim H = n, such that`)] },
				{ kind: 'display', html: [m('‖Φ² − Φ‖ ≤ 2/n') + ' and', m('‖Φ − E‖ₛₐ ≥ 1/3')] },
				{ kind: 'text', html: [prose(every)] }
			],
			rail: {
				applies: m('k ≥ 4'), constant: { v: [m('1/3')], what: 'the distance from Φ to every exactly idempotent positive unital map is at least ' + m('1/3') },
				lean: [leanRef('side_spin')]
			}
		},
		{
			no: '5b', id: 'side_simplex', name: l8('sideSimplex'), sub: '',
			parts: [
				{ kind: 'text', html: [prose(`For every <span class="hyp">n ≥ 256</span> there is a unital completely positive map (a quantum channel) Ψ on B(H), dim H = n − 1, such that`)] },
				{ kind: 'display', html: [m('sup<k> ‖id<k> ⊗ (Ψ² − Ψ)‖ ≤ 2/n').replace(/&lt;k&gt;/g, 'ₖ') + ' and', m('‖Ψ − E‖ₛₐ ≥ 1/64')] },
				{ kind: 'text', html: [prose(every + ' The supremum is over all k, id<sub>k</sub> acting on k × k matrices.')] }
			],
			rail: {
				applies: m('n ≥ 256'), constant: { v: [m('1/64')], what: 'the distance from Ψ to every exactly idempotent positive unital map is at least ' + m('1/64') },
				lean: [leanRef('side_simplex')]
			}
		}
	];
	const axiomNames = axioms.map((a) => a.name);
</script>

{#snippet railOf(r: Rail)}
	<aside class="rail">
		<div class="r r-app"><span class="k">applies</span><span class="v"><span class="hyp m">{@html r.applies}</span></span></div>
		<div class="r r-const"><span class="k">constant</span>{#each r.constant.v as v}<span class="v m big">{@html v}</span>{/each}<span class="what">{@html r.constant.what}</span></div>
		<div class="r r-lean"><span class="k">checked in Lean</span>{#each r.lean as x}<span class="v"><code>{x.short}</code><span class="ln">{x.where}</span></span>{/each}
			{#if r.note}<span class="nf">{r.note}</span>{/if}</div>
		{#if r.words}<div class="r r-words"><span class="k">in words</span><span class="v">{@html r.words}</span></div>{/if}
	</aside>
{/snippet}

{#snippet thm(p: Panel, cls = '')}
	<article class="pe-thm {cls}">
		<header class="pe-thm-head">
			<span class="no">{p.no}</span>
			<h3>{p.name}</h3>
			{#if p.sub}<span class="sub">{p.sub}</span>{/if}
		</header>
		<div class="pe-thm-body">
			<div class="formal">
				{#each p.parts as part}
					{#if part.kind === 'text'}<p>{@html part.html[0]}</p>{:else}<div class="disp">{#each part.html as l}<div>{@html l}</div>{/each}</div>{/if}
				{/each}
			</div>
			{@render railOf(p.rail)}
		</div>
	</article>
{/snippet}

<section class="pe-res" data-pe-page="results" data-pe-head={l6('plateTitle')} id="results" data-pe-outline={l6('plateTitle')}>
	<div class="pe-res-page pe-res-open">
		<h2 class="pe-res-title">{l6('plateTitle')}</h2>
		<p class="pe-res-note">These are the results as checked in Lean, each named in green beside it, except the one sentence marked beside the first theorem as not checked; yellow marks where each applies.</p>
		<article class="pe-setting">
			<h3>{setting.head.replace(/\.$/, '')}</h3>
			{#each setting.parts as part}{#if part.kind === 'text'}<p>{@html prose(part.html)}</p>{/if}{/each}
		</article>
		<ol class="pe-res-list">
			{#each theorems as t}<li><span class="no">{t.no}</span>{t.name}{#if t.sub}<span class="sub">&nbsp;({t.sub})</span>{/if}</li>{/each}
			<li><span class="no">5</span>{l8('bandSide')}: {l8('sideSpin')}, {l8('sideSimplex')}</li>
		</ol>
	</div>
	<div class="pe-res-page">{@render thm(theorems[0])}</div>
	<div class="pe-res-page">{@render thm(theorems[1])}</div>
	<div class="pe-res-page">{@render thm(theorems[2])}{@render thm(theorems[3], 'pe-lower')}
		<p class="pe-res-axioms">Each Lean theorem named on these pages depends on three axioms only: {#each axiomNames as a, i}<code>{a}</code>{i < axiomNames.length - 2 ? ', ' : i === axiomNames.length - 2 ? ' and ' : ''}{/each}, the standard axioms built into Lean. The Lean statements verbatim, and the recorded output of <code>#print axioms</code>, are in the appendix.</p>
	</div>
	<div class="pe-res-page pe-res-side">
		<header class="pe-thm-head pe-side-head"><span class="no">5</span><h3>{l8('bandSide')}</h3></header>
		<p class="pe-side-lead">{@html prose(lead(7))}</p>
		{@render thm(sides[0], 'pe-side')}
	</div>
	<div class="pe-res-page pe-res-side">{@render thm(sides[1], 'pe-side')}</div>
</section>
