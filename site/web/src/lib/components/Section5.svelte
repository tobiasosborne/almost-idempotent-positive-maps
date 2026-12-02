<script lang="ts">
	/**
	 * Proof sheet 5: "Cutting along a projection". State: the direction v (upper half-sphere), the rank
	 * of p and the seed of the matrix a. Everything printed is computed from them by
	 * site/core/section5.ts (and so by site/engine).
	 * Linkable: #s5.v=0.42,0.3&s5.rank=2&s5.seed=7
	 */
	import { DEFAULT5, PAD, gridFigure, padFigure, padV, peirceModel, unitV } from '../../../../core/section5.ts';
	import type { Section5State } from '../../../../core/section5.ts';
	import { keyFor, toSvg } from '../../../../core/index.ts';
	import { onMount } from 'svelte';
	import { gridWords, keyEntries, label, padWords, readoutLine, sentences, text, worst } from '../s5.ts';
	import { label as sheetLabel } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let v: [number, number] = $state(DEFAULT5.v);
	let rank: 1 | 2 = $state(DEFAULT5.rank);
	let seed = $state(DEFAULT5.seed);

	const st: Section5State = $derived({ v, rank, seed });
	const model = $derived(peirceModel(st));
	const gA = $derived(gridFigure(st, 'a', 1, gridWords, model));
	const gPA = $derived(gridFigure(st, 'pa', 1, gridWords, model));
	const pad = $derived(padFigure(st, padWords));
	const present = $derived(keyFor([gA, gPA, pad]));
	const key = keyEntries();
	const eta = $derived(worst(model));

	const named: { name: string; st: Section5State }[] = [
		{ name: label('printOne'), st: { ...DEFAULT5, rank: 1 } },
		{ name: label('printTwo'), st: { ...DEFAULT5, rank: 2 } },
		{ name: label('printAxis'), st: { ...DEFAULT5, v: [0, 0], rank: 1 } }
	];
	const multiples = named.map((x) => ({ name: x.name, a: gridFigure(x.st, 'a', 1, gridWords), pa: gridFigure(x.st, 'pa', 1, gridWords) }));

	// dragging v on the pad
	let padEl: HTMLDivElement | undefined = $state();
	let dragging = false;
	const r3 = (x: number) => Math.round(x * 1000) / 1000;
	function setV(x: number, y: number) {
		const r = Math.hypot(x, y);
		if (r > 0.995) { x *= 0.995 / r; y *= 0.995 / r; }
		v = [r3(x), r3(y)];
	}
	function fromPointer(e: PointerEvent) {
		const svg = padEl?.querySelector('svg');
		if (!svg) return;
		const b = svg.getBoundingClientRect();
		const p = padV(((e.clientX - b.left) * PAD.width) / b.width, ((e.clientY - b.top) * PAD.height) / b.height);
		setV(p[0], p[1]);
	}
	function padKey(e: KeyboardEvent) {
		const s = e.shiftKey ? 0.01 : 0.05;
		const d: Record<string, [number, number]> = { ArrowLeft: [-s, 0], ArrowRight: [s, 0], ArrowUp: [0, s], ArrowDown: [0, -s] };
		if (e.key in d) setV(v[0] + d[e.key][0], v[1] + d[e.key][1]);
		else if (e.key === 'Home') setV(0, 0);
		else return;
		e.preventDefault();
	}

	// the state in the URL hash, under this sheet's own keys
	let ready = false;
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const pv = (h.get('s5.v') ?? '').split(',').map(Number);
		if (pv.length === 2 && pv.every(Number.isFinite)) setV(pv[0], pv[1]);
		if (h.get('s5.rank') === '2') rank = 2;
		const sd = Number(h.get('s5.seed'));
		if (h.has('s5.seed') && Number.isInteger(sd) && sd > 0) seed = sd;
		ready = true;
	});
	$effect(() => {
		const s = `${v.join(',')}|${rank}|${seed}`;
		if (!ready || !s) return;
		const h = new URLSearchParams(location.hash.slice(1));
		h.set('s5.v', v.join(','));
		h.set('s5.rank', String(rank));
		h.set('s5.seed', String(seed));
		history.replaceState(history.state, '', '#' + h.toString().replace(/%2C/g, ','));
	});
	const vt = $derived(unitV(v).map((x) => x.toFixed(2)).join(', '));
