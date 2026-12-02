<script lang="ts">
	/** A sheet not yet designed: its header, number and title, nothing else. */
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	let { n, title, name, of }: { n: number; title: string; name: string; of: string } = $props();
</script>

<section class="sheet empty" id="sheet-{n}" aria-label={title}>
	<RegMarks eta={null} />
	<SheetHead {name} {of} />
	<h2 class="label">{n} · {title}</h2>
</section>
