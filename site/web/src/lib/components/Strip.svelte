<script lang="ts">
	/**
	 * The δ control: a perforated strip (one hole every 0.05), yellow under it where the theorem
	 * applies, an ink ring at the current value. Drag or press along it; keyboard: arrows ±0.01
	 * (with Shift ±0.001), Page Up/Down one hole (±0.05), Home 0, End 1.
	 */
	import { fmt, STRIP_BOX, STRIP_STEP, stripDelta, stripFigure, toSvg } from '../../../../core/index.ts';
	type Preset = { name: string; delta: number };
	let { delta, set, label, keyText, presets }: { delta: number | null; set: (d: number) => void; label: string; keyText: string; presets: Preset[] } = $props();
	let el: HTMLDivElement | undefined = $state();
	let dragging = false;
	const svg = $derived(toSvg(stripFigure(delta), { decorative: true }));
	const snap = (v: number) => Math.min(1, Math.max(0, Math.round(v * 1000) / 1000));
	function fromPointer(e: PointerEvent) {
		if (!el) return;
		const r = el.getBoundingClientRect();
		set(snap(stripDelta(((e.clientX - r.left) * STRIP_BOX.width) / r.width)));
	}
	function down(e: PointerEvent) {
		dragging = true;
		el?.setPointerCapture(e.pointerId);
		fromPointer(e);
	}
	function key(e: KeyboardEvent) {
		const small = e.shiftKey ? 0.001 : 0.01;
		const steps: Record<string, number> = { ArrowLeft: -small, ArrowDown: -small, ArrowRight: small, ArrowUp: small, PageDown: -STRIP_STEP, PageUp: STRIP_STEP };
		if (e.key in steps) set(snap((delta ?? 0) + steps[e.key]));
		else if (e.key === 'Home') set(0);
		else if (e.key === 'End') set(1);
		else return;
		e.preventDefault();
	}
</script>

<div class="lab"><span id="strip-label">{label}</span><span class="num">{delta === null ? '' : fmt(delta, 3)}</span></div>
<div
	class="strip"
	bind:this={el}
	role="slider"
	tabindex="0"
	aria-labelledby="strip-label"
	aria-valuemin={0}
	aria-valuemax={1}
	aria-valuenow={delta ?? undefined}
	aria-valuetext={delta === null ? '' : `δ = ${fmt(delta, 3)}`}
	onpointerdown={down}
	onpointermove={(e) => dragging && fromPointer(e)}
	onpointerup={() => (dragging = false)}
	onpointercancel={() => (dragging = false)}
	onkeydown={key}
>
	{@html svg}
</div>
<div class="scale"><span class="num">0</span><span class="y">{keyText}</span><span class="num">1</span></div>
<div class="presets">
	{#each presets as pr (pr.name)}
		<button type="button" aria-pressed={delta !== null && Math.abs(pr.delta - delta) < 1e-12} onclick={() => set(pr.delta)}>{pr.name}</button>
	{/each}
</div>
