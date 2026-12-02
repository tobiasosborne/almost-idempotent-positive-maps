<script lang="ts">
	/**
	 * Proof sheet 4: "The genuine Jordan algebras". A plate, not a control panel: the families of
	 * finite-dimensional JB-algebras at one common scale, one green stroke per real number, so the
	 * strokes printed are the dimension. One interaction: press a member to read its count.
	 * State: the member pressed, linkable as #s4.member=H3.
	 */
	import { COMPONENTS, PLATE, PLATE_GEOM, dimension, memberFigure, memberFromId, memberId } from '../../../../core/section4.ts';
	import type { Member } from '../../../../core/section4.ts';
	import { toSvg } from '../../../../core/svg.ts';
	import { onMount } from 'svelte';
	import { writeHash } from '../hash.ts';
	import { familyName, key, label, memberCaption, readoutLine, rowName, text } from '../s4.ts';
	import { label as s1label } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import Readout from './Readout.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	const ALBERT: Member = { kind: 'matrix', field: 'O', n: 3 };
	let current: Member = $state(ALBERT);
	const id = $derived(memberId(current));

	// one common scale for every member: 1 sheet unit = var(--s) px (1 wide, smaller on a phone)
	const svgOf = (x: Member) => toSvg(memberFigure(x), { decorative: true });
	const widthOf = (x: Member) => memberFigure(x).width;
	const rows = PLATE.rows.map((r) => ({ ...r, members: r.members.map((x) => ({ x, svg: svgOf(x) })) }));
	const realRows = rows.filter((r) => r.id !== 'O');
	const octo = rows.find((r) => r.id === 'O')!;
	const spin = PLATE.spin.map((x) => ({ x, svg: svgOf(x) }));
	const C = PLATE_GEOM.CELL;

	const HASH = 's4.member';
	function choose(x: Member) {
		current = x;
		writeHash({ [HASH]: memberId(x) });
	}
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const x = memberFromId(h.get(HASH) ?? '');
		if (x) current = x;
	});
</script>

