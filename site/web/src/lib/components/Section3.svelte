<script lang="ts">
	/**
	 * Proof sheet 3: "Why the product turns Jordan". State: two hermitian 2×2 matrices a and b (four
	 * real coefficients each, in the basis 1, X, Y, Z) and whether the transpose is applied. Everything
	 * printed is computed from them by site/core/section3.ts (and so by site/engine).
	 * Linkable: #s3.a=0.5,0.7,0.1,0.4&s3.b=0.4,0.2,0.6,0.5&s3.T=1
	 */
	import { COL, SQUARE_SHIFT, PRESET_COMMUTING, PRESET_GENERAL, PRESET_XY, columns, inputValue, setCoeff } from '../../../../core/section3.ts';
	import type { Coeffs } from '../../../../core/section3.ts';
	import { keyFor, toSvg } from '../../../../core/index.ts';
	import { onMount } from 'svelte';
	import { columnWords, keyEntries, label, models, readoutLine, sentences, text } from '../s3.ts';
	import { label as sheetLabel } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let a: Coeffs = $state(PRESET_GENERAL.a);
	let b: Coeffs = $state(PRESET_GENERAL.b);
	let T = $state(false);

	const st = $derived({ a, b, transpose: T });
	const cols = $derived(columns(st, 1, columnWords));
	const shown = $derived(models(st).shown);
	const present = $derived(keyFor(cols));
	const key = keyEntries();
	const presets = [
		{ name: label('presetGeneral'), ...PRESET_GENERAL },
		{ name: label('presetXY'), ...PRESET_XY },
		{ name: label('presetCommuting', { c: String(SQUARE_SHIFT) }), ...PRESET_COMMUTING }
	];
	const same = (x: Coeffs, y: Coeffs) => x.every((v, k) => Math.abs(v - y[k]) < 1e-12);
	const NAMES = ['1', 'X', 'Y', 'Z'];

	// print: three named states as small multiples
	const multiples = [
		{ name: label('printOff'), cols: columns({ ...PRESET_GENERAL, transpose: false }, 1, columnWords) },
		{ name: label('printOn'), cols: columns({ ...PRESET_GENERAL, transpose: true }, 1, columnWords) },
		{ name: label('printXY'), cols: columns({ ...PRESET_XY, transpose: false }, 1, columnWords) }
	];

	const round = (v: number) => Math.round(v * 100) / 100;
	function set(m: 'a' | 'b', k: number, v: number) {
		if (m === 'a') a = setCoeff(a, k, round(v));
		else b = setCoeff(b, k, round(v));
	}

	// dragging a cyan bar
	let dragging: { m: 'a' | 'b'; k: number } | null = null;
	function fromPointer(e: PointerEvent, m: 'a' | 'b', k: number) {
		const el = (e.currentTarget as HTMLElement).parentElement?.querySelector('svg');
		if (!el) return;
		const r = el.getBoundingClientRect();
		set(m, k, inputValue(((e.clientX - r.left) * COL.width) / r.width));
	}
	function down(e: PointerEvent, m: 'a' | 'b', k: number) {
		dragging = { m, k };
		(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
		fromPointer(e, m, k);
	}
	function keydown(e: KeyboardEvent, m: 'a' | 'b', k: number) {
		const s = e.shiftKey ? 0.01 : 0.05;
		const cur = (m === 'a' ? a : b)[k];
		const d: Record<string, number> = { ArrowLeft: -s, ArrowDown: -s, ArrowRight: s, ArrowUp: s };
		if (e.key in d) set(m, k, cur + d[e.key]);
		else if (e.key === 'Home') set(m, k, 0);
		else return;
		e.preventDefault();
	}

	// the state in the URL hash, under this sheet's own keys
	const parse = (s: string | null): Coeffs | null => {
		const v = (s ?? '').split(',').map(Number);
		return v.length === 4 && v.every(Number.isFinite) ? (v as Coeffs) : null;
	};
	let ready = false;
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const pa = parse(h.get('s3.a')), pb = parse(h.get('s3.b'));
		const clamp = (c: Coeffs) => [1, 2, 3].reduce((acc, k) => setCoeff(acc, k, c[k]), setCoeff([0, 0, 0, 0], 0, c[0]));
		if (pa) a = clamp(pa);
		if (pb) b = clamp(pb);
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
	<RegMarks eta={shown.defect} />
	<header class="head">
		<SheetHead name={sheetLabel('sheetName')} of={sheetLabel('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(st)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
		<div class="presets" role="group" aria-label={label('presets')}>
			{#each presets as pr (pr.name)}
				<button type="button" aria-pressed={same(pr.a, a) && same(pr.b, b)} onclick={() => { a = pr.a; b = pr.b; }}>{pr.name}</button>
			{/each}
		</div>
		<button type="button" class="toggle" aria-pressed={T} onclick={() => (T = !T)}>
			<span class="box" aria-hidden="true"><svg viewBox="0 0 30 18"><rect x="1" y="1" width="28" height="16" rx="8" /><circle cx={T ? 21 : 9} cy="9" r="5" /></svg></span>
			<span><b>{label('transposeToggle')}</b><br /><small>{label('transposeNote')}</small></span>
		</button>
		<div class="read" aria-live="polite">
			{#each sentences(st, PRESET_XY) as s}<p>{@html s}</p>{/each}
		</div>
	</div>

	<figure class="fig cols-fig">
		<figcaption>
			<h3 class="label">{label('figTitle')}</h3>
			<p class="cap">{label('figHint')}</p>
		</figcaption>
		<div class="cols">
			{#each cols as list, k (k)}
				<div class="col">
					{@html toSvg(list)}
					{#each ['a', 'b'] as const as m (m)}
						{@const row = m === 'a' ? COL.rowA : COL.rowB}
						{@const v = (m === 'a' ? a : b)[k]}
						<div
							class="hit"
							style="top:{((row - 13) / COL.height) * 100}%;height:{(26 / COL.height) * 100}%"
							role="slider"
							tabindex="0"
							aria-label={label('sliderName', { name: NAMES[k], m })}
							aria-valuemin={-1}
							aria-valuemax={1}
							aria-valuenow={v}
							aria-valuetext={v.toFixed(2)}
							onpointerdown={(e) => down(e, m, k)}
							onpointermove={(e) => dragging && dragging.m === m && dragging.k === k && fromPointer(e, m, k)}
							onpointerup={() => (dragging = null)}
							onpointercancel={() => (dragging = null)}
							onkeydown={(e) => keydown(e, m, k)}
						></div>
					{/each}
				</div>
			{/each}
		</div>
	</figure>

	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="multiples" aria-hidden="true">
		{#each multiples as mu (mu.name)}
			<p class="label">{mu.name}</p>
			<div class="cols">{#each mu.cols as list, k (k)}<div class="col">{@html toSvg(list, { decorative: true })}</div>{/each}</div>
		{/each}
	</div>

	<div class="prose">
		<div class="section">
			{#each text.body as para}<p>{@html para}</p>{/each}
		</div>
	</div>

	<footer class="foot">
		<ColourBar entries={key} {present} eta={shown.defect} />
		<Slug />
	</footer>
</section>

<style>
	.s3 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text fig' 'text cap' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.cols-fig { grid-area: fig; }
	.caption { grid-area: cap; }
	.prose { grid-area: prose; }
	.foot { grid-area: foot; }
	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text .claim { max-width: 32ch; }
	.cols { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: var(--sp-4) var(--sp-6); }
	.col { position: relative; }
	.col :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.hit { position: absolute; left: 0; right: 0; cursor: ew-resize; touch-action: none; }
	.hit:focus-visible { outline: 1px dashed var(--ink); outline-offset: 2px; }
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
	.prose { display: block; }
	.prose .section { columns: 2; column-gap: var(--sp-6); max-width: none; }
	.multiples { display: none; }
	.read :global(p) { margin: 0 0 var(--sp-2); }
	.read :global(.n) { white-space: normal; }
	@media screen and (max-width: 980px) {
		.s3 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'fig' 'cap' 'prose' 'foot'; }
		.cols { grid-template-columns: minmax(0, 1fr); }
		.col :global(.fig-label) { font-size: 15px; }
		.prose .section { columns: 1; }
	}
	@media print {
		.s3 { grid-template-columns: 1fr; grid-template-areas: 'head' 'text' 'fig' 'cap' 'prose' 'foot'; }
		.presets, .toggle, .cols-fig { display: none; }
		.read :global(p:nth-child(n + 2)) { display: none; }
		.multiples .cols { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: var(--sp-2) var(--sp-4); }
		.multiples { display: block; grid-area: fig; }
		.multiples .label { margin: var(--sp-3) 0 2px; }
		.multiples .cols { break-inside: avoid; }
	}
</style>