</script>

<section class="sheet s5" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks {eta} />
	<header class="head">
		<SheetHead name={sheetLabel('sheetName')} of={sheetLabel('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(st, model)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
		<div class="presets" role="group" aria-label={label('rankGroup')}>
			<button type="button" aria-pressed={rank === 1} onclick={() => (rank = 1)}>{label('rankOne')}</button>
			<button type="button" aria-pressed={rank === 2} onclick={() => (rank = 2)}>{label('rankTwo')}</button>
			<button type="button" onclick={() => (seed = seed + 1)}>{label('another')}</button>
		</div>
		<figure class="padfig">
			<figcaption>
				<h3 class="label">{label('padTitle')}</h3>
				<p class="cap">{label('padHint')}</p>
			</figcaption>
			<div
				class="pad"
				bind:this={padEl}
				tabindex="0"
				role="slider"
				aria-roledescription="movable point"
				aria-label={label('padName')}
				aria-valuenow={v[0]}
				aria-valuetext={`v = (${vt})`}
				onpointerdown={(e) => { dragging = true; padEl?.setPointerCapture(e.pointerId); fromPointer(e); }}
				onpointermove={(e) => dragging && fromPointer(e)}
				onpointerup={() => (dragging = false)}
				onpointercancel={() => (dragging = false)}
				onkeydown={padKey}
			>
				{@html toSvg(pad)}
			</div>
		</figure>
		<div class="read" aria-live="polite">
			{#each sentences(st, model) as s}<p>{@html s}</p>{/each}
		</div>
	</div>

	<figure class="fig grids">
		<figcaption>
			<h3 class="label">{label('figTitle')}</h3>
		</figcaption>
		<div class="pair">
			<div class="g">{@html toSvg(gA)}</div>
			<div class="g">{@html toSvg(gPA)}</div>
		</div>
	</figure>

	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="multiples" aria-hidden="true">
		{#each multiples as mu (mu.name)}
			<div class="mu">
				<p class="label">{mu.name}</p>
				<div class="pair">
					<div class="g">{@html toSvg(mu.a, { decorative: true })}</div>
					<div class="g">{@html toSvg(mu.pa, { decorative: true })}</div>
				</div>
			</div>
		{/each}
	</div>

	<div class="prose">
		<div class="section">
			{#each text.body as para}<p>{@html para}</p>{/each}
		</div>
	</div>

	<footer class="foot">
		<ColourBar entries={key} {present} {eta} />
		<Slug />
	</footer>
</section>

<style>
	.s5 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text fig' 'text cap' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.grids { grid-area: fig; }
	.caption { grid-area: cap; }
	.prose { grid-area: prose; display: block; }
	.foot { grid-area: foot; }
	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text .claim { max-width: 32ch; }
	.pair { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: var(--sp-5); }
	.g :global(svg), .pad :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.padfig { margin: 0 0 var(--sp-3); }
	.padfig figcaption { margin: 0 0 var(--sp-2); }
	.padfig h3 { margin: 0 0 2px; }
	.padfig .cap { font-size: var(--fs-small); line-height: 1.4; margin: 0; }
	.pad { width: 220px; cursor: crosshair; touch-action: none; }
	.pad:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	.read :global(p) { margin: 0 0 var(--sp-2); }
	.prose .section { columns: 2; column-gap: var(--sp-6); }
	.multiples { display: none; }
	@media screen and (max-width: 980px) {
		.s5 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'fig' 'cap' 'prose' 'foot'; }
		.pair { grid-template-columns: minmax(0, 1fr); }
		.g :global(.fig-label) { font-size: 17px; }
		.prose .section { columns: 1; }
	}
	@media print {
		.s5 { grid-template-columns: 1fr; grid-template-areas: 'head' 'text' 'fig' 'cap' 'prose' 'foot'; }
		.presets, .padfig, .grids { display: none; }
		.multiples { display: block; grid-area: fig; }
		.multiples .mu { break-inside: avoid; }
		.multiples .pair { grid-template-columns: repeat(2, minmax(0, 1fr)); }
		.multiples .label { margin: var(--sp-3) 0 2px; }
	}
</style>
