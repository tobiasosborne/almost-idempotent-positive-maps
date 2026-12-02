<script lang="ts">
	/**
	 * print: the ball of sheet 1 in three dimensions, for print. The solids (the halftone screen,
	 * whose dot area is |z| of the surface) are a still of the same three.js renderer the page uses,
	 * at print resolution; the contours, rings and labels are the same SVG overlay, kept vector and
	 * laid over the still. Without WebGL the figure is left out and the sheet's own vector side view
	 * carries the ball alone.
	 */
	import { onMount } from 'svelte';
	import { DEFAULT_POINT, DEFAULT_VIEW, SCREENS, WORKED_DELTA, ball3d, modelOf, toSvg } from '../../../../core/index.ts';
	import { label } from '../s1.ts';

	let { done = $bindable(false) }: { done?: boolean } = $props();
	const words = {
		point: label('figPoint'), pDisc: label('figPDisc'), pAll: label('figPAll'), pOther: label('figPOther'),
		axes: ['x', 'y', 'z'] as [string, string, string]
	};
	const p = modelOf({ delta: WORKED_DELTA, point: DEFAULT_POINT });
	const scene = ball3d(p, DEFAULT_POINT, DEFAULT_VIEW, SCREENS.halftone, 1, words);
	/** Pixels across the still: the figure prints about 120 mm wide, so this is about 600 dpi. */
	const PX = 2800;
	let src = $state('');
	let host: HTMLDivElement | undefined = $state();

	onMount(async () => {
		try {
			const m = await import('../three/ballRenderer.ts');
			const canvas = document.createElement('canvas');
			canvas.style.cssText = 'position:fixed;left:-99999px;top:0;width:420px;height:400px';
			document.body.appendChild(canvas);
			const r = m.createBallRenderer(canvas);
			if (r && host) {
				const blob = await r.stillCanvas(scene, m.readInks(host), PX);
				// printed onto the paper here (multiply), so the PDF needs no blend over a raster
				const bmp = await createImageBitmap(blob);
				const out = document.createElement('canvas');
				out.width = bmp.width; out.height = bmp.height;
				const ctx = out.getContext('2d')!;
				ctx.fillStyle = getComputedStyle(host).getPropertyValue('--paper').trim();
				ctx.fillRect(0, 0, out.width, out.height);
				ctx.globalCompositeOperation = 'multiply';
				ctx.drawImage(bmp, 0, 0);
				src = out.toDataURL('image/png');
				r.dispose();
			}
			canvas.remove();
		} catch (e) {
			console.warn('print: no WebGL still of the ball', e);
		}
		done = true;
	});
</script>

<figure class="pe-ball" class:empty={!src} bind:this={host} data-pe-place="s1-ball">
	<figcaption>
		<h3 class="label">{label('ballTitle')}</h3>
		<p class="cap">{label('ballCaptionHalftone', { step: '0.1' })}</p>
	</figcaption>
	<div class="pe-ball-art" style="aspect-ratio:{scene.box.width}/{scene.box.height}">
		{#if src}<img {src} alt="" />{/if}
		{@html toSvg(scene.overlay)}
	</div>
</figure>
