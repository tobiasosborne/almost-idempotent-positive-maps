<script lang="ts">
	/**
	 * Proof sheet 3: "Why the product turns Jordan". State: two unit Bloch vectors a, b (upper
	 * half-sphere, moved on a disc) and whether the transpose is applied. Everything printed is
	 * computed from them by site/core/section3.ts (and so by site/engine).
	 * Linkable: #s3.a=0.2,0.3&s3.b=0.45,0.1&s3.T=1
	 */
	import {
		DISC, PRESET_COMMUTING, PRESET_GENERAL, PRESET_REAL, PRESET_XY, discAt, discFigure, discPoint, jordanModel, matrixFigure
	} from '../../../../core/section3.ts';
	import type { DiscPt, Section3State } from '../../../../core/section3.ts';
	import { keyFor, toSvg } from '../../../../core/index.ts';
	import { onMount } from 'svelte';
	import { discWords, keyEntries, label, matrixWords, readoutLine, sentence, text } from '../s3.ts';
	import { label as sheetLabel } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let a: DiscPt = $state(PRESET_GENERAL.a);
	let b: DiscPt = $state(PRESET_GENERAL.b);
	let T = $state(false);

	const st: Section3State = $derived({ a, b, transpose: T });
	const model = $derived(jordanModel(st));
	const mat = $derived(matrixFigure(st, 1, matrixWords, model));
	const disc = $derived(discFigure(st, discWords));
	const present = $derived(keyFor([mat, disc]));
	const key = keyEntries();
	const presets = [
		{ name: label('presetGeneral'), ...PRESET_GENERAL },
		{ name: label('presetXY'), ...PRESET_XY },
		{ name: label('presetReal'), ...PRESET_REAL },
		{ name: label('presetCommuting'), ...PRESET_COMMUTING }
	];
	const same = (p: DiscPt, q: DiscPt) => Math.abs(p[0] - q[0]) < 1e-9 && Math.abs(p[1] - q[1]) < 1e-9;

	// print: named states as small multiples
	const multiples = $derived([
		{ name: label('printGeneral'), list: matrixFigure({ ...PRESET_GENERAL, transpose: false }, 1, matrixWords) },
		{ name: label('printTransposed'), list: matrixFigure({ ...PRESET_GENERAL, transpose: true }, 1, matrixWords) },
		{ name: label('printXY'), list: matrixFigure({ ...PRESET_XY, transpose: false }, 1, matrixWords) },
		{ name: label('printCommuting'), list: matrixFigure({ ...PRESET_COMMUTING, transpose: false }, 1, matrixWords) }
	]);

	// dragging a or b on the disc: the nearer one is taken
	let discEl: HTMLDivElement | undefined = $state();
	let dragging: 'a' | 'b' | null = null;
	const r3 = (x: number) => Math.round(x * 1000) / 1000;
	const put = (which: 'a' | 'b', p: DiscPt) => { const q: DiscPt = [r3(p[0]), r3(p[1])]; if (which === 'a') a = q; else b = q; };
	function sheetXY(e: PointerEvent): [number, number] | null {
		const svg = discEl?.querySelector('svg');
		if (!svg) return null;
		const r = svg.getBoundingClientRect();
		return [((e.clientX - r.left) * DISC.width) / r.width, ((e.clientY - r.top) * DISC.height) / r.height];
	}
	function down(e: PointerEvent) {
		const p = sheetXY(e);
		if (!p) return;
		const A = discAt(a), B = discAt(b);
		dragging = Math.hypot(p[0] - B[0], p[1] - B[1]) <= Math.hypot(p[0] - A[0], p[1] - A[1]) ? 'b' : 'a';
		discEl?.setPointerCapture(e.pointerId);
		put(dragging, discPoint(p[0], p[1]));
	}
	function move(e: PointerEvent) {
		if (!dragging) return;
		const p = sheetXY(e);
		if (p) put(dragging, discPoint(p[0], p[1]));
	}
	function key_(e: KeyboardEvent) {
		const s = 0.05;
		const d: Record<string, [number, number]> = { ArrowLeft: [-s, 0], ArrowRight: [s, 0], ArrowUp: [0, s], ArrowDown: [0, -s] };
		if (!(e.key in d)) return;
		e.preventDefault();
		const which = e.shiftKey ? 'a' : 'b';
		const p = which === 'a' ? a : b;
		const q: DiscPt = [p[0] + d[e.key][0], p[1] + d[e.key][1]];
		const r = Math.hypot(q[0], q[1]);
		put(which, r > 1 ? [q[0] / r, q[1] / r] : q);
	}

	// the state in the URL hash, under this sheet's own keys
	const parse = (s: string | null): DiscPt | null => {
		const v = (s ?? '').split(',').map(Number);
		if (v.length !== 2 || !v.every(Number.isFinite)) return null;
		const r = Math.hypot(v[0], v[1]);
		return r > 1 ? [v[0] / r, v[1] / r] : [v[0], v[1]];
	};
	let ready = false;
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const pa = parse(h.get('s3.a')), pb = parse(h.get('s3.b'));
		if (pa) a = pa;
		if (pb) b = pb;
		if (h.get('s3.T') === '1') T = true;
		ready = true;
	});
	$effect(() => {
		const s = `${a.join(',')}|${b.join(',')}|${T}`;
		if (!ready || !s) return;
		const h = new URLSearchParams(location.hash.slice(1));
		h.set('s3.a', a.join(','));
		h.set('s3.b', b.join(','));
		if (T) h.set('s3.T', '1');
		else h.delete('s3.T');
		history.replaceState(history.state, '', '#' + h.toString().replace(/%2C/g, ','));
	});
