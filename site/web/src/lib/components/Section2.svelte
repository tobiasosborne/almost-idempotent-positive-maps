<script lang="ts">
	/**
	 * Proof sheet 2: "The exact projection nearby". State: a preset (eigenvectors) and the three
	 * eigenvalues of Φ's Bloch matrix, dragged on the first row of the snap. Everything printed is
	 * computed from them by site/core (and so by site/engine). Hash keys: s2.map, s2.l.
	 */
	import { toSvg, keyFor } from '../../../../core/index.ts';
	import { fmt } from '../../../../core/geometry.ts';
	import { presetState } from '../../../../core/exact.ts';
	import type { ExactState } from '../../../../core/exact.ts';
	import {
		SNAP, linValue, linX, smallMapFigure, snapDecadesFigure, snapLineFigure, snapRowY
	} from '../../../../core/section2.ts';
	import { onMount } from 'svelte';
	import { writeHash } from '../hash.ts';
	import { figureWords, keyEntries, label, model, presets, readoutLine, sentences, text } from '../s2.ts';
	import { label as label1 } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let st: ExactState = $state(presetState('worked'));
	const m = $derived(model(st));
	const snap = $derived(snapLineFigure(st, 1, figureWords.snap));
	const snapDec = $derived(snapDecadesFigure(st, 1, figureWords.snap));
	// the presets row; the one whose eigenvectors are in use follows the dragged eigenvalues
	const smalls = $derived(presets.map((p) => {
		const s = p.key === st.preset ? st : presetState(p.key);
		return { ...p, list: smallMapFigure(s), m: model(s) };
	}));
	// yellow is printed in HTML (the readout and the presets' η tags), not in the display lists
	const present = $derived.by(() => {
		const k = keyFor([snap, snapDec, ...smalls.map((s) => s.list)]);
		if (m.inside || smalls.some((s) => s.m.inside)) k.add('yellow');
		return k;
	});
	const key = keyEntries();

	const isPreset = (k: string) => {
		const d = presetState(k);
		return st.preset === k && d.lambdas.every((l, i) => Math.abs(l - st.lambdas[i]) < 1e-12);
	};

	function setLambda(i: number, v: number) {
		const l = [...st.lambdas] as [number, number, number];
		l[i] = Math.min(1, Math.max(0, Math.round(v * 1000) / 1000));
		st = { preset: st.preset, lambdas: l };
	}

	// the drag handles sit over the rings of the first row
	let snapEl: HTMLDivElement | undefined = $state();
	let dragging = -1;
	function fromPointer(e: PointerEvent) {
		const svg = snapEl?.querySelector('svg');
		if (!svg || dragging < 0) return;
		const r = svg.getBoundingClientRect();
		setLambda(dragging, linValue(((e.clientX - r.left) * SNAP.line.width) / r.width));
	}
	function handleKey(i: number, e: KeyboardEvent) {
		const s = e.shiftKey ? 0.001 : 0.01;
		const steps: Record<string, number> = { ArrowLeft: -s, ArrowDown: -s, ArrowRight: s, ArrowUp: s, PageDown: -0.05, PageUp: 0.05 };
		if (e.key in steps) setLambda(i, st.lambdas[i] + steps[e.key]);
		else if (e.key === 'Home') setLambda(i, 0);
		else if (e.key === 'End') setLambda(i, 1);
		else return;
		e.preventDefault();
	}

	// a state can be linked: #s2.map=oblique&s2.l=0.94,0.97,0.02
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const k = h.get('s2.map');
		if (k && presets.some((p) => p.key === k)) st = presetState(k);
		const l = (h.get('s2.l') ?? '').split(',').map(Number);
		if (l.length === 3 && l.every((x) => Number.isFinite(x) && x >= 0 && x <= 1)) st = { preset: st.preset, lambdas: l as [number, number, number] };
	});
	let mounted = false;
	onMount(() => (mounted = true));
	$effect(() => {
		const s = `s2.map=${st.preset}&s2.l=${st.lambdas.join(',')}`;
		if (!mounted) return;
		writeHash({ 's2.map': st.preset, 's2.l': st.lambdas.join(',') });
	});
</script>

