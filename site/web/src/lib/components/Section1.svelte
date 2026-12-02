<script lang="ts">
	/**
	 * Proof sheet 1: the front matter and section 1, "Doing it twice". State: δ and the dragged
	 * point. Everything printed is computed from them by site/core (and so by site/engine).
	 */
	import {
		BALL_BOX, DEFAULT_POINT, WORKED_DELTA, ballFigure, chooseStretch, fmt, keyFor, magnifiedFigure, press,
		sixStates, stripFigure, toSvg
	} from '../../../../core/index.ts';
	import type { BlochPt } from '../../../../core/index.ts';
	import { onMount } from 'svelte';
	import { figureWords, keyEntries, label, readoutLine, sentences, steps, text } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Strip from './Strip.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let delta = $state(WORKED_DELTA);
	let point: BlochPt = $state(DEFAULT_POINT);

	const p = $derived(press(delta));
	const K = $derived(chooseStretch(delta));
	const st = $derived({ delta, point, stretch: K });
	const ball = $derived(ballFigure(st, 1, figureWords.ball));
	const mag = $derived(magnifiedFigure(st, 1, figureWords.mag));
	const strip = $derived(stripFigure(delta));
	const six = sixStates();
	const present = $derived(keyFor([ball, mag, strip, ...six.map((s) => s.list)]));
	const key = keyEntries();
	const presets = [
		{ name: label('presetWorkedName'), delta: WORKED_DELTA },
		{ name: label('presetPName'), delta: 0 },
		{ name: label('presetIdentityName'), delta: 1 }
	];
	const magTitle = $derived(K > 1 ? label('magTitle', { K: String(K) }) : label('magTitleTrue'));
	const magCaption = $derived(K > 1 ? label('magCaption', { K: String(K), step: steps.across, pitch: steps.height(K) }) : label('magCaptionTrue', { step: steps.across }));

	// dragging and moving the point
	let ballEl: HTMLDivElement | undefined = $state();
	let dragging = false;
	function setPoint(x: number, z: number) {
		const r = Math.hypot(x, z);
		if (r > 1) { x /= r; z /= r; }
		point = [Math.round(x * 1000) / 1000, Math.round(z * 1000) / 1000];
	}
	function fromPointer(e: PointerEvent) {
		const svg = ballEl?.querySelector('svg');
		if (!svg) return;
		const r = svg.getBoundingClientRect();
		const sx = ((e.clientX - r.left) * BALL_BOX.width) / r.width, sy = ((e.clientY - r.top) * BALL_BOX.height) / r.height;
		setPoint((sx - BALL_BOX.cx) / BALL_BOX.R, (BALL_BOX.cy - sy) / BALL_BOX.R);
	}
	// a state can be linked: #delta=0.94&point=0.3,0.5
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const d = Number(h.get('delta'));
		if (h.has('delta') && d >= 0 && d <= 1) delta = d;
		const pt = (h.get('point') ?? '').split(',').map(Number);
		if (pt.length === 2 && pt.every(Number.isFinite)) setPoint(pt[0], pt[1]);
	});
	function pointKey(e: KeyboardEvent) {
		const s = e.shiftKey ? 0.01 : 0.05;
		const d: Record<string, [number, number]> = { ArrowLeft: [-s, 0], ArrowRight: [s, 0], ArrowUp: [0, s], ArrowDown: [0, -s] };
		if (!(e.key in d)) return;
		e.preventDefault();
		setPoint(point[0] + d[e.key][0], point[1] + d[e.key][1]);
	}
</script>

<section class="sheet s1" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={p.eta} />
	<header class="head">
		<SheetHead name={label('sheetName')} of={label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(p)} />
	</header>

	<div class="text">
		<h1 class="title">{text.title}</h1>
		{#each text.subtitle as para}<p class="claim">{@html para}</p>{/each}
		<div class="control">
			<Strip {delta} set={(d) => (delta = d)} label={label('stripLabel')} keyText={label('stripKey')} {presets} />
		</div>
		<div class="read" aria-live="polite">
			{#each sentences(p, point) as s}<p>{@html s}</p>{/each}
		</div>
	</div>

	<figure class="fig true">
		<figcaption>
			<h3 class="label">{label('trueTitle')}</h3>
			<p class="cap">{label(K > 1 ? 'trueCaption' : 'trueCaptionNoWindow', { step: steps.across })}</p>
		</figcaption>
		<div
			class="drag"
			bind:this={ballEl}
			tabindex="0"
			role="slider"
			aria-roledescription="movable point"
			aria-label={label('pointName')}
			aria-valuenow={point[0]}
			aria-valuetext={`x ${fmt(point[0], 2)}, z ${fmt(point[1], 2)}`}
			onpointerdown={(e) => { dragging = true; ballEl?.setPointerCapture(e.pointerId); fromPointer(e); }}
			onpointermove={(e) => dragging && fromPointer(e)}
			onpointerup={() => (dragging = false)}
			onpointercancel={() => (dragging = false)}
			onkeydown={pointKey}
		>
			{@html toSvg(ball)}
		</div>
	</figure>

	<figure class="fig mag">
		<figcaption>
			<h3 class="label">{magTitle}</h3>
			<p class="cap">{magCaption}</p>
		</figcaption>
		{@html toSvg(mag)}
	</figure>

	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="six" role="group" aria-label={label('sixCaption', { K: String(steps.sixK), step: steps.across, pitch: steps.height(steps.sixK) })}>
		<p class="sixcap">{label('sixCaption', { K: String(steps.sixK), step: steps.across, pitch: steps.height(steps.sixK) })}</p>
		{#each six as s (s.delta)}
			{@const q = press(s.delta)}
			<button type="button" class="st" aria-label={`δ ${fmt(s.delta, 3)}, η ${fmt(q.eta, 4)}`} aria-pressed={Math.abs(s.delta - delta) < 1e-12} onclick={() => (delta = s.delta)}>
				{@html toSvg(s.list, { decorative: true })}
				<span class="n6">δ {fmt(s.delta, 3)}<br />{#if q.inside}<i></i>{/if}η {fmt(q.eta, 4)}</span>
			</button>
		{/each}
	</div>

	<div class="prose">
		<div class="front">
			{#each text.opening as para}<p>{@html para}</p>{/each}
			{#each text.credit as para}<p class="small">{@html para}</p>{/each}
		</div>
		<div class="section">
			<h2 class="label">1 · {text.heading}</h2>
			{#each text.lead as para}<p class="lead">{@html para}</p>{/each}
			{#each text.body as para}<p>{@html para}</p>{/each}
		</div>
	</div>

	<footer class="foot">
		<ColourBar entries={key.entries} {present} eta={p.eta} />
		<Slug />
	</footer>
</section>
