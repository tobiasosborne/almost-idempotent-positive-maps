<script lang="ts">
	/**
	 * The paper, the film and the source, offered at the foot of the page beside the PDF edition.
	 * The files are put in static/also/ by site/tools/stage-also.mjs; what was not staged (a fresh
	 * clone has neither) is not offered. The pages, seconds and sizes are the ones measured there.
	 */
	import { onMount } from 'svelte';
	import { fill, front } from '#lib/content.ts';

	const also = __ALSO__;
	const words = front.lists['Also'] ?? {};
	const w = (k: string, v: Record<string, string> = {}) => fill(words[k] ?? '', v);
	const at = (f: string) => `also/${f}`;
	const mb = (kb: number) => (kb / 1024).toFixed(1);
	const paper = also?.paper;
	const film = also?.film;
	/**
	 * The film shows its poster clean, with one line beneath to start it; the browser's own controls
	 * appear once it plays. Without scripts the controls are there from the start.
	 */
	let scripted = $state(false);
	let started = $state(false);
	let video = $state<HTMLVideoElement | null>(null);
	const play = () => { started = true; video?.play(); };
	onMount(() => { scripted = true; });
</script>

{#if paper}
	<aside class="offer paper" aria-labelledby="paper-title">
		<a class="pic" href={at(paper.file)} tabindex="-1" aria-hidden="true"><img src={at(paper.picture)} alt="" width="168" height="219" loading="lazy" /></a>
		<div class="words">
			<h2 class="label" id="paper-title">{@html w('paperTitle')}</h2>
			<p>{@html w('paperFacts', { pages: String(paper.pages) })}</p>
			<p class="acts"><a href={at(paper.file)}>{@html w('paperGet', { mb: mb(paper.kb) })}</a></p>
		</div>
	</aside>
{/if}

{#if film}
	<aside class="film" aria-labelledby="film-title">
		<h2 class="label" id="film-title">{@html w('filmTitle')}</h2>
		<!-- svelte-ignore a11y_media_has_caption: the film has no speech; its words are on screen -->
		<video bind:this={video} controls={!scripted || started} preload="none" playsinline poster={at(film.picture)} width={film.width} height={film.height}
			aria-describedby="film-facts" class:waiting={scripted && !started} onclick={() => { if (!started) play(); }}>
			<source src={at(film.file)} type="video/mp4" />
		</video>
		<p id="film-facts">{@html w('filmFacts', { seconds: String(film.seconds) })}</p>
		{#if scripted && !started}<p class="acts"><button type="button" onclick={play}>{@html w('filmPlay', { mb: mb(film.kb) })}</button></p>{/if}
	</aside>
{/if}

<aside class="source" aria-labelledby="source-title">
	<h2 class="label" id="source-title">{@html w('sourceTitle')}</h2>
	<p>{@html w('sourceFacts')} <a href={`https://${words['sourceLink']}`}>{words['sourceLink']}</a></p>
</aside>

<style>
	.paper { grid-area: paper; }
	.film { grid-area: film; }
	.source { grid-area: source; border-top: var(--hair) solid var(--rule); padding-top: var(--sp-4); }
	.offer { display: grid; grid-template-columns: 168px minmax(0, 46ch); column-gap: var(--sp-6); align-items: end; }
	.pic { display: block; width: 168px; aspect-ratio: 189 / 246; outline: var(--hair) solid var(--ink); background: var(--paper); }
	.pic img { display: block; width: 100%; height: 100%; object-fit: cover; object-position: top; }
	h2 { margin: 0 0 var(--sp-2); }
	p { margin: 0 0 var(--sp-2); font-size: var(--fs-small); line-height: 1.45; }
	.acts { margin-top: var(--sp-3); }
	a, button { color: inherit; text-decoration: none; border: 0; border-bottom: var(--hair-strong) solid var(--ink); padding: 2px 0; background: none; font: inherit; cursor: pointer; }
	a.pic { border: 0; padding: 0; }
	a:focus-visible, button:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	video.waiting { cursor: pointer; }
	.film video { display: block; width: 100%; height: auto; aspect-ratio: 16 / 9; outline: var(--hair) solid var(--ink); background: var(--paper); margin: 0 0 var(--sp-3); }
	.film p { max-width: 46ch; }
	.source p { max-width: 60ch; }
	@media (max-width: 700px) {
		.offer { grid-template-columns: 112px minmax(0, 1fr); column-gap: var(--sp-4); align-items: start; }
		.pic { width: 112px; }
	}
</style>
