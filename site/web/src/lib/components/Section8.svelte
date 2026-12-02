<script lang="ts">
	/**
	 * Proof sheet 8, "How sure we are". State: the pressed mark of the proof map (a lemma id or the
	 * Lean name of a theorem), or none. Everything printed comes from site/data through
	 * site/core/section8.ts; the words from site/content/08-how-sure.md through s8.ts.
	 */
	import { onMount } from 'svelte';
	import { toSvg } from '../../../../core/svg.ts';
	import { regCrossFigure } from '../../../../core/furniture.ts';
	import { isMark, keyGlyph, proofMapFigure, theoremOrder, THEOREMS } from '../../../../core/section8.ts';
	import type { Hit, ProofMap } from '../../../../core/section8.ts';
	import {
		axioms, development, keyItems, kindOf, label, markName, printAxioms, readoutLine, sentences, statementLines,
		statementTitle, text, theoremRows, words, wordsTall
	} from '../s8.ts';
	import { label as label1 } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let selected: string | null = $state(null);

	const wide = $derived(proofMapFigure({ selected }, 1, words, 'wide'));
	const tall = $derived(proofMapFigure({ selected }, 1, wordsTall, 'tall'));
	const live = $derived(sentences(selected));
	const shownTheorem = $derived(THEOREMS.find((t) => t.name === selected) ?? THEOREMS.find((t) => t.short === 'n1')!);
	const key = keyItems();
	const crossSvg = toSvg(regCrossFigure(0), { decorative: true });
	const tallOrder = theoremOrder('tall');
	// print: three named states as small multiples
	const printStates = ['AlmostIdempotent.n1', 'AlmostIdempotent.n2', 'AlmostIdempotent.n3'].map((id) => ({
		id, list: proofMapFigure({ selected: id }, 1, wordsTall, 'tall'), name: markName(id)
	}));

	function select(id: string | null) {
		selected = id && isMark(id) ? id : null;
		try {
			const h = new URLSearchParams(location.hash.slice(1));
			if (selected) h.set('s8.mark', selected); else h.delete('s8.mark');
			const s = h.toString();
			history.replaceState(null, '', s ? `#${s}` : location.pathname + location.search);
		} catch { /* no history in this context */ }
	}
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const m = h.get('s8.mark');
		if (m && isMark(m)) selected = m;
	});

	/** Arrow keys move the focus to the nearest mark in that direction. */
	function arrows(e: KeyboardEvent, map: ProofMap, cls: string) {
		const dir: Record<string, [number, number]> = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] };
		if (e.key === 'Escape') { select(null); return; }
		if (!(e.key in dir)) return;
		const from = map.hits.find((h) => h.id === (e.target as HTMLElement).dataset.id);
		if (!from) return;
		e.preventDefault();
		const [dx, dy] = dir[e.key];
		let best: Hit | null = null, bestScore = Infinity;
		for (const h of map.hits) {
			const ax = h.x - from.x, ay = h.y - from.y;
			const along = ax * dx + ay * dy, across = Math.abs(ax * dy - ay * dx);
			if (along <= 0.5) continue;
			const score = along + 2.5 * across;
			if (score < bestScore) { best = h; bestScore = score; }
		}
		if (best) {
			const el = document.querySelector<HTMLButtonElement>(`.${cls} [data-id="${CSS.escape(best.id)}"]`);
			el?.focus();
			select(best.id);
		}
	}
	const pct = (v: number, of: number) => `${(100 * v) / of}%`;
</script>

