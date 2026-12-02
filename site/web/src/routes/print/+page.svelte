<script lang="ts">
	/**
	 * The print edition: the eight sheets of the page (their own components, in their default
	 * state), with the front matter, the appendix and the furniture of a proof sheet. The build in
	 * site/print/ waits for <html data-print-ready="1">, then paginates this page's HTML and CSS
	 * with Paged.js in headless Chromium. On screen it is a faithful, unpaginated proof.
	 */
	import type { Component } from 'svelte';
	import { onMount, tick } from 'svelte';
	import '../../lib/print/print.css';
	import { docNumber, front, sections } from '#lib/content.ts';
	import Cover from '../../lib/print/Cover.svelte';
	import FrontMatter from '../../lib/print/FrontMatter.svelte';
	import PrintBall from '../../lib/print/PrintBall.svelte';
	import Appendix from '../../lib/print/Appendix.svelte';
	import Statements from '../../lib/print/Statements.svelte';
	import { EDITION, backOf, isStudy, type Study } from '../../lib/print/edition.ts';

	const N = sections.length;
	const found = import.meta.glob('../../lib/components/Section*.svelte', { eager: true, import: 'default' }) as Record<
		string,
		Component<{ n: number; N: number }>
	>;
	const sheet = new Map<number, Component<{ n: number; N: number }>>();
	for (const [path, component] of Object.entries(found)) {
		const m = path.match(/Section(\d+)\.svelte$/);
		if (m) sheet.set(Number(m[1]), component);
	}

	let ballDone = $state(false);
	let coverDone = $state(true);
	/** the cover of this copy: the edition's own, or the one named in the address (?cover=map) */
	let cover = $state<Study>(EDITION.cover);
	onMount(async () => {
		const asked = new URLSearchParams(location.search).get('cover');
		if (isStudy(asked) && asked !== cover) {
			cover = asked;
			await tick();
			// the cover just replaced may have been waiting for its still of the ball
			if (asked !== 'ball') coverDone = true;
		}
		document.documentElement.dataset.cover = cover;
		await tick();
		await document.fonts.ready;
		// the title's second impression, drawn from the first once the fonts are in
		await (window as unknown as { __peTitle?: Promise<void> }).__peTitle?.catch(() => {});
		// wait for the halftone still of the ball (or its failure, which leaves the vector view)
		const t0 = performance.now();
		while (!(ballDone && coverDone) && performance.now() - t0 < 30000) await new Promise((r) => setTimeout(r, 50));
		document.documentElement.dataset.printReady = '1';
	});
</script>

<svelte:head>
	<title>{front.title} — print edition</title>
</svelte:head>

<div
	class="pe"
	data-title={front.title}
	data-subtitle={(front.prose['Subtitle'] ?? [''])[0]}
	data-trim-w={EDITION.trim.w}
	data-trim-h={EDITION.trim.h}
>
	{#key cover}<Cover study={cover} label={front.title} bind:done={coverDone} />{/key}
	<FrontMatter statements={EDITION.statements} {cover} />
	{#if EDITION.statements === 'front'}<Statements />{/if}
	{#each sections as d (d.file)}
		{@const n = docNumber(d)}
		{@const Sheet = sheet.get(n)}
		<div class="pe-sheet pe-s{n}" data-sheet={n} data-title={d.title} data-pe-outline={d.title}>
			{#if n === 1}<PrintBall bind:done={ballDone} />{/if}
			{#if Sheet}<Sheet {n} {N} />{/if}
		</div>
		{#if n === 6 && EDITION.statements === 'after6'}<Statements />{/if}
	{/each}
	<Appendix {cover} />
	{#key cover}<Cover study={backOf(cover)} back />{/key}
</div>
