<script lang="ts">
	/**
	 * The ball in 3D: three.js draws the solids of site/core/ball3d.ts, the SVG renderer draws the
	 * overlay (contours, rings, labels) on top. Until three.js has loaded, without WebGL, and in
	 * print, the SVG side view (`fallback`) is shown instead.
	 *
	 * Drag the ball to turn it; drag the point's ring to move the point (in the plane of the screen).
	 * Keyboard: arrows turn the ball; Shift + arrows move the point. On a touch screen a swipe down the
	 * ball scrolls the page and a drag across it turns the ball (../drag.ts); the ring carries a
	 * transparent 44 px handle that takes a drag in every direction.
	 */
	import { onMount } from 'svelte';
	import { toSvg } from '../../../../core/index.ts';
	import { surfaceDrag } from '../drag.ts';
	import type { Ball3D, BlochPt3, DisplayList, View } from '../../../../core/index.ts';
	import type { BallRenderer, InkValues } from '../three/ballRenderer.ts';

	let {
		scene, point, fallback, label, setView, setPoint, ready = $bindable(false)
	}: {
		scene: Ball3D;
		point: BlochPt3;
		fallback: DisplayList;
		label: string;
		setView: (v: View) => void;
		setPoint: (p: BlochPt3) => void;
		/** True once three.js has drawn the ball (false: the SVG side view is showing). */
		ready?: boolean;
	} = $props();

	let wrap: HTMLDivElement | undefined = $state();
	let canvas: HTMLCanvasElement | undefined = $state();
	let renderer: BallRenderer | null = null;
	let inks: InkValues | null = null;
	let width = $state(0);

	onMount(() => {
		let gone = false;
		const ro = new ResizeObserver(() => { if (wrap) width = wrap.clientWidth; });
		if (wrap) { ro.observe(wrap); width = wrap.clientWidth; }
		import('../three/ballRenderer.ts').then((m) => {
			if (gone || !canvas || !wrap) return;
			renderer = m.createBallRenderer(canvas);
			if (!renderer) return;
			inks = m.readInks(wrap);
			ready = true;
		}).catch(() => { /* stay on the fallback */ });
		return () => { gone = true; ro.disconnect(); renderer?.dispose(); };
	});

	// render on demand: only when the scene or the size changes
	$effect(() => {
		if (ready && renderer && inks && width > 0) renderer.render(scene, inks, width);
	});

	/** A still of the current scene at a pixel width (the WebGL layer with the overlay printed on it). */
	export async function exportStill(pxWidth: number): Promise<Blob> {
		if (!renderer || !inks || !canvas || !wrap) throw new Error('3D view not ready');
		const base = await renderer.stillCanvas(scene, inks, pxWidth);
		renderer.render(scene, inks, width);
		const H = Math.round((pxWidth * scene.box.height) / scene.box.width);
		const out = document.createElement('canvas');
		out.width = pxWidth; out.height = H;
		const ctx = out.getContext('2d')!;
		ctx.fillStyle = getComputedStyle(wrap).getPropertyValue('--paper');
		ctx.fillRect(0, 0, pxWidth, H);
		ctx.globalCompositeOperation = 'multiply';
		ctx.drawImage(await createImageBitmap(base), 0, 0, pxWidth, H);
		// the overlay, with the token references resolved (an image has no access to the page's CSS)
		const cs = getComputedStyle(wrap);
		const svg = toSvg(scene.overlay).replace(/var\(--([a-z-]+)\)/g, (_, n: string) => cs.getPropertyValue(`--${n}`).trim())
			.replace('<svg ', `<svg width="${pxWidth}" height="${H}" `)
			.replace(/class="fig-label"/g, `style="font-family:${cs.getPropertyValue('--f-text')};font-size:13px" class="fig-label"`);
		const img = new Image();
		img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
		await img.decode();
		ctx.drawImage(img, 0, 0, pxWidth, H);
		return new Promise((res, rej) => out.toBlob((b) => (b ? res(b) : rej(new Error('toBlob failed'))), 'image/png'));
	}

	// interaction
	type Mode = 'turn' | 'point' | null;
	let mode: Mode = null;
	let last: [number, number] = [0, 0];
	let hoverPoint = $state(false);
	const toSheet = (e: PointerEvent): [number, number] => {
		const r = wrap!.getBoundingClientRect();
		return [((e.clientX - r.left) * scene.box.width) / r.width, ((e.clientY - r.top) * scene.box.height) / r.height];
	};
	const nearPoint = (s: [number, number]) => Math.hypot(s[0] - scene.pointAt[0], s[1] - scene.pointAt[1]) < 16;
	function movePoint(dx: number, dy: number) {
		const [r, u] = scene.basis, R = scene.box.R;
		const cur = currentPoint();
		const p = [0, 1, 2].map((i) => cur[i] + (dx * r[i] - dy * u[i]) / R);
		const n = Math.hypot(p[0], p[1], p[2]);
		const q = (n > 1 ? p.map((c) => c / n) : p).map((c) => Math.round(c * 1000) / 1000) as BlochPt3;
		setPoint(q);
	}
	const currentPoint = () => point;
	function turn(dx: number, dy: number) {
		const v = scene.view;
		setView({ azimuth: v.azimuth - dx * 0.008, elevation: Math.max(-1.45, Math.min(1.45, v.elevation + dy * 0.008)) });
	}
	// the point: grabbed by a press near its ring, or on its touch handle
	function down(e: PointerEvent) {
		if (!ready) return;
		const s = toSheet(e);
		const onHandle = (e.target as Element).classList?.contains('pt-handle');
		if (onHandle || (e.pointerType !== 'touch' && nearPoint(s))) {
			mode = 'point';
			last = s;
			wrap!.setPointerCapture(e.pointerId);
		} else turning.onpointerdown(e);
	}
	// turning: a surface drag, so a vertical swipe on a phone scrolls the page
	const turning = surfaceDrag({
		start: (e) => { mode = 'turn'; last = toSheet(e); },
		move: (e) => {
			const s = toSheet(e);
			turn(s[0] - last[0], s[1] - last[1]);
			last = s;
		},
		end: () => (mode = null)
	});
	function move(e: PointerEvent) {
		if (!ready) return;
		const s = toSheet(e);
		if (mode === 'point') {
			movePoint(s[0] - last[0], s[1] - last[1]);
			last = s;
			return;
		}
		turning.onpointermove(e);
		if (!mode && e.pointerType === 'mouse') hoverPoint = nearPoint(s);
	}
	function up(e: PointerEvent) {
		if (mode === 'point') mode = null;
		else turning.onpointerup(e);
	}
	function cancel(e: PointerEvent) {
		if (mode === 'point') mode = null;
		else turning.onpointercancel(e);
	}
	function key(e: KeyboardEvent) {
		const d: Record<string, [number, number]> = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] };
		if (!(e.key in d) || !ready) return;
		e.preventDefault();
		const [dx, dy] = d[e.key];
		if (e.shiftKey) movePoint(dx * 0.05 * scene.box.R, dy * 0.05 * scene.box.R);
		else turn(dx * 12, dy * 12);
	}
</script>

<div
	class="b3d"
	class:ready
	class:on-point={hoverPoint}
	bind:this={wrap}
	tabindex="0"
	role="application"
	aria-label={label}
	onpointerdown={down}
	onpointermove={move}
	onpointerup={up}
	onpointercancel={cancel}
	onkeydown={key}
>
	<div class="fallback">{@html toSvg(fallback)}</div>
	<canvas bind:this={canvas} aria-hidden="true"></canvas>
	{#if ready}
		<div class="overlay">{@html toSvg(scene.overlay)}</div>
		<div class="pt-handle" aria-hidden="true" style:left="{(100 * scene.pointAt[0]) / scene.box.width}%" style:top="{(100 * scene.pointAt[1]) / scene.box.height}%"></div>
	{/if}
</div>
