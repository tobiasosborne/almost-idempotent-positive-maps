<script lang="ts">
	/**
	 * The colour bar: the key to the inks, from the content's Key paragraph, showing only the
	 * entries whose ink the sheet actually prints (`present`, computed from its display lists).
	 * Overprints are printed, not mixed: two patches multiplied, as on the sheet.
	 */
	import type { KeyId } from '../../../../core/index.ts';
	import { regCrossFigure, toSvg } from '../../../../core/index.ts';
	import type { KeyEntry } from '../s1.ts';
	let { entries, present, eta }: { entries: KeyEntry[]; present: Set<KeyId>; eta: number } = $props();
	const shown = $derived(entries.filter((e) => e.id === 'note' || present.has(e.id)));
	const cross = $derived(toSvg(regCrossFigure(eta), { decorative: true }));
</script>

<div class="colourbar">
	{#each shown as e (e.text)}
		<span class="entry">
			{#if e.id === 'note'}
				<i class="sw-reg" aria-hidden="true">{@html cross}</i>
			{:else if e.id === 'pink-over-cyan'}
				<i class="sw sw-over" aria-hidden="true"><b class="c"></b><b class="p"></b></i>
			{:else}
				<i class="sw sw-{e.id}" aria-hidden="true"></i>
			{/if}
			{@html e.text}
		</span>
	{/each}
</div>
