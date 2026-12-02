<script lang="ts">
	/**
	 * print: the ball of sheet 1 in three dimensions, at the worked example. The solids (the surface
	 * dots of the `rows` screen: cyan on the surface, pink the same dots after Φ twice) are a still of
	 * the same three.js renderer the page uses, at print resolution; the outline of the once-image,
	 * P in green, the rings and the labels are the same SVG overlay, kept vector and laid over the still.
	 *
	 * `px`: pixels across the still (the build reports its resolution at the printed size).
	 * `bare`: no caption, no point line, no labels (the cover); `place`: where paginate.js puts it.
	 * Without WebGL the figure is left out (and the build warns).
	 */
	import { onMount } from 'svelte';
	import { DEFAULT_POINT, DEFAULT_VIEW, SCREENS, WORKED_DELTA, ball3d, modelOf, toSvg } from '../../../../core/index.ts';
	import { label, pointLine } from '../s1.ts';

	let { done = $bindable(false), px = 3200, bare = false, place = 's1-ball' }: { done?: boolean; px?: number; bare?: boolean; place?: string } = $props();
	const words = {
		point: label('figPoint'), pDisc: label('figPDisc'), pAll: label('figPAll'), pOther: label('figPOther'),
		axes: ['x', 'y', 'z'] as [string, string, string]
	};
	const p = modelOf({ delta: WORKED_DELTA, point: DEFAULT_POINT });
	const scene = ball3d(p, DEFAULT_POINT, DEFAULT_VIEW, SCREENS.rows, 1, words);
	/** for the cover: the outlines only (Φ once, Φ twice, P), no labels, rings or leader */
	const overlay = bare ? { ...scene.overlay, items: scene.overlay.items.filter((i) => i.kind === 'outline' && (i as { role?: string }).role !== 'leader') } : scene.overlay;
	let src = $state('');
	let host: HTMLElement | undefined = $state();

	onMount(async () => {
		try {
			const m = await import('../three/ballRenderer.ts');
			const canvas = document.createElement('canvas');
			canvas.style.cssText = 'position:fixed;left:-99999px;top:0;width:420px;height:400px';
			document.body.appendChild(canvas);
			const r = m.createBallRenderer(canvas);
			if (r && host) {
				const blob = await r.stillCanvas(scene, m.readInks(host), px);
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

<figure class="pe-ball" class:empty={!src} class:bare bind:this={host} data-pe-place={place} data-px={px}>
	{#if !bare}
		<figcaption>
			<h3 class="label">{label('ballTitle')}</h3>
			<p class="cap">{label('ballCaptionRows', { step: '0.1' })}</p>
		</figcaption>
	{/if}
	<div class="pe-ball-art" style="aspect-ratio:{scene.box.width}/{scene.box.height}">
		{#if src}<img {src} alt="" />{/if}
		{@html toSvg(overlay)}
	</div>
	{#if !bare}<p class="pointline">{@html pointLine(p, DEFAULT_POINT)}</p>{/if}
</figure>
