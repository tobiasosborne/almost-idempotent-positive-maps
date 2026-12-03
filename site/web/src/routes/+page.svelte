<script lang="ts">
	import type { Component } from 'svelte';
	import EmptySheet from '#lib/components/EmptySheet.svelte';
	import Also from '#lib/components/Also.svelte';
	import Edition from '#lib/components/Edition.svelte';
	import { docNumber, front, sections } from '#lib/content.ts';
	import { label } from '#lib/s1.ts';
	const N = sections.length;
	/** where the page is published: link previews need whole addresses */
	const address = `https://${(front.lists['Also'] ?? {})['address']}/`;
	const preview = __ALSO__?.film ? `${address}also/${__ALSO__.film.picture}` : null;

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
	<meta property="og:type" content="website" />
	<meta property="og:title" content={front.title} />
	<meta property="og:description" content={(front.prose['Subtitle'] ?? [''])[0]} />
	<meta property="og:url" content={address} />
	{#if preview}
		<meta property="og:image" content={preview} />
		<meta name="twitter:card" content="summary_large_image" />
	{/if}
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
<!-- the foot: what else there is to take away. The edition and the paper on the left, the film on the right. -->
<footer class="foot">
	<Edition />
	<Also />
</footer>

<style>
	.foot {
		max-width: 1440px; margin: 0 auto; box-sizing: border-box;
		padding: var(--sp-6) var(--sp-7) var(--sp-7);
		border-top: var(--hair) solid var(--ink);
		display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); gap: var(--sp-6) var(--sp-7);
		grid-template-areas: 'edition film' 'paper film' 'source source'; align-items: start;
	}
	@media (max-width: 1100px) {
		.foot { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'film' 'edition' 'paper' 'source'; }
	}
	@media (max-width: 700px) {
		.foot { padding: var(--sp-5) var(--sp-4) var(--sp-6); gap: var(--sp-5); }
	}
	@media print { .foot { display: none; } }
</style>
