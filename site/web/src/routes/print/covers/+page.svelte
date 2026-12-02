<script lang="ts">
	/** The cover studies side by side, for comparison (rendered by site/print/covers.mjs). */
	import '../../../lib/print/print.css';
	import Cover from '../../../lib/print/Cover.svelte';
</script>

<div class="pe pe-covers">
	{#each ['decls', 'holes', 'map', 'ball', 'twice'] as const as s (s)}
		<div class="pe-study" data-study={s}><Cover study={s} /></div>
	{/each}
</div>

<style>
	.pe-covers { display: flex; gap: 10mm; width: max-content; padding: 10mm; max-width: none !important; background: #6b6e75; }
	.pe-study { flex: none; width: 189mm; }
	.pe-study :global(.pe-cover) { position: relative; }
</style>