</script>

<section class="sheet s3" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={model.defect} />
	<header class="head">
		<SheetHead name={sheetLabel('sheetName')} of={sheetLabel('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(st, model)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
		<figure class="discfig">
			<figcaption>
				<h3 class="label">{label('discTitle')}</h3>
				<p class="cap">{label('discHint')}</p>
			</figcaption>
			<div
				class="disc"
				bind:this={discEl}
				tabindex="0"
				role="application"
				aria-roledescription="two movable points"
				aria-label={`${label('discName')}: ${disc.alt}`}
				onpointerdown={down}
				onpointermove={move}
				onpointerup={() => (dragging = null)}
				onpointercancel={() => (dragging = null)}
				onkeydown={key_}
			>
				{@html toSvg(disc)}
			</div>
		</figure>
		<div class="presets" role="group" aria-label={label('presets')}>
			{#each presets as pr (pr.name)}
				<button type="button" aria-pressed={same(pr.a, a) && same(pr.b, b)} onclick={() => { a = pr.a; b = pr.b; }}>{pr.name}</button>
			{/each}
		</div>
		<button type="button" class="toggle" aria-pressed={T} onclick={() => (T = !T)}>
			<span class="box" aria-hidden="true"><svg viewBox="0 0 30 18"><rect x="1" y="1" width="28" height="16" rx="8" /><circle cx={T ? 21 : 9} cy="9" r="5" /></svg></span>
			<span><b>{label('transposeToggle')}</b><br /><small>{label('transposeNote')}</small></span>
		</button>
		<p class="read" aria-live="polite">{@html sentence(st, model, PRESET_XY)}</p>
	</div>

	<figure class="fig matfig">
		<figcaption><h3 class="label">{label('figTitle')}</h3></figcaption>
		<div class="mat">{@html toSvg(mat)}</div>
		<div class="caption">
			{#each text.caption as para}<p>{@html para}</p>{/each}
		</div>
	</figure>

	<div class="multiples" aria-hidden="true">
		{#each multiples as mu (mu.name)}
			<div class="mu"><p class="label">{mu.name}</p>{@html toSvg(mu.list, { decorative: true })}</div>
		{/each}
	</div>

	<div class="prose">
		<div class="section">
			{#each text.body as para}<p>{@html para}</p>{/each}
		</div>
	</div>

	<footer class="foot">
		<ColourBar entries={key} {present} eta={model.defect} />
		<Slug />
	</footer>
</section>

<style>
	.s3 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text fig' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.matfig { grid-area: fig; margin: 0; }
	.prose { grid-area: prose; display: block; }
	.foot { grid-area: foot; }
	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text .claim { max-width: 32ch; }
	.matfig figcaption { margin: var(--sp-5) 0 var(--sp-2); }
	.mat { max-width: 680px; }
	.mat :global(svg), .disc :global(svg), .mu :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.caption { max-width: 680px; font-size: var(--fs-small); line-height: 1.45; }
	.caption :global(p) { margin: var(--sp-3) 0 0; }
	.discfig { margin: 0 0 var(--sp-3); }
	.discfig figcaption { margin: 0 0 var(--sp-2); }
	.discfig h3 { margin: 0 0 2px; }
	.discfig .cap { font-size: var(--fs-small); line-height: 1.4; margin: 0; }
	.disc { width: 240px; cursor: grab; touch-action: none; }
	.disc:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	.toggle {
		display: flex; gap: var(--sp-3); align-items: flex-start; text-align: left; border: 0; background: none;
		padding: 0; margin: 0 0 var(--sp-4); font: inherit; font-size: var(--fs-small); line-height: 1.4; color: inherit; cursor: pointer;
	}
	.toggle b { font-weight: 600; }
	.toggle small { font-size: 13px; color: var(--muted-text); }
	.toggle .box { flex: none; width: 36px; margin-top: 1px; }
	.toggle svg { display: block; width: 100%; }
	.toggle rect { fill: none; stroke: var(--ink); stroke-width: 1.2; }
	.toggle circle { fill: var(--ink); }
	.toggle[aria-pressed='true'] rect { fill: var(--ink); }
	.toggle[aria-pressed='true'] circle { fill: var(--paper); }
	.toggle:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	.read { margin: 0; }
	.prose .section { columns: 2; column-gap: var(--sp-6); }
	.multiples { display: none; }
	@media screen and (max-width: 980px) {
		.s3 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'fig' 'prose' 'foot'; }
		.mat :global(.fig-small) { font-size: 20px; }
		.prose .section { columns: 1; }
	}
	@media print {
		.s3 { grid-template-columns: 1fr; grid-template-areas: 'head' 'text' 'multi' 'fig' 'prose' 'foot'; }
		.presets, .toggle, .discfig, .read, .mat, .matfig figcaption { display: none; }
		.multiples { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: var(--sp-3); grid-area: multi; }
		.multiples .label { margin: 0 0 2px; }
		.matfig { grid-area: fig; }
	}
</style>
