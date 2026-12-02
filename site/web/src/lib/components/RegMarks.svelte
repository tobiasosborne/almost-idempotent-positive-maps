<script lang="ts">
	/**
	 * The four registration crosses of a sheet: ink, and pink offset by η × 140 px of the state shown.
	 * The whole pink plate is shifted right along the sheet's top and bottom margins, so it never lands
	 * on content at any η or width; one label under the top-left pair states the offset.
	 *
	 * Props: `eta` (null: a sheet with nothing to measure, ink crosses only); optional `symbol` names
	 * the sheet's quantity (default η); optional `value` is the number as printed, for a sheet whose
	 * quantity a double cannot hold. On a narrow screen the label is the short form, on one line.
	 */
	import { cornerCrosses, regLabel, regLabelShort, toSvg } from '../../../../core/index.ts';
	let { eta, symbol = 'η', value }: { eta: number | null; symbol?: string; value?: string } = $props();
	let width = $state(0);
	const crosses = $derived(cornerCrosses(eta, width || Infinity));
	const note = $derived(regLabel(eta, symbol, value, crosses.clamped));
	const short = $derived(regLabelShort(eta, symbol, value, crosses.clamped));
</script>

<div class="reg-frame" bind:clientWidth={width} aria-hidden="true"></div>
{#each crosses as c (c.corner)}
	<div class="reg {c.corner}" aria-hidden="true">{@html toSvg(c.list, { decorative: true })}</div>
{/each}
{#if note}<p class="reg-note"><span class="long">{note}</span><span class="short">{short}</span></p>{/if}
