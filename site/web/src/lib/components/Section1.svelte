<script lang="ts">
	/**
	 * Proof sheet 1: the front matter and section 1, "Doing it twice". State: δ (or a preset map
	 * given by its Bloch matrix), the point, the view of the 3D ball. Everything printed is computed
	 * from them by site/core (and so by site/engine).
	 */
	import {
		DEFAULT_POINT, DEFAULT_VIEW, SCREENS, WORKED_DELTA, ball3d, ballFigure,
		chooseStretch, fmt, keyFor, magnifiedFigure, ROW_STYLE, modelOf, press, sixStates, stripFigure, toSvg
	} from '../../../../core/index.ts';
	import type { BlochPt3, RowStyle, Section1State, View } from '../../../../core/index.ts';
	import { SYMMETRISATION_T, TRANSPOSE_T } from '../../../../engine/index.ts';
	import { onMount } from 'svelte';
	import { figureWords, keyEntries, label, pointLine, readoutLine, sentences, steps, text } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Strip from './Strip.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';
	import Ball3D from './Ball3D.svelte';

	let { n, N }: { n: number; N: number } = $props();

	type Preset = 'symmetrisation' | 'transpose' | null;
	const PRESET_T = { symmetrisation: SYMMETRISATION_T, transpose: TRANSPOSE_T };

	let delta = $state(WORKED_DELTA);
	let preset: Preset = $state(null);
	let point: BlochPt3 = $state(DEFAULT_POINT);
	let view: View = $state(DEFAULT_VIEW);
	let screenKind: keyof typeof SCREENS = $state('rows');

	const st: Section1State = $derived(preset ? { delta: NaN, point, T: PRESET_T[preset], axis: 1 } : { delta, point });
	const p = $derived(modelOf(st));
	const K = $derived(preset ? 1 : chooseStretch(delta));
	let rowStyle: RowStyle = $state(ROW_STYLE);
	const stK = $derived({ ...st, stretch: K, rows: rowStyle });
	const side = $derived(ballFigure(stK, 1, figureWords.ball));
	const mag = $derived(magnifiedFigure(stK, 1, figureWords.mag));
	const strip = $derived(stripFigure(preset ? null : delta));
	const words3d = {
		point: label('figPoint'), pDisc: label('figPDisc'), pAll: label('figPAll'), pOther: label('figPOther'),
		axes: ['x', 'y', 'z'] as [string, string, string]
	};
	const scene = $derived(ball3d(p, point, view, SCREENS[screenKind], 1, words3d));
	const six = $derived(sixStates(1, rowStyle));
	// the key: inks printed by the overlay and the side figures, plus those of the 3D solids
	const present = $derived.by(() => {
		const k = keyFor([scene.overlay, mag, strip, ...six.map((s) => s.list)]);
		for (const s of scene.solids) if (s.use !== 'mask') k.add(s.ink);
		if (scene.solids.some((s) => s.ink === 'pink' && s.use !== 'mask')) k.add('pink-over-cyan');
		return k;
	});
	const key = keyEntries();
	const setDelta = (d: number) => { preset = null; delta = d; };
	const presets = [
		{ name: label('presetWorkedName'), delta: WORKED_DELTA },
		{ name: label('presetPName'), delta: 0 },
		{ name: label('presetIdentityName'), delta: 1 }
	];
	const others: { name: string; id: Exclude<Preset, null> }[] = [
		{ name: label('presetSymName'), id: 'symmetrisation' },
		{ name: label('presetTransposeName'), id: 'transpose' }
	];
	const axisName = $derived(preset ? 'y' : 'z');
	const magTitle = $derived(K > 1 ? label('magTitle', { K: String(K), axis: axisName }) : label('magTitleTrue', { axis: axisName }));
	const magCaption = $derived(K > 1 ? label('magCaption', { K: String(K), step: steps.across, pitch: steps.height(K) }) : label('magCaptionTrue', { step: steps.across }));
	let ball3dReady = $state(false);
	const sideCaption = $derived(label('ballCaptionSide', { step: steps.across, axis: axisName }));
	const CAPTION_KEY = { perforation: 'ballCaptionPerforation', halftone: 'ballCaptionHalftone', lattice: 'ballCaptionLattice', rows: 'ballCaptionRows', flat: 'ballCaptionFlat' } as const;
	const ballCaption = $derived(label(CAPTION_KEY[screenKind], { step: steps.across }));

	// a state can be linked: #delta=0.94&point=0.3,0.2,0.5&map=transpose&view=-0.6,0.38&screen=halftone
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const d = Number(h.get('delta'));
		if (h.has('delta') && d >= 0 && d <= 1) delta = d;
		const m = h.get('map');
		if (m === 'symmetrisation' || m === 'transpose') preset = m;
		const pt = (h.get('point') ?? '').split(',').map(Number);
		if (pt.length === 3 && pt.every(Number.isFinite) && Math.hypot(...pt) <= 1) point = pt as BlochPt3;
		const v = (h.get('view') ?? '').split(',').map(Number);
		if (v.length === 2 && v.every(Number.isFinite)) view = { azimuth: v[0], elevation: v[1] };
		const sc = h.get('screen');
		if (sc && sc in SCREENS) screenKind = sc as keyof typeof SCREENS;
		const rs = h.get('rows');
		if (rs === 'dots' || rs === 'chords' || rs === 'discs' || rs === 'strokes') rowStyle = rs;
	});
