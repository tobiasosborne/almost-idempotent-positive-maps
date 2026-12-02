<script lang="ts">
	/** The four registration crosses of a sheet: ink, and pink offset by η of the state shown. */
	import { regCrossFigure, toSvg } from '../../../../core/index.ts';
	let { eta }: { eta: number | null } = $props();
	const svg = $derived(toSvg(regCrossFigure(eta), { decorative: true }));
</script>

{#each ['tl', 'tr', 'bl', 'br'] as corner (corner)}
	<div class="reg {corner}" aria-hidden="true">{@html svg}</div>
{/each}
