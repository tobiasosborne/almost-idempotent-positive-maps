<script lang="ts">
	import { front } from '#lib/content.ts';
	import Slug from '#lib/components/Slug.svelte';
	import { regCrossFigure, toSvg } from '../../../../core/index.ts';
</script>

<div class="pe-reg-zero" aria-hidden="true">{@html toSvg(regCrossFigure(0), { decorative: true })}</div>

<section class="pe-half" data-pe-page="front">
	<div class="pe-slugsrc"><Slug /></div>
	<h1 class="title pe-half-title">{front.title}</h1>
	{#each front.prose['Subtitle'] ?? [] as p}<p class="pe-sub">{@html p}</p>{/each}
	{#each front.prose['Opening'] ?? [] as p}<p class="pe-open">{@html p}</p>{/each}
</section>
