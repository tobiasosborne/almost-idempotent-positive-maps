<script lang="ts">
	import type { Component } from 'svelte';
	import EmptySheet from '#lib/components/EmptySheet.svelte';
	import Edition from '#lib/components/Edition.svelte';
	import { docNumber, front, sections } from '#lib/content.ts';
	import { label } from '#lib/s1.ts';
	const N = sections.length;

	/**
	 * Sheet n is drawn by `components/Section<n>.svelte` if that file exists, and is an empty sheet
	 * otherwise. Adding a sheet means adding that one file; this route is not edited.
	 */
	const found = import.meta.glob('../lib/components/Section*.svelte', { eager: true, import: 'default' }) as Record<
		string,
		Component<{ n: number; N: number }>
	>;
	const sheet = new Map<number, Component<{ n: number; N: number }>>();
	for (const [path, component] of Object.entries(found)) {
		const m = path.match(/Section(\d+)\.svelte$/);
		if (m) sheet.set(Number(m[1]), component);
	}
</script>

<svelte:head>
	<title>{front.title}</title>
	<meta name="description" content={(front.prose['Subtitle'] ?? [''])[0]} />
</svelte:head>

<main>
	{#each sections as d (d.file)}
		{@const n = docNumber(d)}
		{@const Sheet = sheet.get(n)}
		{#if Sheet}
			<Sheet {n} {N} />
		{:else}
			<EmptySheet {n} title={d.title} name={label('sheetName')} of={label('sheetOf', { n: String(n), N: String(N) })} />
		{/if}
	{/each}
</main>
<Edition />
