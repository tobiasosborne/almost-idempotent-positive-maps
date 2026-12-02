<script lang="ts">
	/** print: the inside cover (what the cover shows), the half-title, and the contents. */
	import { front, sections, docNumber } from '#lib/content.ts';
	import Slug from '#lib/components/Slug.svelte';
	import { regCrossFigure, toSvg } from '../../../../core/index.ts';
	import { label } from '../s1.ts';
	import { label as l6 } from '../s6.ts';
	import counts from '../../../../data/counts.json';
	import { WORKED_DELTA, press } from '../../../../core/index.ts';
	let { statements = 'front' }: { statements?: 'front' | 'after6' } = $props();
	const n = (x: number) => x.toLocaleString('en-GB');
	const N = sections.length;
	const appendix = [
		['app-constants', 'The constants'], ['app-lean', 'The eight theorems in Lean'],
		['app-axioms', 'The axioms and the check'], ['app-check', 'Checking the proofs yourself'], ['app-colophon', 'Colophon']
	];
</script>

<section class="pe-inside" data-pe-page="front">
	<div class="pe-reg-zero" aria-hidden="true">{@html toSvg(regCrossFigure(0), { decorative: true })}</div>
	<div class="pe-slugsrc"><Slug /></div>
	<p class="pe-covernote">Cover: the ball of the first sheet at the worked example, δ = {WORKED_DELTA}. Cyan dots sit on its surface; the pink dots are the same dots after Φ applied twice; the ink outline is the image of the ball after Φ once. The title and the registration crosses are printed twice, the pink impression off by η = {press(WORKED_DELTA).eta.toFixed(4)} at the page's scale (1 = 37 mm).</p>
	<p class="pe-covernote pe-leanfact">The Lean development: {n(counts.leanFiles.value)} files, {n(counts.leanLines.nonBlank.value)} non-blank lines, {n(counts.declarations.total)} theorems and lemmas. Back cover: the same development as a perforated form. The counting rules are in the colophon.</p>
</section>

<section class="pe-half" data-pe-page="front">
	<h1 class="title pe-half-title">{front.title}</h1>
	{#each front.prose['Subtitle'] ?? [] as p}<p class="pe-sub">{@html p}</p>{/each}
	<div class="pe-open">
		{#each front.prose['Opening'] ?? [] as p}<p>{@html p}</p>{/each}
	</div>
</section>

<section class="pe-contents" data-pe-page="front">
	<ol class="pe-toc">
		{#if statements === 'front'}<li class="pe-toc-res"><a href="#results"><span class="no"></span><span class="t">{l6('plateTitle')}</span></a></li>{/if}
		{#each sections as d (d.file)}
			{@const k = docNumber(d)}
			<li><a href="#sheet-{k}"><span class="no">{label('sheetOf', { n: String(k), N: String(N) })}</span><span class="t">{d.title}</span></a></li>
			{#if k === 6 && statements === 'after6'}<li class="pe-toc-res"><a href="#results"><span class="no"></span><span class="t">{l6('plateTitle')}</span></a></li>{/if}
		{/each}
	</ol>
	<ol class="pe-toc pe-toc-app">
		{#each appendix as [id, t] (id)}<li><a href="#{id}"><span class="no"></span><span class="t">{t}</span></a></li>{/each}
	</ol>
</section>
