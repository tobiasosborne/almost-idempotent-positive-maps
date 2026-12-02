<script lang="ts">
	/** The three cover studies side by side, for comparison (rendered by site/print/covers.mjs). */
	import '../../../lib/print/print.css';
	import Cover from '../../../lib/print/Cover.svelte';
</script>

<div class="pe pe-covers">
	{#each ['decls', 'holes', 'map'] as const as s (s)}
		<div class="pe-study" data-study={s}><Cover study={s} /></div>
	{/each}
</div>

<style>
	.pe-covers { display: flex; gap: 10mm; padding: 10mm; max-width: none !important; background: #6b6e75; }
	.pe-study :global(.pe-cover) { position: relative; }
</style>
