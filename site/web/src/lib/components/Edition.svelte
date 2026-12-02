<script lang="ts">
	/**
	 * The PDF edition, offered at the foot of the page. It is printed with five covers
	 * (site/print/build.mjs --release); the page deals one at random on each visit, and another on
	 * request. Without the printed files (a fresh clone) nothing is shown. Without scripts the link
	 * leads to the edition's own cover.
	 */
	import { onMount } from 'svelte';
	import { fill, front } from '#lib/content.ts';

	const ed = __EDITION__;
	const words = front.lists['Edition'] ?? {};
	const w = (k: string, v: Record<string, string> = {}) => fill(words[k] ?? '', v);
	const covers = ed?.covers ?? [];
	/** a file of static/edition/, addressed relative to the page, so the site works under any path */
	const at = (f: string) => `edition/${f}`;
	const own = Math.max(0, covers.findIndex((c) => c.study === ed?.own));
	/** the cover dealt; null until the page runs in a browser */
	let dealt = $state<number | null>(null);
	const shown = $derived(covers[dealt ?? own]);
	const deal = () => {
		// one of the others, each as likely as the next
		const rest = covers.map((_, i) => i).filter((i) => i !== dealt);
		dealt = rest[Math.floor(Math.random() * rest.length)];
	};
	onMount(() => { dealt = Math.floor(Math.random() * covers.length); });
</script>

{#if ed && covers.length}
	<aside class="edition" aria-labelledby="edition-title">
		<div class="pic" aria-hidden="true">
			{#if dealt !== null}{#key shown.study}<img src={at(shown.picture)} alt="" width="168" height="219" />{/key}{/if}
		</div>
		<div class="words">
			<h2 class="label" id="edition-title">{@html w('title')}</h2>
			<p>{@html w('facts', { pages: String(ed.pages), n: String(covers.length) })}</p>
			<p class="now" aria-live="polite">{#if dealt !== null}{@html w('dealt', { k: String(dealt + 1), n: String(covers.length), name: w(shown.study) })}{:else}&nbsp;{/if}</p>
			<p class="acts">
				<a href={at(shown.file)} download={shown.file}>{@html w('get', { mb: (shown.kb / 1024).toFixed(1) })}</a>
				{#if dealt !== null && covers.length > 1}<button type="button" onclick={deal}>{@html w('again')}</button>{/if}
			</p>
		</div>
	</aside>
{/if}

<style>
	.edition {
		max-width: 1440px; margin: 0 auto; box-sizing: border-box;
		padding: var(--sp-6) var(--sp-7) var(--sp-7);
		border-top: var(--hair) solid var(--ink);
		display: grid; grid-template-columns: 168px minmax(0, 46ch); column-gap: var(--sp-6); align-items: end;
	}
	.pic { width: 168px; aspect-ratio: 189 / 246; outline: var(--hair) solid var(--ink); background: var(--paper); }
	.pic img { display: block; width: 100%; height: 100%; }
	.words h2 { margin: 0 0 var(--sp-2); }
	.words p { margin: 0 0 var(--sp-2); font-size: var(--fs-small); line-height: 1.45; }
	.acts { display: flex; flex-wrap: wrap; gap: var(--sp-1) var(--sp-4); margin-top: var(--sp-3) !important; }
	.acts a, .acts button {
		border: 0; background: none; padding: 2px 0; font: inherit; color: inherit; cursor: pointer; text-decoration: none;
		border-bottom: var(--hair) solid var(--rule);
	}
	.acts a { border-bottom: var(--hair-strong) solid var(--ink); }
	.acts a:focus-visible, .acts button:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	@media (max-width: 700px) {
		.edition { grid-template-columns: 112px minmax(0, 1fr); column-gap: var(--sp-4); padding: var(--sp-5) var(--sp-4) var(--sp-6); align-items: start; }
		.pic { width: 112px; }
	}
	@media print { .edition { display: none; } }
</style>