</script>

<section class="sheet s1" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={p.eta} />
	<header class="head">
		<SheetHead name={label('sheetName')} of={label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(p)} />
	</header>

	<div class="text">
		<h1 class="title">{text.title}</h1>
		{#each text.plain as para}<p class="claim">{@html para}</p>{/each}
		<div class="control">
			<Strip delta={preset ? null : delta} set={setDelta} label={label('stripLabel')} keyText={label('stripKey')} {presets} />
			<div class="presets others">
				<span>{label('otherMaps')}</span>
				{#each others as o (o.id)}
					<button type="button" aria-pressed={preset === o.id} onclick={() => (preset = o.id)}>{o.name}</button>
				{/each}
			</div>
		</div>
		<div class="read" aria-live="polite">
			{#each sentences(p, preset) as s}<p>{@html s}</p>{/each}
		</div>
	</div>

	<figure class="fig true">
		<figcaption>
			<h3 class="label">{label('ballTitle')}</h3>
			<p class="cap b3d-only" hidden={!ball3dReady}>{ballCaption}</p>
			<p class="cap side-only" hidden={ball3dReady}>{sideCaption}</p>
		</figcaption>
		<Ball3D bind:ready={ball3dReady} {scene} {point} fallback={side} label={label('ballLabel')} setView={(v) => (view = v)} setPoint={(q) => (point = q)} />
	</figure>

	<figure class="fig mag">
		<figcaption>
			<h3 class="label">{magTitle}</h3>
			<p class="cap">{magCaption}</p>
		</figcaption>
		{@html toSvg(mag)}
		<p class="pointline" aria-live="polite">{@html pointLine(p, point)}</p>
	</figure>


	<div class="six" role="group" aria-label={label('sixCaption', { K: String(steps.sixK), step: steps.across, pitch: steps.height(steps.sixK) })}>
		<p class="sixcap">{label('sixCaption', { K: String(steps.sixK), step: steps.across, pitch: steps.height(steps.sixK) })}</p>
		{#each six as s (s.delta)}
			{@const q = press(s.delta)}
			<button type="button" class="st" aria-label={`δ ${fmt(s.delta, 3)}, η ${fmt(q.eta, 4)}`} aria-pressed={!preset && Math.abs(s.delta - delta) < 1e-12} onclick={() => setDelta(s.delta)}>
				{@html toSvg(s.list, { decorative: true })}
				<span class="n6">δ {fmt(s.delta, 3)}<br />{#if q.inside}<i></i>{/if}η {fmt(q.eta, 4)}</span>
			</button>
		{/each}
	</div>

	<div class="prose">
		<h2 class="label">1 · {text.heading}</h2>
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<ColourBar entries={key.entries.filter((e) => e.id !== 'note')} {present} eta={p.eta} />
		{#each text.credit as para}<p class="credit">{@html para}</p>{/each}
		<Slug />
	</footer>
</section>
