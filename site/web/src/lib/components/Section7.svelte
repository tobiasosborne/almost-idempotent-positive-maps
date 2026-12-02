<script lang="ts">
	/**
	 * Proof sheet 7: "One dimension short". The spin-factor family for k = 4, 5, 6 on one common
	 * scale of distance from Φ: the same form printed twice, the pink impression off by the defect,
	 * the offset shrinking down the rows, and a fixed green edge at the proved 1/3 that it never
	 * approaches. Numbers from site/data/spin-family.json. Press a row to read its numbers in the
	 * readout line. State linkable as #s7.k=5.
	 */
	import { NARROW, WIDE, axisFigure, headFigure, rowFigure } from '../../../../core/section7.ts';
	import { toSvg } from '../../../../core/svg.ts';
	import { regCrossFigure } from '../../../../core/furniture.ts';
	import { onMount } from 'svelte';
	import { axisMarks, key, label, readoutLine, rowWords, rows, sentence, simplexLine, text, third } from '../s7.ts';
	import { label as s1label } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let k = $state(4);
	const r = $derived(rows.find((x) => x.k === k) ?? rows[0]);

	const svg = (l: Parameters<typeof toSvg>[0]) => toSvg(l, { decorative: true });
	const figs = rows.map((x) => ({ row: x, wide: svg(rowFigure(x, WIDE, 1, rowWords(x))), narrow: svg(rowFigure(x, NARROW, 1, rowWords(x))) }));
	const headWords = { label: label('greenLabel') };
	const head = { wide: svg(headFigure(WIDE, third, headWords)), narrow: svg(headFigure(NARROW, third, headWords)) };
	const axis = { wide: svg(axisFigure(WIDE, third, axisMarks)), narrow: svg(axisFigure(NARROW, third, axisMarks)) };

	function setHash(key: string, v: string) {
		const h = new URLSearchParams(location.hash.slice(1));
		h.set(key, v);
		history.replaceState(null, '', '#' + h.toString());
	}
	function choose(x: number) {
		k = x;
		setHash('s7.k', String(x));
	}
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const v = Number(h.get('s7.k'));
		if (rows.some((x) => x.k === v)) k = v;
	});
</script>

<section class="sheet s7" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={r.defectHermitian.value} symbol="defect on hermitian inputs" />
	<header class="head">
		<SheetHead name={s1label('sheetName')} of={s1label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(r)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
	</div>
	<p class="read" aria-live="polite">{@html sentence(r)}</p>

	<figure class="fig7" role="group" aria-label={label('figLabel')}>
		<div class="w">{@html head.wide}</div>
		<div class="nw">{@html head.narrow}</div>
			{#each figs as f (f.row.k)}
				<button
					type="button"
					class="row7"
					aria-pressed={f.row.k === k}
					aria-label={label('rowAria', { k: String(f.row.k), n: String(f.row.n), v: f.row.defectHermitian.value.toFixed(4) })}
					onclick={() => choose(f.row.k)}
				>
					<span class="w">{@html f.wide}</span>
					<span class="nw">{@html f.narrow}</span>
				</button>
			{/each}
		<div class="w">{@html axis.wide}</div>
		<div class="nw">{@html axis.narrow}</div>
		<figcaption>
			{#each text.caption as para}<p>{@html para}</p>{/each}
			<p class="second">{@html simplexLine}</p>
		</figcaption>
	</figure>

	<div class="prose">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<div class="colourbar">
			{#each key as e (e.text)}
				<span class="entry"><i class="sw sw7-{e.swatch}" aria-hidden="true"></i>{@html e.text}</span>
			{/each}
		</div>
		<Slug />
	</footer>
</section>

<style>
	.s7 {
		display: grid;
		grid-template-columns: minmax(0, 1fr) 340px;
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text read' 'fig fig' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.fig7 { grid-area: fig; margin: var(--sp-5) 0 0; min-width: 0; }
	.prose { grid-area: prose; columns: 2; column-gap: var(--sp-6); margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3); }
	.prose p { margin: 0 0 var(--sp-3); break-inside: avoid; }
	.foot { grid-area: foot; margin-top: var(--sp-5); }

	.text h2 { margin: var(--sp-5) 0 var(--sp-2); }
	.text .claim { margin: 0 0 var(--sp-4); }
	.read { grid-area: read; align-self: end; margin: 0 0 4px; }
	.text .claim { max-width: 46ch; margin-bottom: 0; }

	.fig7 :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	figcaption { font-size: var(--fs-small); line-height: 1.45; margin-top: var(--sp-3); max-width: 90ch; }
	figcaption p { margin: 0 0 var(--sp-2); }
	.second { color: var(--muted-text); }
	.nw { display: none; }
	.row7 { display: block; width: 100%; border: 0; background: none; padding: 0; margin: 0; cursor: pointer; font: inherit; color: inherit; text-align: left; position: relative; }
	.row7[aria-pressed='true']::before { content: ''; position: absolute; left: -12px; top: 18%; bottom: 18%; border-left: 3px solid var(--ink); }
	.row7:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }

	.colourbar .entry { white-space: nowrap; display: inline-flex; align-items: baseline; }
	.sw7-ink { --c: var(--ink); }
	.sw7-pink { --c: var(--pink); }
	.sw7-green { --c: var(--green); }

	@media screen and (max-width: 980px) {
		.s7 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'read' 'fig' 'prose' 'foot'; }
		.read { margin-top: var(--sp-3); }
		.w { display: none; }
		.nw { display: block; }
		.row7[aria-pressed='true']::before { left: -9px; }
		.prose { columns: 1; }
		.colourbar { display: grid; gap: var(--sp-1); }
		.colourbar .entry { white-space: normal; }
	}
	@media print {
		.row7[aria-pressed='true']::before { display: none; }
		.fig7 { break-inside: avoid; }
	}
</style>
