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
	import { regCrossFigure } from '../../../../core/furniture.ts';
	import { onMount } from 'svelte';
	import { familyName, key, label, memberCaption, readoutLine, rowName, sentences, text } from '../s4.ts';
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
	const cross = toSvg(regCrossFigure(0), { decorative: true });
	const C = PLATE_GEOM.CELL;

	const HASH = 's4.member';
	function choose(x: Member) {
		current = x;
		const h = new URLSearchParams(location.hash.slice(1));
		h.set(HASH, memberId(x));
		history.replaceState(null, '', '#' + h.toString());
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
	<RegMarks eta={0} />
	<header class="head">
		<SheetHead name={s1label('sheetName')} of={s1label('sheetOf', { n: String(n), N: String(N) })} />
		<Readout items={readoutLine(current)} />
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
	</div>
	<div class="read" aria-live="polite">
		{#each sentences(current) as s}<p>{@html s}</p>{/each}
	</div>

	<div class="plate" role="group" aria-label={label('plateLabel')} style="--c:{C}px">
		{#each realRows as r (r.id)}
			<div class="row grid">
				<div class="rl"><span>{rowName(r.id)}</span><span class="k">{label('rowK', { k: String(COMPONENTS[r.id]) })}</span></div>
				{#each r.members as m, i (memberId(m.x))}{@render member(m.x, m.svg, i + 2)}{/each}
			</div>
		{/each}
		<div class="row flow">
			<div class="rl"><span>{label('rowSpin')}</span><span class="k">{label('rowSpinK')}</span></div>
			<div class="spins">
				{#each spin as m (memberId(m.x))}{@render member(m.x, m.svg)}{/each}
			</div>
		</div>
		<div class="row grid apart">
			<div class="rl"><span>{rowName('O')}</span><span class="k">{label('rowK', { k: String(COMPONENTS.O) })}</span><span class="ex">{label('exceptional')}</span></div>
			{#each octo.members as m (memberId(m.x))}{@render member(m.x, m.svg, (m.x.kind === 'matrix' ? m.x.n : 0) + 1)}{/each}
		</div>
	</div>

	<div class="prose">
		<div class="caption">
			{#each text.caption as para}<p>{@html para}</p>{/each}
		</div>
		<div class="section">
			{#each text.body as para}<p>{@html para}</p>{/each}
		</div>
	</div>

	<footer class="foot">
		<div class="colourbar">
			{#each key as e (e.text)}
				<span class="entry">
					{#if e.swatch === 'green'}
						<i class="sw sw-green" aria-hidden="true"></i>
					{:else if e.swatch === 'stroke'}
						<i class="sw-stroke" aria-hidden="true"></i>
					{:else}
						<i class="sw-reg" aria-hidden="true">{@html cross}</i>
					{/if}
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
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text read' 'plate plate' 'prose prose' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.read { grid-area: read; align-self: end; max-width: 64ch; }
	.plate { grid-area: plate; }
	.prose { grid-area: prose; }
	.foot { grid-area: foot; }

	.text h2 { margin: var(--sp-5) 0 var(--sp-2); }
	.text .claim { margin: 0; max-width: 32ch; }
	.read p { margin: 0 0 var(--sp-2); }
	.read p:nth-child(n + 2) { font-size: var(--fs-small); line-height: 1.45; }

	.plate { margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); }
	.row { padding: var(--sp-4) 0 var(--sp-3); border-bottom: var(--hair) solid var(--rule); }
	.row.grid {
		display: grid;
		grid-template-columns: 150px calc(1 * var(--c)) calc(2 * var(--c)) calc(3 * var(--c)) calc(4 * var(--c)) calc(5 * var(--c));
		column-gap: 36px;
		align-items: end;
	}
	.row.grid .mem { grid-column: var(--col); grid-row: 1; }
	.row.flow { display: grid; grid-template-columns: 150px minmax(0, 1fr); column-gap: 36px; align-items: end; }
	.spins { display: flex; flex-wrap: wrap; gap: var(--sp-4) 20px; align-items: flex-end; }
	.row.apart { border-top: var(--hair) solid var(--ink); margin-top: var(--sp-4); border-bottom: 0; }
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

	.caption { font-size: var(--fs-small); line-height: 1.45; }
	.caption p { margin: 0 0 var(--sp-3); }

	.prose { display: grid; grid-template-columns: 340px 1fr; column-gap: var(--sp-6); margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3); }
	.prose p { margin: 0 0 var(--sp-3); break-inside: avoid; }
	.prose .section { columns: 2; column-gap: var(--sp-6); }

	.foot { margin-top: var(--sp-5); }
	.colourbar .entry { white-space: nowrap; display: inline-flex; align-items: baseline; }
	.colourbar .sw-green { --c: var(--green); }
	.sw-stroke { display: inline-block; width: 24px; height: 12px; margin-right: 6px; vertical-align: -1px; position: relative; }
	.sw-stroke::before { content: ''; position: absolute; left: 11px; top: -1px; bottom: -1px; border-left: 2px solid var(--green); mix-blend-mode: multiply; }
	.sw-reg { display: inline-block; width: 22px; height: 22px; vertical-align: -6px; margin-right: 4px; }
	.sw-reg :global(svg) { width: 100%; height: 100%; overflow: visible; }

	@media screen and (max-width: 980px) {
		.s4 { --s: 0.64; grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'read' 'plate' 'prose' 'foot'; }
		.read { margin-top: var(--sp-3); }
		.row.grid, .row.flow { display: flex; flex-wrap: wrap; gap: var(--sp-3) 22px; align-items: flex-end; }
		.rl { flex: 0 0 100%; padding-bottom: 0; flex-direction: row; gap: var(--sp-2); align-items: baseline; }
		.spins { gap: var(--sp-3) 20px; }
		.prose { grid-template-columns: minmax(0, 1fr); }
		.prose .section { columns: 1; }
		.colourbar { display: grid; gap: var(--sp-1); }
		.colourbar .entry { white-space: normal; }
	}
	@media print {
		.s4 .read p:last-child { display: block; }
		.mem[aria-pressed='true']::before { display: none; }
		.row, .plate { break-inside: avoid; }
		.prose .section { columns: 2; }
	}
</style>
