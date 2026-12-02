<script lang="ts">
	import Section1 from '#lib/components/Section1.svelte';
	import EmptySheet from '#lib/components/EmptySheet.svelte';
	import { docNumber, front, sections } from '#lib/content.ts';
	import { label } from '#lib/s1.ts';
	const N = sections.length;
</script>

<svelte:head>
	<title>{front.title}</title>
	<meta name="description" content={(front.prose['Subtitle'] ?? [''])[0]} />
</svelte:head>

<main>
	{#each sections as d (d.file)}
		{@const n = docNumber(d)}
		{#if n === 1}
			<Section1 {n} {N} />
		{:else}
			<EmptySheet {n} title={d.title} name={label('sheetName')} of={label('sheetOf', { n: String(n), N: String(N) })} />
		{/if}
	{/each}
</main>
