<script lang="ts">
	/**
	 * Proof sheet 8, "How sure we are". State: the pressed mark of the proof map (a lemma id or the
	 * Lean name of a theorem), or none. Everything printed comes from site/data through
	 * site/core/section8.ts; the words from site/content/08-how-sure.md through s8.ts.
	 */
	import { onMount } from 'svelte';
	import { writeHash } from '../hash.ts';
	import { toSvg } from '../../../../core/svg.ts';
	import { isMark, keyGlyph, proofMapFigure, resolveMark, theoremOrder, THEOREMS } from '../../../../core/section8.ts';
	import type { Hit, ProofMap } from '../../../../core/section8.ts';
	import {
		axioms, keyItems, kindOf, label, markName, printAxioms, readoutLine, sentences, statementLines,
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
	const tallOrder = theoremOrder('tall');
	// print: three named states as small multiples
	const printStates = ['AlmostIdempotent.n1', 'AlmostIdempotent.n2', 'AlmostIdempotent.n3'].map((id) => ({
		id, list: proofMapFigure({ selected: id }, 1, wordsTall, 'tall'), name: markName(id)
	}));

	function select(id: string | null) {
		selected = id && isMark(id) ? id : null;
		// a theorem is written by its short Lean name (n1, side_spin), a lemma by its id
		writeHash({ 's8.mark': selected ? THEOREMS.find((t) => t.name === selected)?.short ?? selected : null });
	}
	// the verbatim statement and the #print axioms output: open on a wide screen and in print, one
	// press away on a phone
	let openCode = $state(false);
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		selected = resolveMark(h.get('s8.mark'));
		const mq = matchMedia('(min-width: 981px)');
		const set = () => (openCode = mq.matches);
		set();
		mq.addEventListener('change', set);
		const print = () => (openCode = true);
		addEventListener('beforeprint', print);
		addEventListener('afterprint', set);
		return () => { mq.removeEventListener('change', set); removeEventListener('beforeprint', print); removeEventListener('afterprint', set); };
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
	/**
	 * A tap (touch or pen) selects the nearest mark within 22 px, so every mark takes a 44 px tap
	 * although it is drawn 18 px across; where two marks are nearer than that, the nearer one wins.
	 */
	function tap(e: MouseEvent, fig: ProofMap) {
		const kind = (e as PointerEvent).pointerType;
		if (kind !== 'touch' && kind !== 'pen') return;
		const r = (e.currentTarget as HTMLElement).getBoundingClientRect();
		const k = r.width / fig.width;
		const x = (e.clientX - r.left) / k, y = (e.clientY - r.top) / k;
		let best: Hit | null = null, d = 22 / k;
		for (const h of fig.hits) {
			const dh = Math.hypot(h.x - x, h.y - y);
			if (dh < d) { best = h; d = dh; }
		}
		if (!best) return;
		e.stopPropagation();
		select(best.id);
	}
</script>

{#snippet map(fig: ProofMap, cls: string)}
	<div class="mapbox {cls}" role="group" aria-label={fig.alt} onclickcapture={(e) => tap(e, fig)}>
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
	<RegMarks eta={0} symbol="" />
	<header class="head">
		<SheetHead name={label1('sheetName')} of={label1('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine()} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="lead">{@html para}</p>{/each}
		{#each text.authorship as para}<p>{@html para}</p>{/each}
	</div>

	<div class="legend">
		<h3 class="label wide-only">{label('mapTitle')}</h3>
		<h3 class="label tall-only">{label('mapTitleTall')}</h3>
		<div class="caption wide-only">{#each text.caption as para}<p>{@html para}</p>{/each}</div>
		<div class="caption tall-only">{#each text.captionTall as para}<p>{@html para}</p>{/each}</div>
	</div>

	<div class="key8" aria-label={key.lead}>
			{#each key.items as k (k.name)}
				<span class="entry">
					<i aria-hidden="true">{@html toSvg(keyGlyph(k.glyph), { decorative: true })}</i>
					<span>{k.text}</span>
				</span>
			{/each}
	</div>

	<figure class="fig map">
		<div class="wide-only">{@render map(wide, 'mw')}</div>
		<div class="tall-only">
			{@render map(tall, 'mt')}
			<ol class="tallnames" aria-hidden="true">
				{#each tallOrder as t (t.name)}<li>{words.theorems[t.short]}</li>{/each}
			</ol>
		</div>
	</figure>

	<div class="read" aria-live="polite">
		{#if live.length}{#each live as s}<p>{@html s}</p>{/each}{:else}<p class="hint">{label('mapHint')}</p>{/if}
	</div>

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
		</div>
		<details class="statement" bind:open={openCode}>
			<summary>{label('showStatement')}</summary>
			<h3 class="label">{statementTitle(shownTheorem)}</h3>
			<pre aria-label={statementTitle(shownTheorem)}>{#each statementLines(shownTheorem) as l (l.n)}<span class="line"><span class="ln">{l.n}</span>{l.text}</span>{/each}</pre>
		</details>
		<div class="axioms">
			<h3 class="label">{label('axiomsTitle')}</h3>
			<dl>
				{#each axioms as a (a.name)}<div><dt><code>{a.name}</code></dt><dd>{a.text}</dd></div>{/each}
			</dl>
			<p class="small">{printAxioms.verify}</p>
			<details bind:open={openCode}>
				<summary>{label('showPrintAxioms')}</summary>
				<h3 class="label">{printAxioms.title}</h3>
				<pre class="ax">{#each printAxioms.lines as l (l.n)}<span class="line"><span class="ln">{l.n}</span>{l.text}</span>{/each}</pre>
			</details>
			<p class="small">{printAxioms.checked}</p>
		</div>
	</div>

	<div class="prose">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<Slug />
	</footer>
</section>

<style>
	/* code: its own complete face. Noto Sans Mono covers every character of the eight statements and
	   of the #print axioms output (the test in site/core/section8.test.ts lists them). */
	@font-face {
		font-family: 'S8 Code';
		src: url('../../../../design/fonts/NotoSansMono-Regular.ttf') format('truetype');
		font-display: swap;
	}
	.s8 {
		--f-code: 'S8 Code', 'Cutive Mono', monospace;
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-rows: auto auto 1fr;
		grid-template-areas: 'head head' 'text legend' 'text key' 'map map' 'read read' 'lean lean' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.legend { grid-area: legend; }
	.key8 { grid-area: key; align-self: start; }
	.read { grid-area: read; }
	.map { grid-area: map; }
	.lean { grid-area: lean; }
	.prose { grid-area: prose; }
	.foot { grid-area: foot; }
	.print-states { display: none; }

	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text p { margin: 0 0 var(--sp-3); }
	.text .lead { font-size: var(--fs-claim); line-height: 1.45; }
	.legend { padding-top: var(--sp-5); }
	.legend h3 { margin: 0 0 var(--sp-2); }
	.caption { font-size: var(--fs-small); line-height: 1.45; max-width: 92ch; }
	.caption :global(p) { margin: 0 0 var(--sp-3); }

	/* the readout of the pressed mark: held at the foot of the window while the map is in view */
	.read {
		position: sticky; bottom: 0; z-index: 2; background: var(--paper);
		border-top: var(--hair-strong) solid var(--ink); padding: var(--sp-2) 0 var(--sp-2);
		display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); column-gap: var(--sp-6); min-height: 4.6em;
	}
	.read p { font-size: var(--fs-small); line-height: 1.45; margin: 0; }
	.read .hint { color: var(--muted-text); grid-column: 1 / -1; }
	.read :global(code), .lean code { font-family: var(--f-code); font-size: 0.92em; }

	.fig { margin: var(--sp-3) 0 0; min-width: 0; }
	.mapbox { position: relative; }
	.mapbox :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.mapbox.mw :global(svg .fig-label) {
		font-size: 12px; paint-order: stroke; stroke: var(--paper); stroke-width: 3.5px; stroke-linejoin: round;
	}
	.hit {
		position: absolute; border: 0; padding: 0; margin: 0; background: none; cursor: pointer;
		border-radius: 50%;
	}
	.hit:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }
	.tall-only { display: none; }

	.key8 {
		display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: var(--sp-2) var(--sp-5);
		font-size: 13px; line-height: 1.35; border-top: var(--hair) solid var(--rule); padding-top: var(--sp-2);
	}
	.key8 .entry { display: flex; align-items: flex-start; gap: 8px; }
	.key8 i { flex: none; width: 34px; height: 22px; display: inline-block; }
	.key8 i :global(svg) { width: 100%; height: 100%; overflow: visible; display: block; }

	.lean {
		display: grid; grid-template-columns: 340px minmax(0, 1.25fr) minmax(0, 1fr); column-gap: var(--sp-6);
		margin-top: var(--sp-5); padding-top: var(--sp-3);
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
	.small { font-size: var(--fs-small); line-height: 1.45; color: var(--muted-text); margin: 0 0 var(--sp-3); }
	details summary { display: none; }
	pre {
		font-family: var(--f-code); font-size: 12px; line-height: 1.55; margin: 0 0 var(--sp-3);
		white-space: pre-wrap; overflow-wrap: anywhere;
	}
	pre .line { display: block; padding-left: 4.4ch; text-indent: -4.4ch; }
	pre .ln { display: inline-block; width: 3.2ch; margin-right: 1.2ch; text-align: right; user-select: none; text-indent: 0; }
	pre .ln { color: var(--muted-text); }
	.axioms dl { margin: 0 0 var(--sp-3); }
	.axioms dl div { display: grid; grid-template-columns: 9.5em 1fr; column-gap: var(--sp-2); padding: 4px 0; border-bottom: var(--hair) solid var(--rule); }
	.axioms dt code { font-size: 13px; }
	.axioms dd { margin: 0; font-size: var(--fs-small); line-height: 1.4; }
	pre.ax { font-size: 11px; }

	.prose {
		display: grid; grid-template-columns: 340px minmax(0, 62ch); column-gap: var(--sp-6);
		margin-top: var(--sp-4); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3);
	}
	.prose :global(p) { margin: 0 0 var(--sp-3); break-inside: avoid; }
	.prose :global(p:first-child) { grid-column: 2; }
	.prose :global(p + p) { grid-column: 2; }

	.foot { margin-top: var(--sp-5); }

	@media screen and (max-width: 980px) {
		.s8 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'legend' 'map' 'read' 'key' 'lean' 'prose' 'foot'; }
		.legend { padding-top: 0; }
		.read { grid-template-columns: minmax(0, 1fr); max-height: 42vh; overflow-y: auto; row-gap: var(--sp-2); }
		.wide-only { display: none; }
		.tall-only { display: block; }
		.mapbox.mt { max-width: 360px; }
		.tallnames { font-size: 13px; padding-left: 1.6em; margin: var(--sp-2) 0 0; columns: 2; column-gap: var(--sp-4); }
		.mapbox :global(svg .fig-label) { font-size: 13px; }
		.key8 { grid-template-columns: minmax(0, 1fr); margin-top: var(--sp-4); }
		.lean { grid-template-columns: minmax(0, 1fr); row-gap: var(--sp-4); }
		/* the eight theorems as a compact list: plain name, Lean name and lines on one line */
		.lean li button { grid-template-columns: minmax(0, 1fr) auto auto; padding: 3px 0; align-items: baseline; }
		.lean .plain { grid-column: auto; }
		.lean li code { font-size: 11.5px; }
		details summary {
			display: list-item; cursor: pointer; font-size: var(--fs-small); padding: 6px 0;
			border-bottom: var(--hair) solid var(--rule);
		}
		details summary:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }
		details[open] summary { margin-bottom: var(--sp-2); }
		.prose { grid-template-columns: minmax(0, 1fr); }
		.prose :global(p) { grid-column: 1 !important; }
	}
	/* touch: the rows of the list and the two disclosures take a tap of at least 44 px */
	@media screen and (pointer: coarse) {
		.lean li button { min-height: 44px; align-content: center; }
		details summary { min-height: 44px; box-sizing: border-box; padding-top: 11px; padding-bottom: 11px; }
	}
	@media print {
		.s8 { grid-template-columns: 1fr; grid-template-areas: 'head' 'text' 'legend' 'key' 'map' 'lean' 'prose' 'foot'; }
		.read { display: none; }
		.print-states { display: block; break-inside: avoid; }
		.print-states .row { display: grid; grid-template-columns: repeat(3, 1fr); gap: var(--sp-4); }
		.print-states :global(svg) { width: 100%; height: auto; display: block; }
		.print-states p { font-size: 11px; margin: 4px 0 0; }
		.lean { grid-template-columns: 1fr 1fr; }
		.lean .statement { grid-column: 1 / -1; }
		.hit { display: none; }
	}
</style>