{#snippet map(fig: ProofMap, cls: string)}
	<div class="mapbox {cls}" role="group" aria-label={fig.alt}>
		{@html toSvg(fig, { decorative: true })}
		{#each fig.hits as h (h.id)}
			<button
				type="button"
				class="hit"
				data-id={h.id}
				style:left={pct(h.x - h.r, fig.width)}
				style:top={pct(h.y - h.r, fig.height)}
				style:width={pct(2 * h.r, fig.width)}
				style:height={pct(2 * h.r, fig.height)}
				aria-label={markName(h.id)}
				aria-pressed={selected === h.id}
				data-kind={kindOf(h.id)}
				onclick={() => select(h.id)}
				onfocus={() => select(h.id)}
				onkeydown={(e) => arrows(e, fig, cls)}
			></button>
		{/each}
	</div>
{/snippet}

<section class="sheet s8" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={0} />
	<header class="head">
		<SheetHead name={label1('sheetName')} of={label1('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine()} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="lead">{@html para}</p>{/each}
		{#each text.authorship as para}<p>{@html para}</p>{/each}
	</div>

	<div class="read" aria-live="polite">
		{#each live as s}<p>{@html s}</p>{/each}
	</div>

	<figure class="fig map">
		<figcaption>
			<h3 class="label wide-only">{label('mapTitle')}</h3>
			<h3 class="label tall-only">{label('mapTitleTall')}</h3>
			<p class="cap hint">{label('mapHint')}</p>
		</figcaption>
		<div class="wide-only">{@render map(wide, 'mw')}</div>
		<div class="tall-only">
			{@render map(tall, 'mt')}
			<ol class="tallnames" aria-hidden="true">
				{#each tallOrder as t (t.name)}<li>{words.theorems[t.short]}</li>{/each}
			</ol>
		</div>
		<div class="caption wide-only">
			{#each text.caption as para}<p>{@html para}</p>{/each}
		</div>
		<div class="caption tall-only">
			{#each text.captionTall as para}<p>{@html para}</p>{/each}
		</div>
	</figure>

	<div class="print-states" aria-hidden="true">
		<p class="label">{label('printTitle')}</p>
		<div class="row">
			{#each printStates as s (s.id)}
				<div>{@html toSvg(s.list, { decorative: true })}<p>{s.name}</p></div>
			{/each}
		</div>
	</div>

	<div class="lean">
		<div class="theorems">
			<h3 class="label">{label('theoremsTitle')}</h3>
			<ul>
				{#each theoremRows as r (r.t.name)}
					<li>
						<button type="button" aria-pressed={selected === r.t.name} onclick={() => select(selected === r.t.name ? null : r.t.name)}>
							<span class="plain">{r.plain}</span>
							<code>{r.t.short}</code>
							<span class="ln">{r.lines}</span>
						</button>
					</li>
				{/each}
			</ul>
			<p class="small">{development}</p>
		</div>
		<div class="statement">
			<h3 class="label">{statementTitle(shownTheorem)}</h3>
			<pre aria-label={statementTitle(shownTheorem)}>{#each statementLines(shownTheorem) as l (l.n)}<span class="line"><span class="ln">{l.n}</span>{l.text}</span>{/each}</pre>
		</div>
		<div class="axioms">
			<h3 class="label">{label('axiomsTitle')}</h3>
			<dl>
				{#each axioms as a (a.name)}<div><dt><code>{a.name}</code></dt><dd>{a.text}</dd></div>{/each}
			</dl>
			<h3 class="label">{printAxioms.title}</h3>
			<pre class="ax">{#each printAxioms.lines as l (l.n)}<span class="line"><span class="ln">{l.n}</span>{l.text}</span>{/each}</pre>
			<p class="small">{printAxioms.checked}</p>
		</div>
	</div>

	<div class="prose">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<div class="key8" aria-label={key.lead}>
			{#each key.items as k (k.name)}
				<span class="entry">
					<i aria-hidden="true">{@html k.glyph === 'cross' ? crossSvg : toSvg(keyGlyph(k.glyph), { decorative: true })}</i>
					<span>{k.text}</span>
				</span>
			{/each}
		</div>
		<Slug />
	</footer>
</section>

<style>
	.s8 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-rows: auto auto 1fr;
		grid-template-areas: 'head head' 'text map' 'read map' 'lean lean' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.read { grid-area: read; align-self: start; }
	.map { grid-area: map; }
	.lean { grid-area: lean; }
	.prose { grid-area: prose; }
	.foot { grid-area: foot; }
	.print-states { display: none; }

	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text p { margin: 0 0 var(--sp-3); }
	.text, .read { max-width: 340px; }
	.text .lead { font-size: var(--fs-claim); line-height: 1.45; }
	.read { margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3); min-height: 12em; }
	.read p { font-size: var(--fs-small); line-height: 1.45; margin: 0 0 var(--sp-2); }
	.read :global(code), .lean code { font-family: var(--f-num); font-size: 0.95em; }

	.fig { margin: 0; min-width: 0; }
	.fig figcaption { margin: var(--sp-4) 0 var(--sp-2); }
	.fig h3 { margin: 0 0 2px; }
	.fig .cap { font-size: var(--fs-small); line-height: 1.4; margin: 0; }
	.mapbox { position: relative; }
	.mapbox :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.hit {
		position: absolute; border: 0; padding: 0; margin: 0; background: none; cursor: pointer;
		border-radius: 50%;
	}
	.hit:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }
	.tall-only { display: none; }
	.caption { font-size: var(--fs-small); line-height: 1.45; max-width: 78ch; }
	.caption :global(p) { margin: var(--sp-3) 0 0; }

	.lean {
		display: grid; grid-template-columns: 340px minmax(0, 1.25fr) minmax(0, 1fr); column-gap: var(--sp-6);
		margin-top: var(--sp-6); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3);
	}
	.lean h3 { margin: 0 0 var(--sp-2); }
	.lean ul { list-style: none; margin: 0 0 var(--sp-3); padding: 0; }
	.lean li button {
		display: grid; grid-template-columns: 1fr auto; column-gap: var(--sp-2); width: 100%; text-align: left;
		border: 0; background: none; font: inherit; color: inherit; cursor: pointer; padding: 5px 0;
		border-bottom: var(--hair) solid var(--rule);
	}
	.lean li button[aria-pressed='true'] { border-bottom: var(--hair-strong) solid var(--ink); }
	.lean li button:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }
	.lean .plain { font-size: var(--fs-small); grid-column: 1 / -1; }
	.lean li code { font-size: 13px; }
	.lean .ln { font-family: var(--f-num); font-size: var(--fs-num-s); color: var(--muted-text); }
	.lean li .ln { text-align: right; }
	.small { font-size: var(--fs-small); line-height: 1.45; color: var(--muted-text); margin: 0; }
	pre {
		font-family: var(--f-num); font-size: 12.5px; line-height: 1.5; margin: 0 0 var(--sp-3);
		white-space: pre-wrap; overflow-wrap: anywhere;
	}
	pre .line { display: block; padding-left: 4.4ch; text-indent: -4.4ch; }
	pre .ln { display: inline-block; width: 3.2ch; margin-right: 1.2ch; text-align: right; user-select: none; text-indent: 0; }
	pre .ln { color: var(--muted-text); }
	.axioms dl { margin: 0 0 var(--sp-4); }
	.axioms dl div { display: grid; grid-template-columns: 9.5em 1fr; column-gap: var(--sp-2); padding: 4px 0; border-bottom: var(--hair) solid var(--rule); }
	.axioms dt code { font-size: 13px; }
	.axioms dd { margin: 0; font-size: var(--fs-small); line-height: 1.4; }
	pre.ax { font-size: 11.5px; }

	.prose {
		display: grid; grid-template-columns: 340px minmax(0, 62ch); column-gap: var(--sp-6);
		margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3);
	}
	.prose :global(p) { margin: 0 0 var(--sp-3); break-inside: avoid; }

	.foot { margin-top: var(--sp-5); }
	.key8 {
		display: flex; flex-wrap: wrap; gap: var(--sp-2) var(--sp-4); font-size: 13px; line-height: 1.35;
		border-top: var(--hair) solid var(--ink); padding-top: var(--sp-2);
	}
	.key8 .entry { display: inline-flex; align-items: flex-start; gap: 6px; max-width: 46ch; }
	.key8 i { flex: none; width: 34px; height: 20px; display: inline-block; }
	.key8 i :global(svg) { width: 100%; height: 100%; overflow: visible; display: block; }

	@media screen and (max-width: 980px) {
		.s8 { grid-template-columns: minmax(0, 1fr); grid-template-rows: none; grid-template-areas: 'head' 'text' 'map' 'read' 'lean' 'prose' 'foot'; }
		.read {
			position: sticky; bottom: 0; z-index: 2; background: var(--paper); max-height: 42vh; overflow-y: auto;
			margin-top: var(--sp-3); padding-bottom: var(--sp-2); border-top: var(--hair-strong) solid var(--ink);
		}
		.wide-only { display: none; }
		.tall-only { display: block; }
		.mapbox.mt { max-width: 360px; }
		.tallnames { font-size: 13px; padding-left: 1.6em; margin: var(--sp-2) 0 0; columns: 2; column-gap: var(--sp-4); }
		.mapbox :global(svg .fig-label) { font-size: 13px; }
		.lean { grid-template-columns: minmax(0, 1fr); row-gap: var(--sp-5); }
		.prose { grid-template-columns: minmax(0, 1fr); }
		.text, .read { max-width: none; }
		.read { min-height: 0; }
		.key8 { display: grid; }
	}
	@media print {
		.s8 { grid-template-columns: 1fr; grid-template-rows: none; grid-template-areas: 'head' 'text' 'map' 'read' 'lean' 'prose' 'foot'; }
		.hint, .read { display: none; }
		.print-states { display: block; break-inside: avoid; }
		.print-states .row { display: grid; grid-template-columns: repeat(3, 1fr); gap: var(--sp-4); }
		.print-states :global(svg) { width: 100%; height: auto; display: block; }
		.print-states p { font-size: 11px; margin: 4px 0 0; }
		.lean { grid-template-columns: 1fr 1fr; }
		.lean .statement { grid-column: 1 / -1; }
		.hit { display: none; }
		.mapbox.mw { width: 88%; }
	}
</style>
