<script lang="ts">
	/**
	 * Proof sheet 1: the front matter and section 1, "Doing it twice". State: δ (or a preset map
	 * given by its Bloch matrix), the point, the view of the 3D ball. Everything printed is computed
	 * from them by site/core (and so by site/engine).
	 */
	import {
		DEFAULT_POINT, DEFAULT_VIEW, SCREENS, WORKED_DELTA, ball3d, ballFigure,
		chooseStretch, keyFor, modelOf, REG_SCALE, stripFigure
	} from '../../../../core/index.ts';
	import type { BlochPt3, Section1State, View } from '../../../../core/index.ts';
	import { SYMMETRISATION_T, TRANSPOSE_T } from '../../../../engine/index.ts';
	import { onMount } from 'svelte';
	import { writeHash } from '../hash.ts';
	import { figureWords, keyEntries, label, pointLine, readoutLine, sentences, steps, text } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Strip from './Strip.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';
	import Ball3D from './Ball3D.svelte';

	let { n, N }: { n: number; N: number } = $props();

	/**
	 * The title printed twice, as on the print cover and in the film: the pink impression off to the
	 * right by the live η of this sheet's figure × the registration scale, exactly as the corner
	 * crosses are (in register, so invisible, at δ = 0 and 1). false: the title is printed once.
	 */
	const TITLE_TWICE = true;

	type Preset = 'symmetrisation' | 'transpose' | null;
	const PRESET_T = { symmetrisation: SYMMETRISATION_T, transpose: TRANSPOSE_T };

	let delta = $state(WORKED_DELTA);
	let preset: Preset = $state(null);
	let point: BlochPt3 = $state(DEFAULT_POINT);
	let view: View = $state(DEFAULT_VIEW);

	const st: Section1State = $derived(preset ? { delta: NaN, point, T: PRESET_T[preset], axis: 1 } : { delta, point });
	const p = $derived(modelOf(st));
	const K = $derived(preset ? 1 : chooseStretch(delta));
	// the flat drawing of the ball from the side: only the fallback where WebGL is missing, and in print
	const side = $derived(ballFigure({ ...st, stretch: K }, 1, figureWords.ball));
	const strip = $derived(stripFigure(preset ? null : delta));
	const words3d = {
		point: label('figPoint'), pDisc: label('figPDisc'), pAll: label('figPAll'), pOther: label('figPOther'),
		axes: ['x', 'y', 'z'] as [string, string, string]
	};
	// on a phone the figure meets the page gutter: its labels are kept inside the box
	let fit = $state(false);
	const scene = $derived(ball3d(p, point, view, SCREENS.rows, 1, words3d, fit));
	// the key: inks printed by the overlay and the strip, plus those of the 3D solids
	const present = $derived.by(() => {
		const k = keyFor([scene.overlay, strip]);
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
	let ball3dReady = $state(false);
	const sideCaption = $derived(label('ballCaptionSide', { step: steps.across, axis: axisName }));
	const ballCaption = label('ballCaptionRows', { step: steps.across });

	// a state can be linked: #delta=0.94&point=0.3,0.2,0.5&view=-0.6,0.38, or #map=transpose
	let ready = $state(false);
	onMount(() => {
		const mq = matchMedia('screen and (max-width: 980px)');
		const setFit = () => (fit = mq.matches);
		setFit();
		mq.addEventListener('change', setFit);
		return () => mq.removeEventListener('change', setFit);
	});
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
		ready = true;
	});
	// every control writes its keys back: the strip and the presets (delta, map), the ball (view, point)
	$effect(() => {
		const keys = {
			delta: preset ? null : String(delta),
			map: preset,
			// the point and the view only once moved, so a plain visit keeps a short address
			point: point.every((c, i) => c === DEFAULT_POINT[i]) ? null : point.join(','),
			view: view.azimuth === DEFAULT_VIEW.azimuth && view.elevation === DEFAULT_VIEW.elevation ? null : `${view.azimuth.toFixed(3)},${view.elevation.toFixed(3)}`
		};
		if (ready) writeHash(keys);
	});
</script>

<section class="sheet s1" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={p.eta} />
	<header class="head">
		<SheetHead name={label('sheetName')} of={label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(p)} />
	</header>

	<div class="text">
		<h1 class="title" class:twice={TITLE_TWICE} style:--off="{p.eta * REG_SCALE}px">{text.title}{#if TITLE_TWICE}<span class="imp2" aria-hidden="true">{text.title}</span>{/if}</h1>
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
		<p class="pointline" aria-live="polite">{@html pointLine(p, point)}</p>
	</figure>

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