{#snippet member(x: Member, svg: string, col?: number)}
	<button
		type="button"
		class="mem"
		style={`--w:${widthOf(x)};${col ? `--col:${col}` : ''}`}
		aria-pressed={memberId(x) === id}
		aria-label={label('memberAria', { name: `${familyName(x)}, ${memberCaption(x)}`, dim: String(dimension(x)) })}
		onclick={() => choose(x)}
	>
		{@html svg}
		<span class="cap4"><span class="d">{dimension(x)}</span><span class="nm">{memberCaption(x)}</span></span>
	</button>
{/snippet}

<section class="sheet s4" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={0} symbol="" />
	<header class="head">
		<SheetHead name={s1label('sheetName')} of={s1label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(current)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
	</div>
	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="plate" role="group" aria-label={label('plateLabel')} style="--c:{C}px">
		<div class="series">
			{#each realRows as r (r.id)}
				<div class="row grid">
					<div class="rl"><span>{rowName(r.id)}</span><span class="k">{label('rowK', { k: String(COMPONENTS[r.id]) })}</span></div>
					{#each r.members as m, i (memberId(m.x))}{@render member(m.x, m.svg, i + 2)}{/each}
				</div>
			{/each}
		</div>
		<div class="apart">
			<div class="rl"><span>{rowName('O')}</span><span class="k">{label('rowK', { k: String(COMPONENTS.O) })}</span><span class="ex">{label('exceptional')}</span></div>
			{#each octo.members as m (memberId(m.x))}{@render member(m.x, m.svg)}{/each}
		</div>
		<div class="row flow">
			<div class="rl"><span>{label('rowSpin')}</span><span class="k">{label('rowSpinK')}</span></div>
			<div class="spins">
				{#each spin as m (memberId(m.x))}{@render member(m.x, m.svg)}{/each}
			</div>
		</div>
	</div>

	<div class="prose">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<footer class="foot">
		<div class="colourbar">
			{#each key as e (e.text)}
				<span class="entry">
					{#if e.swatch === 'green'}<i class="sw sw-green" aria-hidden="true"></i>{:else}<i class="sw-stroke" aria-hidden="true"></i>{/if}
					{@html e.text}
				</span>
			{/each}
		</div>
		<Slug />
	</footer>
</section>

<style>
	.s4 {
		--s: 1;
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text cap' 'plate plate' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.caption { grid-area: cap; align-self: end; font-size: var(--fs-small); line-height: 1.45; max-width: none; }
	.caption p { margin: 0; }
	.plate { grid-area: plate; }
	.prose { grid-area: prose; }
	.foot { grid-area: foot; }

	.text h2 { margin: var(--sp-5) 0 var(--sp-2); }
	.text .claim { margin: 0; max-width: 34ch; }

	.plate { margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); display: grid; grid-template-columns: minmax(0, 1fr) 300px; column-gap: var(--sp-6); }
	.row { padding: var(--sp-3) 0 var(--sp-2); border-bottom: var(--hair) solid var(--rule); }
	.row.grid {
		display: grid;
		grid-template-columns: 120px calc(1 * var(--c)) calc(2 * var(--c)) calc(3 * var(--c)) calc(4 * var(--c)) calc(5 * var(--c));
		column-gap: 30px;
		align-items: end;
	}
	.row.grid .mem { grid-column: var(--col); grid-row: 1; }
	.row.flow { grid-column: 1 / -1; display: grid; grid-template-columns: 120px minmax(0, 1fr); column-gap: 30px; align-items: end; border-bottom: 0; border-top: var(--hair) solid var(--rule); }
	.series .row:last-child { border-bottom: 0; }
	.spins { display: flex; flex-wrap: wrap; gap: var(--sp-3) 24px; align-items: flex-end; }
	.apart { border-left: var(--hair) solid var(--ink); padding-left: var(--sp-5); display: flex; flex-direction: column; justify-content: center; gap: var(--sp-4); }
	.apart .rl { padding-bottom: 0; align-self: flex-start; }
	.rl { grid-column: 1; grid-row: 1; align-self: end; display: flex; flex-direction: column; font-size: var(--fs-small); line-height: 1.35; padding-bottom: 1.9em; }
	.rl .k { font-family: var(--f-num); font-size: var(--fs-num-s); color: var(--muted-text); }
	.rl .ex { color: var(--green-text); margin-top: var(--sp-1); }

	.mem { border: 0; background: none; padding: 6px 0 0; margin: 0; cursor: pointer; font: inherit; color: inherit; text-align: left; position: relative; display: flex; flex-direction: column; align-items: flex-start; }
	.mem :global(svg) { display: block; overflow: visible; max-width: none; width: calc(var(--w) * var(--s) * 1px); height: auto; }
	.mem[aria-pressed='true']::before { content: ''; position: absolute; left: 0; right: 0; top: 0; border-top: var(--hair-strong) solid var(--ink); }
	.mem:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	.cap4 { display: flex; gap: var(--sp-2); align-items: baseline; margin-top: 6px; white-space: nowrap; }
	.cap4 .d { font-family: var(--f-num); font-size: var(--fs-num); color: var(--green-text); }
	.cap4 .nm { font-size: var(--fs-label); color: var(--muted-text); }

	.prose { columns: 2; column-gap: var(--sp-6); margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3); }
	.prose p { margin: 0 0 var(--sp-3); break-inside: avoid; }

	.foot { margin-top: var(--sp-5); }
	.colourbar .entry { white-space: nowrap; display: inline-flex; align-items: baseline; }
	.colourbar .sw-green { --c: var(--green); }
	.sw-stroke { display: inline-block; width: 24px; height: 12px; margin-right: 6px; vertical-align: -1px; position: relative; }
	.sw-stroke::before { content: ''; position: absolute; left: 11px; top: -1px; bottom: -1px; border-left: 2px solid var(--green); mix-blend-mode: multiply; }

	@media screen and (max-width: 1180px) {
		.plate { grid-template-columns: minmax(0, 1fr); }
		.apart { border-left: 0; border-top: var(--hair) solid var(--ink); padding: var(--sp-3) 0 0; margin-top: var(--sp-3); flex-direction: row; align-items: flex-end; justify-content: flex-start; }
	}
	@media screen and (max-width: 980px) {
		.s4 { --s: 0.5; grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'plate' 'cap' 'prose' 'foot'; }
		.caption { margin-top: var(--sp-3); }
		.row.grid, .row.flow { display: flex; flex-wrap: wrap; gap: var(--sp-2) 8px; align-items: flex-end; }
		.rl { flex: 0 0 100%; padding-bottom: 0; flex-direction: row; gap: var(--sp-2); align-items: baseline; }
		.apart { flex-wrap: wrap; }
		.apart .rl { flex-direction: row; flex-wrap: wrap; }
		.spins { gap: var(--sp-2) 14px; }
		.cap4 { flex-direction: column; gap: 0; line-height: 1.2; }
		.prose { columns: 1; }
		.colourbar { display: grid; gap: var(--sp-1); }
		.colourbar .entry { white-space: normal; }
	}
	/* touch: a member takes a tap of at least 44 × 44 px (the narrowest, n = 1, is 23 px wide) */
	@media screen and (pointer: coarse) { .mem { min-width: 44px; min-height: 44px; } }
	@media print {
		.mem[aria-pressed='true']::before { display: none; }
		.plate { break-inside: avoid; grid-template-columns: minmax(0, 1fr) 220px; }
	}
</style>