<section class="sheet s2" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={m.eta} />
	<header class="head">
		<SheetHead name={label1('sheetName')} of={label1('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(m)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
		<div class="read" aria-live="polite">
			{#each sentences(m) as s}<p>{@html s}</p>{/each}
		</div>
	</div>

	<figure class="fig snapfig">
		<figcaption>
			<h3 class="label">{label('snapTitle')}</h3>
			<p class="cap">{label('dragHint')}</p>
		</figcaption>
		<div class="snaprow">
		<div class="snapwrap" bind:this={snapEl}>
			{@html toSvg(snap)}
			{#each st.lambdas as l, i (i)}
				<div
					class="handle"
					role="slider"
					tabindex="0"
					aria-label={label('eigenName', { i: String(i + 1) })}
					aria-valuemin={0}
					aria-valuemax={1}
					aria-valuenow={l}
					aria-valuetext={fmt(l, 3)}
					style="left:{(linX(l) / SNAP.line.width) * 100}%;top:{(snapRowY(0) / snap.height) * 100}%"
					onpointerdown={(e) => { dragging = i; (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId); }}
					onpointermove={fromPointer}
					onpointerup={() => (dragging = -1)}
					onpointercancel={() => (dragging = -1)}
					onkeydown={(e) => handleKey(i, e)}
				></div>
			{/each}
		</div>
		<div class="snapdec">{@html toSvg(snapDec)}</div>
		</div>
	</figure>

	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="gallery" role="group" aria-label={label('galleryCaption')}>
		<p class="galcap">{label('galleryCaption')}</p>
		{#each smalls as s (s.key)}
			<button type="button" class="st" aria-label={s.name} aria-pressed={isPreset(s.key)} onclick={() => (st = presetState(s.key))}>
				{@html toSvg(s.list, { decorative: true })}
				<span class="nm">{s.name}</span>
				<span class="n6">{#if s.m.inside}<i></i>{/if}η {fmt(s.m.eta, 4)}</span>
			</button>
		{/each}
	</div>

	<div class="s2body">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<ColourBar entries={key} {present} eta={m.eta} />
		<Slug />
	</footer>
</section>

<style>
	.s2 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text cap' 'snap snap' 'gal gal' 'body body' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.snapfig { grid-area: snap; margin-top: var(--sp-4); }
	.caption { grid-area: cap; font-size: var(--fs-small); line-height: 1.45; max-width: 62ch; align-self: end; }
	.caption p { margin: var(--sp-3) 0 0; }
	.gallery { grid-area: gal; }
	.s2body { grid-area: body; columns: 2; column-gap: var(--sp-6); margin-top: var(--sp-5); margin-left: calc(340px + var(--sp-6)); }
	.s2body p { margin: 0 0 var(--sp-3); break-inside: avoid-column; }
	.foot { grid-area: foot; }
	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text .claim { max-width: 32ch; }
	.read :global(p) { max-width: 36ch; }
	.snaprow { display: grid; grid-template-columns: 440fr 470fr; column-gap: var(--sp-5); align-items: start; }
	/* the snap at full width: the drawing scales up, its labels are set smaller to stay near 13 px */
	.snapfig :global(svg .fig-label), .snapfig :global(svg .fig-num) { font-size: 9.5px; }
	.snapwrap { position: relative; } /* only the handles grab a touch; the rest of the figure scrolls */
	.handle {
		position: absolute; width: 30px; height: 30px; margin: -15px 0 0 -15px; border-radius: 50%;
		cursor: ew-resize; touch-action: none;
	}
	.handle:focus { outline: 1px dashed var(--ink); outline-offset: 2px; }
	.gallery {
		display: grid; grid-template-columns: repeat(7, minmax(0, 1fr)); gap: var(--sp-3);
		margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3);
	}
	.galcap { grid-column: 1 / -1; font-size: var(--fs-small); margin: 0; max-width: 90ch; }
	.gallery .nm { display: block; font-size: 13px; line-height: 1.3; margin: 2px 0 2px; min-height: 2.6em; }
	.gallery .n6 i { right: 30%; top: 0; height: 1.3em; }
	.gallery .st:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }

	@media screen and (max-width: 980px) {
		.s2 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'snap' 'cap' 'gal' 'body' 'foot'; }
		.gallery { grid-template-columns: repeat(3, minmax(0, 1fr)); }
		.s2body { columns: 1; margin-left: 0; max-width: 62ch; }
		.snaprow { grid-template-columns: minmax(0, 1fr); row-gap: var(--sp-4); }
		.snapfig :global(svg .fig-label) { font-size: 16px; }
		.snapfig :global(svg .fig-num) { font-size: 15px; }
		.handle { width: 32px; height: 32px; margin: -16px 0 0 -16px; }
	}
	/* touch: the handles take a tap of 44 × 44 px (they are invisible; the rings are drawn) */
	@media screen and (pointer: coarse) { .handle { width: 44px; height: 44px; margin: -22px 0 0 -22px; } }
	@media print {
		.s2 { grid-template-columns: 1fr; grid-template-areas: 'head' 'text' 'cap' 'snap' 'gal' 'body' 'foot'; }
		.handle { display: none; }
		.gallery { grid-template-columns: repeat(7, 1fr); }
		.s2body { margin-left: 0; }
		.fig, .gallery, .st { break-inside: avoid; }
	}
</style>
