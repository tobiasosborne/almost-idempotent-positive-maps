<script lang="ts">
	/**
	 * Proof sheet 7: "One dimension short". The spin-factor family for k = 4, 5, 6 on one common
	 * scale of distance from Φ: the second impression lands closer as n grows, the green (every exact
	 * positive unital idempotent) stays at least 1/3 away. Numbers from site/data/spin-family.json.
	 * One interaction: press a row to read its numbers. State linkable as #s7.k=5.
	 */
	import { NARROW, WIDE, axisFigure, headFigure, rowFigure } from '../../../../core/section7.ts';
	import { toSvg } from '../../../../core/svg.ts';
	import { regCrossFigure } from '../../../../core/furniture.ts';
	import { onMount } from 'svelte';
	import { axisMarks, key, label, readoutLine, rowWords, rows, sentences, simplexLine, text, third } from '../s7.ts';
	import { label as s1label } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let k = $state(4);
	const r = $derived(rows.find((x) => x.k === k) ?? rows[0]);

	const headWords = { edge: label('greenEdge'), label: label('greenLabel') };
	const figs = rows.map((x) => ({
		row: x,
		wide: toSvg(rowFigure(x, WIDE, 1, rowWords(x)), { decorative: true }),
		narrow: toSvg(rowFigure(x, NARROW, 1, rowWords(x)), { decorative: true })
	}));
	const head = { wide: toSvg(headFigure(WIDE, third, headWords), { decorative: true }), narrow: toSvg(headFigure(NARROW, third, headWords), { decorative: true }) };
	const axis = { wide: toSvg(axisFigure(WIDE, third, axisMarks), { decorative: true }), narrow: toSvg(axisFigure(NARROW, third, axisMarks), { decorative: true }) };
	const cross = $derived(toSvg(regCrossFigure(r.defectHermitian.value), { decorative: true }));

	const HASH = 's7.k';
	function choose(x: number) {
		k = x;
		const h = new URLSearchParams(location.hash.slice(1));
		h.set(HASH, String(x));
		history.replaceState(null, '', '#' + h.toString());
	}
	onMount(() => {
		const v = Number(new URLSearchParams(location.hash.slice(1)).get(HASH));
		if (rows.some((x) => x.k === v)) k = v;
	});
</script>

<section class="sheet s7" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={r.defectHermitian.value} />
	<header class="head">
		<SheetHead name={s1label('sheetName')} of={s1label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(r)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
	</div>
	<div class="read" aria-live="polite">
		{#each sentences(r) as s}<p>{@html s}</p>{/each}
	</div>

	<figure class="fig7" role="group" aria-label={label('figLabel')}>
		<div class="w">{@html head.wide}</div>
		<div class="nw">{@html head.narrow}</div>
		{#each figs as f (f.row.k)}
			<button
				type="button"
				class="row7"
				aria-pressed={f.row.k === k}
				aria-label={label('rowAria', { k: String(f.row.k), n: String(f.row.n), v: String(f.row.defectHermitian.value.toFixed(4)) })}
				onclick={() => choose(f.row.k)}
			>
				<span class="w">{@html f.wide}</span>
				<span class="nw">{@html f.narrow}</span>
			</button>
		{/each}
		<div class="w">{@html axis.wide}</div>
		<div class="nw">{@html axis.narrow}</div>
		<p class="second">{@html simplexLine}</p>
	</figure>

	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="prose">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<div class="colourbar">
			{#each key as e (e.text)}
				<span class="entry">
					{#if e.swatch === 'reg'}
						<i class="sw-reg" aria-hidden="true">{@html cross}</i>
					{:else}
						<i class="sw sw7-{e.swatch}" aria-hidden="true"></i>
					{/if}
					{@html e.text}
				</span>
			{/each}
		</div>
		<Slug />
	</footer>
</section>

<style>
	.s7 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text read' 'fig fig' 'cap cap' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.read { grid-area: read; align-self: end; max-width: 70ch; }
	.fig7 { grid-area: fig; margin: var(--sp-5) 0 0; }
	.caption { grid-area: cap; font-size: var(--fs-small); line-height: 1.45; max-width: none; }
	.caption p { margin: var(--sp-3) 0 0; }
	.prose { grid-area: prose; columns: 2; column-gap: var(--sp-6); margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3); }
	.prose p { margin: 0 0 var(--sp-3); break-inside: avoid; }
	.foot { grid-area: foot; margin-top: var(--sp-5); }

	.text h2 { margin: var(--sp-5) 0 var(--sp-2); }
	.text .claim { margin: 0; max-width: 32ch; }
	.read p { margin: 0 0 var(--sp-2); }
	.read p:nth-child(n + 2) { font-size: var(--fs-small); line-height: 1.45; }

	.fig7 :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.nw { display: none; }
	.row7 { display: block; width: 100%; border: 0; background: none; padding: 0; margin: 0; cursor: pointer; font: inherit; color: inherit; text-align: left; position: relative; }
	.row7[aria-pressed='true']::before { content: ''; position: absolute; left: -16px; top: 4px; bottom: 30px; border-left: 3px solid var(--ink); }
	.row7:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }
	.second { font-size: var(--fs-small); color: var(--muted-text); margin: var(--sp-3) 0 0; }

	.colourbar .entry { white-space: nowrap; display: inline-flex; align-items: baseline; }
	.sw7-ink { --c: var(--ink); }
	.sw7-pink { --c: var(--pink); }
	.sw7-green { --c: var(--green); opacity: 0.3; }
	.sw-reg { display: inline-block; width: 22px; height: 22px; vertical-align: -6px; margin-right: 4px; }
	.sw-reg :global(svg) { width: 100%; height: 100%; overflow: visible; }

	@media screen and (max-width: 980px) {
		.s7 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'read' 'fig' 'cap' 'prose' 'foot'; }
		.read { margin-top: var(--sp-3); }
		.w { display: none; }
		.nw { display: block; }
		.row7[aria-pressed='true']::before { left: -10px; }
		.prose { columns: 1; }
		.colourbar { display: grid; gap: var(--sp-1); }
		.colourbar .entry { white-space: normal; }
	}
	@media print {
		.s7 .read p:last-child { display: block; }
		.row7[aria-pressed='true']::before { display: none; }
		.fig7 { break-inside: avoid; }
	}
</style>
