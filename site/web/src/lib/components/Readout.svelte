<script lang="ts">
	/** The readout line: the real numbers of the current state, label above value. */
	import type { ReadoutItem } from '../s1.ts';
	let { items }: { items: ReadoutItem[] } = $props();
</script>

<dl class="readout" aria-live="polite">
	{#each items as it (it.name)}
		<div>
			<dt>{it.name}</dt>
			<dd class={it.tone}>{#if it.highlight}<span class="hl"></span>{/if}<span>{it.value}</span></dd>
		</div>
	{/each}
</dl>
